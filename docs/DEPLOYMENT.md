# 部署文档

## 部署方式

### 1. Docker 部署（推荐）
### 2. 手动部署
### 3. 云服务部署

---

## Docker 部署

### 前置要求
- Docker 20+
- Docker Compose 2+

### 快速部署

```bash
# 1. 克隆项目
git clone https://github.com/yourusername/media-player.git
cd media-player

# 2. 配置环境变量
cp .env.example .env
vim .env

# 3. 启动服务
docker-compose up -d

# 4. 查看日志
docker-compose logs -f

# 5. 停止服务
docker-compose down
```

### docker-compose.yml

```yaml
version: '3.8'

services:
  # PostgreSQL 数据库
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: media_player
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  # Redis 缓存
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  # Go 后端
  server:
    build: ./server
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql://postgres:postgres@postgres:5432/media_player
      REDIS_URL: redis://redis:6379/0
    depends_on:
      - postgres
      - redis

  # Flutter Web 前端
  client:
    build: ./client
    ports:
      - "80:80"
    depends_on:
      - server

volumes:
  postgres_data:
```

### 后端 Dockerfile

```dockerfile
# server/Dockerfile
FROM golang:1.21-alpine AS builder

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o server cmd/server/main.go

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/

COPY --from=builder /app/server .
COPY --from=builder /app/migrations ./migrations

EXPOSE 8000
CMD ["./server"]
```

### 前端 Dockerfile

```dockerfile
# client/Dockerfile
FROM debian:latest AS build-env

RUN apt-get update
RUN apt-get install -y curl git wget unzip libgconf-2-4 gdb libstdc++6 libglu1-mesa fonts-droid-fallback lib32stdc++6 python3
RUN apt-get clean

RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

RUN flutter doctor -v
RUN flutter channel stable
RUN flutter upgrade

WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web

FROM nginx:alpine
COPY --from=build-env /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

---

## 手动部署

### 后端部署

#### 1. 安装 Go
```bash
wget https://go.dev/dl/go1.21.0.linux-amd64.tar.gz
sudo tar -C /usr/local -xzf go1.21.0.linux-amd64.tar.gz
export PATH=$PATH:/usr/local/go/bin
```

#### 2. 构建项目
```bash
cd server
go build -o media-player cmd/server/main.go
```

#### 3. 配置 systemd
```bash
sudo vim /etc/systemd/system/media-player.service
```

```ini
[Unit]
Description=Media Player Server
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/media-player
ExecStart=/opt/media-player/media-player
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

#### 4. 启动服务
```bash
sudo systemctl daemon-reload
sudo systemctl enable media-player
sudo systemctl start media-player
sudo systemctl status media-player
```

### 前端部署

#### 1. 构建
```bash
cd client
flutter build web
```

#### 2. 配置 Nginx
```bash
sudo vim /etc/nginx/sites-available/media-player
```

```nginx
server {
    listen 80;
    server_name your-domain.com;

    root /var/www/media-player;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

#### 3. 启用站点
```bash
sudo ln -s /etc/nginx/sites-available/media-player /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

---

## 云服务部署

### AWS 部署

#### 1. EC2 实例
- 选择 Ubuntu 22.04
- t3.medium (2 vCPU, 4GB RAM)
- 配置安全组（开放 80, 443, 8000 端口）

#### 2. RDS 数据库
- PostgreSQL 15
- db.t3.micro
- 配置安全组

#### 3. ElastiCache
- Redis 7
- cache.t3.micro

### 阿里云部署

#### 1. ECS 实例
- Ubuntu 22.04
- ecs.t6-c1m2.large
- 配置安全组

#### 2. RDS 数据库
- PostgreSQL 15
- pg.n2.small.1

#### 3. Redis 实例
- Redis 7.0
- redis.master.small.default

---

## 环境变量配置

### 生产环境 .env

```bash
# 应用配置
APP_NAME=MediaPlayer
APP_ENV=production
APP_PORT=8000

# 数据库
DATABASE_URL=postgresql://user:pass@host:5432/media_player?sslmode=require

# Redis
REDIS_URL=redis://host:6379/0

# JWT
JWT_SECRET=your-production-secret-key
JWT_EXPIRES_IN=86400

# 115 网盘
CLOUD115_APP_ID=your-app-id
CLOUD115_APP_KEY=your-app-key
CLOUD115_REDIRECT_URI=https://your-domain.com/api/v1/cloud115/callback

# 邮件
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_FROM=noreply@your-domain.com
```

---

## SSL 证书配置

### 使用 Let's Encrypt

```bash
# 安装 certbot
sudo apt install certbot python3-certbot-nginx

# 获取证书
sudo certbot --nginx -d your-domain.com

# 自动续期
sudo certbot renew --dry-run
```

### Nginx SSL 配置

```nginx
server {
    listen 443 ssl http2;
    server_name your-domain.com;

    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;

    # SSL 配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    # 其他配置...
}

# HTTP 重定向到 HTTPS
server {
    listen 80;
    server_name your-domain.com;
    return 301 https://$server_name$request_uri;
}
```

---

## 监控和日志

### 日志配置

```bash
# 查看后端日志
sudo journalctl -u media-player -f

# 查看 Nginx 日志
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### 监控工具

- **Prometheus** - 指标收集
- **Grafana** - 可视化
- **Loki** - 日志聚合

---

## 备份策略

### 数据库备份

```bash
# 每日备份脚本
#!/bin/bash
DATE=$(date +%Y%m%d)
pg_dump -h localhost -U postgres media_player > backup_$DATE.sql
```

### 自动备份

```bash
# 添加到 crontab
0 2 * * * /path/to/backup.sh
```

---

## 性能优化

### 1. 数据库优化
- 添加索引
- 配置连接池
- 定期 VACUUM

### 2. 缓存策略
- Redis 缓存热点数据
- CDN 加速静态资源

### 3. 负载均衡
- Nginx 负载均衡
- 多实例部署

---

## 故障排查

### 常见问题

#### 1. 服务无法启动
```bash
# 检查日志
sudo journalctl -u media-player -n 50

# 检查端口占用
sudo netstat -tlnp | grep 8000
```

#### 2. 数据库连接失败
```bash
# 测试连接
psql -h host -U user -d media_player

# 检查防火墙
sudo ufw status
```

#### 3. 内存不足
```bash
# 查看内存使用
free -h

# 增加 swap
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

---

## 安全建议

1. **定期更新系统**
```bash
sudo apt update && sudo apt upgrade
```

2. **配置防火墙**
```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

3. **禁用 root 登录**
```bash
sudo vim /etc/ssh/sshd_config
# PermitRootLogin no
```

4. **使用强密码**
5. **定期备份数据**
6. **监控异常访问**
