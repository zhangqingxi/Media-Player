use crate::error::{AppError, Result};
use crate::model::{CreateUserRequest, LoginRequest, LoginResponse, User, UserInfo};
use crate::repository::UserRepository;
use crate::utils::jwt::{create_token, TokenClaims};
use argon2::{
    password_hash::{rand_core::OsRng, PasswordHash, PasswordHasher, PasswordVerifier, SaltString},
    Argon2,
};
use std::sync::Arc;

pub struct AuthService {
    user_repo: Arc<UserRepository>,
    jwt_secret: String,
    jwt_expires_in: i64,
}

impl AuthService {
    pub fn new(user_repo: Arc<UserRepository>, jwt_secret: String, jwt_expires_in: i64) -> Self {
        Self {
            user_repo,
            jwt_secret,
            jwt_expires_in,
        }
    }

    /// 用户注册
    pub async fn register(&self, req: CreateUserRequest) -> Result<UserInfo> {
        // 验证用户名是否已存在
        if let Some(_) = self.user_repo.find_by_username(&req.username).await? {
            return Err(AppError::Conflict("用户名已存在".to_string()));
        }

        // 验证邮箱是否已存在
        if let Some(_) = self.user_repo.find_by_email(&req.email).await? {
            return Err(AppError::Conflict("邮箱已被注册".to_string()));
        }

        // 密码哈希
        let password_hash = self.hash_password(&req.password)?;

        // 创建用户
        let user = self
            .user_repo
            .create(&req.username, &req.email, &password_hash)
            .await?;

        tracing::info!("User registered: {}", user.username);

        Ok(user.into())
    }

    /// 用户登录
    pub async fn login(&self, req: LoginRequest) -> Result<LoginResponse> {
        // 查找用户
        let user = self
            .user_repo
            .find_by_username(&req.username)
            .await?
            .ok_or_else(|| AppError::Unauthorized("用户名或密码错误".to_string()))?;

        // 验证密码
        if !self.verify_password(&req.password, &user.password_hash)? {
            return Err(AppError::Unauthorized("用户名或密码错误".to_string()));
        }

        // 生成 JWT Token
        let access_token = self.generate_token(&user)?;
        let refresh_token = self.generate_refresh_token(&user)?;

        tracing::info!("User logged in: {}", user.username);

        Ok(LoginResponse {
            access_token,
            refresh_token,
            expires_in: self.jwt_expires_in,
            user: user.into(),
        })
    }

    /// 密码哈希
    fn hash_password(&self, password: &str) -> Result<String> {
        let salt = SaltString::generate(&mut OsRng);
        let argon2 = Argon2::default();

        let password_hash = argon2
            .hash_password(password.as_bytes(), &salt)
            .map_err(|e| AppError::InternalServerError(format!("密码哈希失败: {}", e)))?
            .to_string();

        Ok(password_hash)
    }

    /// 验证密码
    fn verify_password(&self, password: &str, password_hash: &str) -> Result<bool> {
        let parsed_hash = PasswordHash::new(password_hash)
            .map_err(|e| AppError::InternalServerError(format!("密码哈希解析失败: {}", e)))?;

        Ok(Argon2::default()
            .verify_password(password.as_bytes(), &parsed_hash)
            .is_ok())
    }

    /// 生成访问令牌
    fn generate_token(&self, user: &User) -> Result<String> {
        let claims = TokenClaims {
            sub: user.id.to_string(),
            username: user.username.clone(),
            role: user.role.clone(),
            exp: chrono::Utc::now().timestamp() + self.jwt_expires_in,
        };

        create_token(&claims, &self.jwt_secret)
    }

    /// 生成刷新令牌（有效期更长）
    fn generate_refresh_token(&self, user: &User) -> Result<String> {
        let claims = TokenClaims {
            sub: user.id.to_string(),
            username: user.username.clone(),
            role: user.role.clone(),
            exp: chrono::Utc::now().timestamp() + (self.jwt_expires_in * 7), // 7倍有效期
        };

        create_token(&claims, &self.jwt_secret)
    }
}
