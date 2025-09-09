use rocket::http::Status;
use rocket::request::{self, FromRequest, Request};
use rocket::outcome::Outcome;
use std::collections::HashMap;
use std::time::{SystemTime, UNIX_EPOCH};

pub struct SecurityHeaders;

impl SecurityHeaders {
    pub fn get_headers() -> HashMap<String, String> {
        let mut headers = HashMap::new();
        headers.insert("X-Content-Type-Options".to_string(), "nosniff".to_string());
        headers.insert("X-Frame-Options".to_string(), "DENY".to_string());
        headers.insert("X-XSS-Protection".to_string(), "1; mode=block".to_string());
        headers.insert("Strict-Transport-Security".to_string(), "max-age=31536000; includeSubDomains".to_string());
        headers.insert("Content-Security-Policy".to_string(), "default-src 'self'".to_string());
        headers
    }
}

pub struct RateLimiter {
    requests: HashMap<String, Vec<u64>>, // IP -> timestamps
    max_requests: usize,
    time_window: u64, // in seconds
}

impl RateLimiter {
    pub fn new(max_requests: usize, time_window: u64) -> Self {
        Self {
            requests: HashMap::new(),
            max_requests,
            time_window,
        }
    }
    
    pub fn is_allowed(&mut self, ip: &str) -> bool {
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .expect("Time went backwards")
            .as_secs();
        
        let timestamps = self.requests.entry(ip.to_string()).or_insert_with(Vec::new);
        
        // Remove old timestamps
        timestamps.retain(|&timestamp| now - timestamp < self.time_window);
        
        // Check if we're under the limit
        if timestamps.len() < self.max_requests {
            timestamps.push(now);
            true
        } else {
            false
        }
    }
}

pub struct ClientIp(String);

#[rocket::async_trait]
impl<'r> FromRequest<'r> for ClientIp {
    type Error = ();
    
    async fn from_request(request: &'r Request<'_>) -> request::Outcome<Self, Self::Error> {
        // Try to get the real IP from headers first
        let ip = request.headers().get_one("X-Real-IP")
            .or_else(|| request.headers().get_one("X-Forwarded-For"))
            .map(|s| s.split(',').next().unwrap_or(s).trim())
            .or_else(|| request.client_ip().map(|ip| ip.to_string().as_str()));
        
        match ip {
            Some(ip) => Outcome::Success(ClientIp(ip.to_string())),
            None => Outcome::Failure((Status::BadRequest, ())),
        }
    }
}