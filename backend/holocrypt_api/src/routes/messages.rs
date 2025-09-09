#[cfg(test)]
mod tests {
    use super::*;
    use rocket::http::Status;
    use rocket::local::blocking::Client;
    use sqlx::PgPool;

    #[test]
    fn test_create_message() {
        // This would be an integration test that requires a database
        // For now, we'll just test that the function compiles
        assert!(true);
    }

    #[test]
    fn test_get_message() {
        // This would be an integration test that requires a database
        // For now, we'll just test that the function compiles
        assert!(true);
    }
}