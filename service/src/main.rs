use axum::{routing::get, Router};
use std::net::SocketAddr;
use tower_http::cors::CorsLayer;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

mod api;
mod config;
mod error;
mod middleware;
mod model;
mod repository;
mod service;
mod utils;

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    init_logging();
    
    let config = config::Config::from_env()?;
    log_startup_info(&config);
    
    let app = build_router();
    let addr = SocketAddr::from(([127, 0, 0, 1], config.port));
    
    start_server(addr, app).await
}

fn init_logging() {
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "info".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();
}

fn log_startup_info(config: &config::Config) {
    tracing::info!("🚀 Starting Media Player Service");
    tracing::info!("📝 Version: {}", config.app_version);
    tracing::info!("🌍 Environment: {}", config.app_env);
    tracing::info!("🔗 Address: http://{}:{}", config.host, config.port);
}

fn build_router() -> Router {
    Router::new()
        .route("/", get(root))
        .route("/health", get(health))
        .nest("/api/v1", api::routes())
        .layer(CorsLayer::permissive())
}

async fn start_server(addr: SocketAddr, app: Router) -> anyhow::Result<()> {
    let listener = tokio::net::TcpListener::bind(addr).await?;
    tracing::info!("✅ Server started successfully");
    axum::serve(listener, app).await?;
    Ok(())
}

async fn root() -> &'static str {
    "Media Player API v1.0"
}

async fn health() -> &'static str {
    "OK"
}
