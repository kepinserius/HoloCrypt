use log::{info, error, warn, debug};
use std::sync::Once;

static INIT: Once = Once::new();

pub fn init_logger() {
    INIT.call_once(|| {
        env_logger::init();
    });
}

pub fn log_request(method: &str, uri: &str, user_id: Option<&str>) {
    match user_id {
        Some(id) => info!("{} {} - User: {}", method, uri, id),
        None => info!("{} {}", method, uri),
    }
}

pub fn log_error(error: &str, user_id: Option<&str>) {
    match user_id {
        Some(id) => error!("Error: {} - User: {}", error, id),
        None => error!("Error: {}", error),
    }
}

pub fn log_warning(warning: &str, user_id: Option<&str>) {
    match user_id {
        Some(id) => warn!("Warning: {} - User: {}", warning, id),
        None => warn!("Warning: {}", warning),
    }
}

pub fn log_debug(message: &str, user_id: Option<&str>) {
    match user_id {
        Some(id) => debug!("Debug: {} - User: {}", message, id),
        None => debug!("Debug: {}", message),
    }
}