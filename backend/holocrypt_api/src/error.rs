use thiserror::Error;
use rocket::Request;
use rocket::response::status;
use rocket::serde::{Serialize, json::Json};

#[derive(Error, Debug)]
pub enum AppError {
    #[error("Database error: {0}")]
    Database(#[from] sqlx::Error),
    
    #[error("Authentication error: {0}")]
    Auth(#[from] bcrypt::BcryptError),
    
    #[error("JWT error: {0}")]
    Jwt(#[from] jsonwebtoken::errors::Error),
    
    #[error("Encryption error: {0}")]
    Encryption(String),
    
    #[error("Validation error: {0}")]
    Validation(String),
    
    #[error("Not found: {0}")]
    NotFound(String),
    
    #[error("Unauthorized: {0}")]
    Unauthorized(String),
    
    #[error("Internal server error")]
    Internal,
}

impl From<AppError> for rocket::response::status::Custom<String> {
    fn from(error: AppError) -> Self {
        match error {
            AppError::Validation(msg) => rocket::response::status::Custom(
                rocket::http::Status::BadRequest,
                msg,
            ),
            AppError::NotFound(msg) => rocket::response::status::Custom(
                rocket::http::Status::NotFound,
                msg,
            ),
            AppError::Unauthorized(msg) => rocket::response::status::Custom(
                rocket::http::Status::Unauthorized,
                msg,
            ),
            _ => rocket::response::status::Custom(
                rocket::http::Status::InternalServerError,
                "Internal server error".to_string(),
            ),
        }
    }
}

#[derive(Serialize)]
struct ErrorResponse {
    message: String,
    status: u16,
}

#[catch(404)]
pub fn not_found(_req: &Request) -> status::NotFound<Json<ErrorResponse>> {
    status::NotFound(Json(ErrorResponse {
        message: "Not found".to_string(),
        status: 404,
    }))
}

#[catch(500)]
pub fn internal_error(_req: &Request) -> status::Custom<Json<ErrorResponse>> {
    status::Custom(
        rocket::http::Status::InternalServerError,
        Json(ErrorResponse {
            message: "Internal server error".to_string(),
            status: 500,
        })
    )
}