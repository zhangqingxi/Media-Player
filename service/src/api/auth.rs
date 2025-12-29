use axum::{extract::State, routing::post, Json, Router};
use crate::error::Result;
use crate::model::{CreateUserRequest, LoginRequest, LoginResponse, UserInfo};
use crate::service::AuthService;
use std::sync::Arc;

pub fn routes(auth_service: Arc<AuthService>) -> Router {
    Router::new()
        .route("/register", post(register))
        .route("/login", post(login))
        .with_state(auth_service)
}

async fn register(
    State(auth_service): State<Arc<AuthService>>,
    Json(req): Json<CreateUserRequest>,
) -> Result<Json<UserInfo>> {
    let user = auth_service.register(req).await?;
    Ok(Json(user))
}

async fn login(
    State(auth_service): State<Arc<AuthService>>,
    Json(req): Json<LoginRequest>,
) -> Result<Json<LoginResponse>> {
    let response = auth_service.login(req).await?;
    Ok(Json(response))
}
