use crate::error::{AppError, Result};
use crate::utils::jwt::{verify_token, TokenClaims};
use axum::{
    extract::Request,
    http::header::AUTHORIZATION,
    middleware::Next,
    response::Response,
};

/// 认证中间件：验证 JWT Token
pub async fn auth_middleware(
    mut req: Request,
    next: Next,
) -> Result<Response> {
    // 从请求头获取 Authorization
    let auth_header = req
        .headers()
        .get(AUTHORIZATION)
        .and_then(|h| h.to_str().ok())
        .ok_or_else(|| AppError::Unauthorized("缺少认证信息".to_string()))?;

    // 提取 Bearer Token
    let token = auth_header
        .strip_prefix("Bearer ")
        .ok_or_else(|| AppError::Unauthorized("认证格式错误".to_string()))?;

    // 从配置获取 JWT Secret（这里简化处理，实际应该从 State 获取）
    let jwt_secret = std::env::var("JWT_SECRET")
        .unwrap_or_else(|_| "default-secret".to_string());

    // 验证 Token
    let claims = verify_token(token, &jwt_secret)?;

    // 将用户信息存入请求扩展中，供后续处理器使用
    req.extensions_mut().insert(claims);

    Ok(next.run(req).await)
}

/// 从请求中提取当前用户信息
pub fn get_current_user(req: &Request) -> Result<TokenClaims> {
    req.extensions()
        .get::<TokenClaims>()
        .cloned()
        .ok_or_else(|| AppError::Unauthorized("未找到用户信息".to_string()))
}
