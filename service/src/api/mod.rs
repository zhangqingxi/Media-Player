use axum::{routing::get, Router};
use std::sync::Arc;
use crate::service::AuthService;

pub mod auth;
pub mod health;

pub fn routes(auth_service: Arc<AuthService>) -> Router {
    Router::new()
        .route("/health", get(health::health_check))
        .nest("/auth", auth::routes(auth_service))
}
