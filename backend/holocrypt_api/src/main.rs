use rocket::{Build, Rocket};
use sqlx::{PgPool, postgres::PgPoolOptions};
use crate::security::RateLimiter;
use crate::security_fairing::SecurityFairing;
use std::sync::Arc;
use tokio::sync::Mutex;

#[macro_use]
extern crate rocket;

mod routes;
mod models;
mod db;
mod auth;
mod middleware;
mod error;
mod logger;
mod security;
mod security_fairing;
mod performance;

#[launch]
async fn rocket() -> Rocket<Build> {
    // Initialize logger
    logger::init_logger();
    
    // Initialize rate limiter
    let rate_limiter = Arc::new(Mutex::new(RateLimiter::new(100, 3600))); // 100 requests per hour
    
    // Initialize database connection with optimized settings
    let database_url = std::env::var("DATABASE_URL").unwrap_or_else(|_| "postgresql://localhost/holocrypt_dev".to_string());
    let pool = PgPoolOptions::new()
        .max_connections(10)
        .min_connections(2)
        .acquire_timeout(std::time::Duration::from_secs(30))
        .idle_timeout(Some(std::time::Duration::from_secs(600)))
        .connect(&database_url)
        .await
        .expect("Failed to connect to database");
    
    log::info!("HoloCrypt API starting up");
    
    rocket::build()
        .manage(pool)
        .manage(rate_limiter)
        .attach(SecurityFairing)
        .register("/", catchers![error::not_found, error::internal_error])
        .mount("/api", routes::get_routes())
}