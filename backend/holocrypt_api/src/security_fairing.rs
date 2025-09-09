use rocket::fairing::{Fairing, Info, Kind};
use rocket::http::Header;
use rocket::{Request, Response};
use crate::security::{SecurityHeaders, RateLimiter, ClientIp};
use std::sync::Arc;
use tokio::sync::Mutex;

pub struct SecurityFairing;

#[rocket::async_trait]
impl Fairing for SecurityFairing {
    fn info(&self) -> Info {
        Info {
            name: "Security Fairing",
            kind: Kind::Response,
        }
    }

    async fn on_response(&self, request: &Request<'_>, response: &mut Response<'_>) {
        // Add security headers
        for (name, value) in SecurityHeaders::get_headers() {
            response.set_header(Header::new(name, value));
        }
    }
}