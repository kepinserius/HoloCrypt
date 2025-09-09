use rocket::serde::{Deserialize, Serialize};
use rocket::{post, serde::json::Json, State};
use sqlx::PgPool;
use crate::db::Database;
use crate::auth::Auth;
use crate::models::User;
use crate::error::AppError;
use crate::logger;
use crate::security::ClientIp;
use std::sync::Arc;
use tokio::sync::Mutex;
use crate::security::RateLimiter;

#[derive(Serialize, Deserialize)]
#[serde(crate = "rocket::serde")]
pub struct AuthRequest {
    pub username: String,
    pub password: String,
}

#[derive(Serialize, Deserialize)]
#[serde(crate = "rocket::serde")]
pub struct AuthResponse {
    pub token: String,
    pub user_id: String,
    pub username: String,
}

#[post("/register", data = "<auth>")]
pub async fn register(
    auth: Json<AuthRequest>,
    pool: &State<PgPool>,
    client_ip: ClientIp,
    rate_limiter: &State<Arc<Mutex<RateLimiter>>>,
) -> Result<Json<AuthResponse>, AppError> {
    // Check rate limit
    {
        let mut limiter = rate_limiter.inner().lock().await;
        if !limiter.is_allowed(&client_ip.0) {
            logger::log_warning(&format!("Rate limit exceeded for IP: {}", client_ip.0), None);
            return Err(AppError::Validation("Rate limit exceeded".to_string()));
        }
    }
    
    logger::log_request("POST", "/api/register", None);
    
    let db = Database::new(pool.inner().clone());
    
    // Validate input
    if auth.username.is_empty() {
        logger::log_warning("Username is empty", None);
        return Err(AppError::Validation("Username cannot be empty".to_string()));
    }
    
    if auth.password.is_empty() {
        logger::log_warning("Password is empty", None);
        return Err(AppError::Validation("Password cannot be empty".to_string()));
    }
    
    // Check if user already exists
    match db.get_user_by_username(&auth.username).await.map_err(|e| {
        logger::log_error(&format!("Database error: {}", e), None);
        AppError::Database(e)
    })? {
        Some(_) => {
            logger::log_warning(&format!("User already exists: {}", auth.username), None);
            return Err(AppError::Validation("User already exists".to_string()));
        },
        None => {},
    }
    
    // Hash password
    let password_hash = Auth::hash_password(&auth.password).map_err(|e| {
        logger::log_error(&format!("Password hashing failed: {}", e), None);
        AppError::Auth(e)
    })?;
    
    // Create user
    let user = db.create_user(&auth.username, &password_hash).await.map_err(|e| {
        logger::log_error(&format!("Database error: {}", e), None);
        AppError::Database(e)
    })?;
    
    // Generate JWT token
    let secret = std::env::var("JWT_SECRET").unwrap_or_else(|_| "secret".to_string());
    let token = Auth::generate_token(&user.id, secret.as_bytes()).map_err(|e| {
        logger::log_error(&format!("Token generation failed: {}", e), None);
        AppError::Jwt(e)
    })?;
    
    logger::info(&format!("User registered: {}", user.id), None);
    
    Ok(Json(AuthResponse {
        token,
        user_id: user.id,
        username: user.username,
    }))
}

#[post("/login", data = "<auth>")]
pub async fn login(
    auth: Json<AuthRequest>,
    pool: &State<PgPool>,
    client_ip: ClientIp,
    rate_limiter: &State<Arc<Mutex<RateLimiter>>>,
) -> Result<Json<AuthResponse>, AppError> {
    // Check rate limit
    {
        let mut limiter = rate_limiter.inner().lock().await;
        if !limiter.is_allowed(&client_ip.0) {
            logger::log_warning(&format!("Rate limit exceeded for IP: {}", client_ip.0), None);
            return Err(AppError::Validation("Rate limit exceeded".to_string()));
        }
    }
    
    logger::log_request("POST", "/api/login", None);
    
    let db = Database::new(pool.inner().clone());
    
    // Validate input
    if auth.username.is_empty() {
        logger::log_warning("Username is empty", None);
        return Err(AppError::Validation("Username cannot be empty".to_string()));
    }
    
    if auth.password.is_empty() {
        logger::log_warning("Password is empty", None);
        return Err(AppError::Validation("Password cannot be empty".to_string()));
    }
    
    // Get user by username
    let user = match db.get_user_by_username(&auth.username).await.map_err(|e| {
        logger::log_error(&format!("Database error: {}", e), None);
        AppError::Database(e)
    })? {
        Some(user) => user,
        None => {
            logger::log_warning(&format!("Invalid login attempt for: {}", auth.username), None);
            return Err(AppError::Unauthorized("Invalid username or password".to_string()));
        },
    };
    
    // Verify password
    let valid = Auth::verify_password(&auth.password, &user.password_hash).map_err(|e| {
        logger::log_error(&format!("Password verification failed: {}", e), None);
        AppError::Auth(e)
    })?;
    
    if !valid {
        logger::log_warning(&format!("Invalid password for user: {}", auth.username), None);
        return Err(AppError::Unauthorized("Invalid username or password".to_string()));
    }
    
    // Generate JWT token
    let secret = std::env::var("JWT_SECRET").unwrap_or_else(|_| "secret".to_string());
    let token = Auth::generate_token(&user.id, secret.as_bytes()).map_err(|e| {
        logger::log_error(&format!("Token generation failed: {}", e), None);
        AppError::Jwt(e)
    })?;
    
    logger::info(&format!("User logged in: {}", user.id), None);
    
    Ok(Json(AuthResponse {
        token,
        user_id: user.id,
        username: user.username,
    }))
}