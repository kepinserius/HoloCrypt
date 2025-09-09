use rocket::{Route, State};
use sqlx::PgPool;
use crate::db::Database;

mod messages;
mod auth;
mod markers;

pub fn get_routes() -> Vec<Route> {
    routes![
        messages::create_message,
        messages::get_message,
        auth::register,
        auth::login,
        markers::upload_marker,
        markers::get_marker
    ]
}