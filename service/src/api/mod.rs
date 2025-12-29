use axum::{routing::get, Router};

pub mod auth;
pub mod health;

pub fn routes() -> Router {
    Router::new()
        .route("/health", get(health::health_check))
        .nest("/auth", auth::routes())
}
