# API 测试脚本 (PowerShell)

$BASE_URL = "http://localhost:8000/api/v1"

Write-Host "=== Media Player API 测试 ===" -ForegroundColor Green
Write-Host ""

# 1. 健康检查
Write-Host "1. 健康检查..." -ForegroundColor Yellow
Invoke-RestMethod -Uri "$BASE_URL/health"
Write-Host ""

# 2. 注册用户
Write-Host "2. 注册用户..." -ForegroundColor Yellow
$registerBody = @{
    username = "testuser"
    email = "test@example.com"
    password = "password123"
} | ConvertTo-Json

try {
    $registerResponse = Invoke-RestMethod -Uri "$BASE_URL/auth/register" `
        -Method Post `
        -ContentType "application/json" `
        -Body $registerBody
    $registerResponse | ConvertTo-Json
} catch {
    Write-Host "注册失败: $_" -ForegroundColor Red
}
Write-Host ""

# 3. 登录
Write-Host "3. 用户登录..." -ForegroundColor Yellow
$loginBody = @{
    username = "testuser"
    password = "password123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "$BASE_URL/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $loginBody
    $loginResponse | ConvertTo-Json
    $token = $loginResponse.access_token
    Write-Host ""
    Write-Host "Access Token: $token" -ForegroundColor Cyan
} catch {
    Write-Host "登录失败: $_" -ForegroundColor Red
}
Write-Host ""

# 4. 测试错误情况
Write-Host "4. 测试错误情况..." -ForegroundColor Yellow

Write-Host "4.1 用户名已存在:" -ForegroundColor Gray
$duplicateBody = @{
    username = "testuser"
    email = "test2@example.com"
    password = "password123"
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "$BASE_URL/auth/register" `
        -Method Post `
        -ContentType "application/json" `
        -Body $duplicateBody
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
}
Write-Host ""

Write-Host "4.2 密码错误:" -ForegroundColor Gray
$wrongPasswordBody = @{
    username = "testuser"
    password = "wrongpassword"
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "$BASE_URL/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $wrongPasswordBody
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
}
Write-Host ""

Write-Host "=== 测试完成 ===" -ForegroundColor Green
