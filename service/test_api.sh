#!/bin/bash

# API 测试脚本

BASE_URL="http://localhost:8000/api/v1"

echo "=== Media Player API 测试 ==="
echo ""

# 1. 健康检查
echo "1. 健康检查..."
curl -s $BASE_URL/health
echo -e "\n"

# 2. 注册用户
echo "2. 注册用户..."
REGISTER_RESPONSE=$(curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }')
echo $REGISTER_RESPONSE | jq '.'
echo ""

# 3. 登录
echo "3. 用户登录..."
LOGIN_RESPONSE=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }')
echo $LOGIN_RESPONSE | jq '.'

# 提取 Token
TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.access_token')
echo ""
echo "Access Token: $TOKEN"
echo ""

# 4. 测试错误情况
echo "4. 测试错误情况..."
echo "4.1 用户名已存在:"
curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test2@example.com",
    "password": "password123"
  }' | jq '.'
echo ""

echo "4.2 密码错误:"
curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "wrongpassword"
  }' | jq '.'
echo ""

echo "=== 测试完成 ==="
