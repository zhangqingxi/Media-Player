# 开发文档

## 环境要求

### 后端
- Go 1.21+
- PostgreSQL 15+
- Redis 7+

### 前端
- Flutter 3.16+
- Chrome（Web 开发）

## 快速开始

### 1. 克隆项目
```bash
git clone https://github.com/yourusername/media-player.git
cd media-player
```

### 2. 启动后端

```bash
# 进入后端目录
cd server

# 复制环境变量
cp .env.example .env

# 编辑配置
vim .env

# 安装依赖
go mod download

# 运行数据库迁移
go run cmd/migrate/main.go up

# 启动服务
go run cmd/server/main.go
```

服务将在 `http://localhost:8000` 启动

### 3. 启动前端

```bash
# 进入前端目录
cd client

# 安装依赖
flutter pub get

# 启动 Web 版
flutter run -d chrome

# 或启动 Windows 版
flutter run -d windows
```

## 开发工具

### 推荐 IDE
- **后端**: VS Code + Go 插件
- **前端**: VS Code + Flutter 插件

### 必装插件
- Go
- Flutter
- Dart
- REST Client

## 代码规范

### Go 代码规范
```go
// 包注释
package main

// 函数注释
func GetUser(id string) (*User, error) {
    // 实现
}

// 使用驼峰命名
var userName string

// 错误处理
if err != nil {
    return nil, fmt.Errorf("failed to get user: %w", err)
}
```

### Flutter 代码规范
```dart
// 类注释
/// 用户模型
class User {
  final String id;
  final String username;
  
  User({required this.id, required this.username});
}

// 使用驼峰命名
String userName = '';

// Widget 命名
class UserProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

## 测试

### 后端测试
```bash
# 运行所有测试
go test ./...

# 运行特定包测试
go test ./internal/service/...

# 查看覆盖率
go test -cover ./...

# 生成覆盖率报告
go test -coverprofile=coverage.out ./...
go tool cover -html=coverage.out
```

### 前端测试
```bash
# 运行所有测试
flutter test

# 运行特定测试
flutter test test/features/auth_test.dart

# 查看覆盖率
flutter test --coverage
```

## 调试

### 后端调试
```bash
# 使用 delve
dlv debug cmd/server/main.go

# 或使用 VS Code 调试配置
```

### 前端调试
```bash
# 启动调试模式
flutter run --debug

# 查看日志
flutter logs

# 性能分析
flutter run --profile
```

## 常用命令

### Go
```bash
# 格式化代码
go fmt ./...

# 代码检查
golangci-lint run

# 更新依赖
go get -u ./...
go mod tidy

# 构建
go build -o bin/server cmd/server/main.go
```

### Flutter
```bash
# 格式化代码
flutter format .

# 代码分析
flutter analyze

# 清理缓存
flutter clean

# 构建
flutter build web
flutter build windows
flutter build apk
```

## 数据库管理

### 创建迁移
```bash
# 使用 golang-migrate
migrate create -ext sql -dir migrations -seq create_users_table
```

### 运行迁移
```bash
# 升级
migrate -path migrations -database "postgresql://..." up

# 降级
migrate -path migrations -database "postgresql://..." down

# 查看版本
migrate -path migrations -database "postgresql://..." version
```

## API 测试

### 使用 curl
```bash
# 注册
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"test","email":"test@example.com","password":"123456"}'

# 登录
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"123456"}'
```

### 使用 REST Client
参考 `test_api.http` 文件

## 常见问题

### Q: Go 依赖下载慢？
A: 配置代理
```bash
go env -w GOPROXY=https://goproxy.cn,direct
```

### Q: Flutter 依赖下载慢？
A: 配置镜像
```bash
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

### Q: 数据库连接失败？
A: 检查 `.env` 配置和数据库是否启动

## 性能优化

### 后端
- 使用连接池
- 添加缓存
- 优化查询
- 使用索引

### 前端
- 图片懒加载
- 列表虚拟化
- 状态管理优化
- 减少重建

## 安全建议

- 不要提交 `.env` 文件
- 使用强密码
- 定期更新依赖
- 使用 HTTPS
- 验证用户输入
