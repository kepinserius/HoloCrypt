use rocket::serde::{Deserialize, Serialize};
use rocket::{post, get, serde::json::Json, State};
use sqlx::PgPool;
use crate::db::Database;
use crate::models::Marker;
use crate::error::AppError;
use crate::logger;
use crate::security::ClientIp;
use std::sync::Arc;
use tokio::sync::Mutex;
use crate::security::RateLimiter;

#[derive(Serialize, Deserialize)]
#[serde(crate = "rocket::serde")]
pub struct MarkerRequest {
    pub marker_type: String,
    pub data: String,
}

#[derive(Serialize, Deserialize)]
#[serde(crate = "rocket::serde")]
pub struct MarkerResponse {
    pub id: String,
    pub marker_type: String,
    pub data: String,
    pub created_at: String,
}

#[post("/markers", data = "<marker>")]
pub async fn upload_marker(
    marker: Json<MarkerRequest>,
    pool: &State<PgPool>,
    client_ip: ClientIp,
    rate_limiter: &State<Arc<Mutex<RateLimiter>>>,
) -> Result<Json<MarkerResponse>, AppError> {
    // Check rate limit
    {
        let mut limiter = rate_limiter.inner().lock().await;
        if !limiter.is_allowed(&client_ip.0) {
            logger::log_warning(&format!("Rate limit exceeded for IP: {}", client_ip.0), None);
            return Err(AppError::Validation("Rate limit exceeded".to_string()));
        }
    }
    
    logger::log_request("POST", "/api/markers", None);
    
    let db = Database::new(pool.inner().clone());
    
    // Validate input
    if marker.marker_type.is_empty() {
        logger::log_warning("Marker type is empty", None);
        return Err(AppError::Validation("Marker type cannot be empty".to_string()));
    }
    
    if marker.data.is_empty() {
        logger::log_warning("Marker data is empty", None);
        return Err(AppError::Validation("Marker data cannot be empty".to_string()));
    }
    
    let marker = db.create_marker(&marker.marker_type, &marker.data).await.map_err(|e| {
        logger::log_error(&format!("Database error: {}", e), None);
        AppError::Database(e)
    })?;
    
    logger::info(&format!("Marker created: {}", marker.id), None);
    
    Ok(Json(MarkerResponse {
        id: marker.id,
        marker_type: marker.marker_type,
        data: marker.data,
        created_at: marker.created_at.to_rfc3339(),
    }))
}

#[get("/markers/<id>")]
pub async fn get_marker(
    id: &str,
    pool: &State<PgPool>,
    client_ip: ClientIp,
    rate_limiter: &State<Arc<Mutex<RateLimiter>>>,
) -> Result<Json<serde_json::Value>, AppError> {
    // Check rate limit
    {
        let mut limiter = rate_limiter.inner().lock().await;
        if !limiter.is_allowed(&client_ip.0) {
            logger::log_warning(&format!("Rate limit exceeded for IP: {}", client_ip.0), None);
            return Err(AppError::Validation("Rate limit exceeded".to_string()));
        }
    }
    
    logger::log_request("GET", &format!("/api/markers/{}", id), None);
    
    let db = Database::new(pool.inner().clone());
    
    let marker = match db.get_marker_by_id(id).await.map_err(|e| {
        logger::log_error(&format!("Database error: {}", e), None);
        AppError::Database(e)
    })? {
        Some(marker) => marker,
        None => {
            logger::log_warning(&format!("Marker not found: {}", id), None);
            return Err(AppError::NotFound("Marker not found".to_string()));
        }
    };
    
    logger::info(&format!("Marker retrieved: {}", id), None);
    
    Ok(Json(serde_json::json!({
        "id": marker.id,
        "marker_type": marker.marker_type,
        "data": marker.data,
        "created_at": marker.created_at.to_rfc3339()
    })))
}