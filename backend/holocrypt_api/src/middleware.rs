use rocket::request::{FromRequest, Outcome};
use rocket::http::Status;
use crate::auth::Auth;

pub struct AuthenticatedUser {
    pub user_id: String,
}

#[rocket::async_trait]
impl<'r> FromRequest<'r> for AuthenticatedUser {
    type Error = ();
    
    async fn from_request(request: &'r rocket::Request<'_>) -> Outcome<Self, Self::Error> {
        // Get the Authorization header
        let token = request.headers().get_one("Authorization");
        
        if let Some(token) = token {
            // Remove "Bearer " prefix if present
            let token = token.strip_prefix("Bearer ").unwrap_or(token);
            
            // Validate the token
            let secret = std::env::var("JWT_SECRET").unwrap_or_else(|_| "secret".to_string());
            match Auth::validate_token(token, secret.as_bytes()) {
                Ok(claims) => {
                    Outcome::Success(AuthenticatedUser {
                        user_id: claims.sub,
                    })
                },
                Err(_) => Outcome::Failure((Status::Unauthorized, ())),
            }
        } else {
            Outcome::Failure((Status::Unauthorized, ()))
        }
    }
}