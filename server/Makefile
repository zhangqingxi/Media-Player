.PHONY: run build test clean migrate-up migrate-down migrate-reset migrate-create

# 数据库配置
DB_URL=postgresql://postgres:123456@localhost:5432/media_player?sslmode=disable

run:
	go run cmd/server/main.go

build:
	go build -o bin/server cmd/server/main.go

test:
	go test -v ./...

clean:
	rm -rf bin/

fmt:
	go fmt ./...

lint:
	golangci-lint run

deps:
	go mod download
	go mod tidy

# 数据库迁移命令
migrate-up:
	migrate -path migrations -database "$(DB_URL)" up

migrate-down:
	migrate -path migrations -database "$(DB_URL)" down

migrate-reset:
	migrate -path migrations -database "$(DB_URL)" drop -f
	migrate -path migrations -database "$(DB_URL)" up

migrate-force:
	migrate -path migrations -database "$(DB_URL)" force $(VERSION)

migrate-version:
	migrate -path migrations -database "$(DB_URL)" version

migrate-create:
	migrate create -ext sql -dir migrations -seq $(NAME)
