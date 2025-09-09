use holocrypt_api::{rocket, db::Database};
use rocket::local::blocking::Client;
use rocket::http::{Status, ContentType};

#[test]
fn test_register_user() {
    let rocket = rocket::build();
    let client = Client::tracked(rocket).expect("valid rocket instance");
    
    let response = client
        .post("/api/register")
        .header(ContentType::JSON)
        .body(r#"{"username": "testuser", "password": "testpass"}"#)
        .dispatch();
    
    assert_eq!(response.status(), Status::Ok);
}

#[test]
fn test_login_user() {
    let rocket = rocket::build();
    let client = Client::tracked(rocket).expect("valid rocket instance");
    
    let response = client
        .post("/api/login")
        .header(ContentType::JSON)
        .body(r#"{"username": "testuser", "password": "testpass"}"#)
        .dispatch();
    
    assert_eq!(response.status(), Status::Ok);
}

#[test]
fn test_create_message() {
    let rocket = rocket::build();
    let client = Client::tracked(rocket).expect("valid rocket instance");
    
    let response = client
        .post("/api/messages")
        .header(ContentType::JSON)
        .body(r#"{"content": "Hello, World!", "marker_id": "marker123", "recipient_id": "recipient123"}"#)
        .dispatch();
    
    // This will fail without authentication, which is expected
    assert_eq!(response.status(), Status::Unauthorized);
}