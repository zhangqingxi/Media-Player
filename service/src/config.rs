use std::env;

#[derive(Debug, Clone)]
pub struct Config {
    pub app_name: String,
    pub app_version: String,
    pub app_env: String,
    pub host: String,
    pub port: u16,
    pub database_url: String,
    pub redis_url: String,
    pub jwt_secret: String,
    pub jwt_expires_in: i64,
}

impl Config {
    pub fn from_env() -> anyhow::Result<Self> {
        dotenvy::dotenv().ok();
        
        Ok(Self {
            app_name: Self::get_env("APP_NAME", "Media Player"),
            app_version: Self::get_env("APP_VERSION", "0.1.0"),
            app_env: Self::get_env("APP_ENV", "development"),
            host: Self::get_env("HOST", "127.0.0.1"),
            port: Self::get_env("PORT", "8000").parse()?,
            database_url: env::var("DATABASE_URL")
                .map_err(|_| anyhow::anyhow!("DATABASE_URL environment variable not found. Please check your .env file"))?,
            redis_url: Self::get_env("REDIS_URL", "redis://localhost:6379"),
            jwt_secret: env::var("JWT_SECRET")
                .map_err(|_| anyhow::anyhow!("JWT_SECRET environment variable not found. Please check your .env file"))?,
            jwt_expires_in: Self::get_env("JWT_EXPIRES_IN", "86400").parse()?,
        })
    }
    
    fn get_env(key: &str, default: &str) -> String {
        env::var(key).unwrap_or_else(|_| default.to_string())
    }
}
