use sqlx::PgPool;
use crate::models::{User, Message, Marker};
use crate::performance::PerformanceMonitor;
use std::collections::HashMap;
use std::sync::Arc;
use tokio::sync::RwLock;
use std::time::{SystemTime, UNIX_EPOCH};

pub struct Database {
    pool: PgPool,
    user_cache: Arc<RwLock<HashMap<String, (User, u64)>>>, // (user, expiry_timestamp)
    message_cache: Arc<RwLock<HashMap<String, (Message, u64)>>>,
    marker_cache: Arc<RwLock<HashMap<String, (Marker, u64)>>>,
    cache_ttl: u64, // in seconds
}

impl Database {
    pub fn new(pool: PgPool) -> Self {
        Self {
            pool,
            user_cache: Arc::new(RwLock::new(HashMap::new())),
            message_cache: Arc::new(RwLock::new(HashMap::new())),
            marker_cache: Arc::new(RwLock::new(HashMap::new())),
            cache_ttl: 300, // 5 minutes
        }
    }
    
    fn get_timestamp(&self) -> u64 {
        SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .expect("Time went backwards")
            .as_secs()
    }
    
    async fn clean_cache<T>(cache: &Arc<RwLock<HashMap<String, (T, u64)>>>, ttl: u64, current_time: u64) {
        let mut cache = cache.write().await;
        cache.retain(|_, (_, expiry)| *expiry > current_time - ttl);
    }
    
    // User operations
    pub async fn create_user(&self, username: &str, password_hash: &str) -> Result<User, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("create_user");
        
        let user = sqlx::query_as!(
            User,
            "INSERT INTO users (id, username, password_hash, created_at) VALUES ($1, $2, $3, $4) RETURNING id, username, password_hash, created_at",
            uuid::Uuid::new_v4().to_string(),
            username,
            password_hash,
            chrono::Utc::now()
        )
        .fetch_one(&self.pool)
        .await?;
        
        // Add to cache
        let mut cache = self.user_cache.write().await;
        let expiry = self.get_timestamp() + self.cache_ttl;
        cache.insert(user.id.clone(), (user.clone(), expiry));
        cache.insert(user.username.clone(), (user.clone(), expiry));
        
        Ok(user)
    }
    
    pub async fn get_user_by_username(&self, username: &str) -> Result<Option<User>, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("get_user_by_username");
        
        // Check cache first
        {
            let cache = self.user_cache.read().await;
            if let Some((user, expiry)) = cache.get(username) {
                if *expiry > self.get_timestamp() {
                    return Ok(Some(user.clone()));
                }
            }
        }
        
        // Clean cache
        let current_time = self.get_timestamp();
        Self::clean_cache(&self.user_cache, self.cache_ttl, current_time).await;
        
        let user = sqlx::query_as!(
            User,
            "SELECT id, username, password_hash, created_at FROM users WHERE username = $1",
            username
        )
        .fetch_optional(&self.pool)
        .await?;
        
        // Add to cache if found
        if let Some(ref user) = user {
            let mut cache = self.user_cache.write().await;
            let expiry = self.get_timestamp() + self.cache_ttl;
            cache.insert(user.id.clone(), (user.clone(), expiry));
            cache.insert(user.username.clone(), (user.clone(), expiry));
        }
        
        Ok(user)
    }
    
    pub async fn get_user_by_id(&self, id: &str) -> Result<Option<User>, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("get_user_by_id");
        
        // Check cache first
        {
            let cache = self.user_cache.read().await;
            if let Some((user, expiry)) = cache.get(id) {
                if *expiry > self.get_timestamp() {
                    return Ok(Some(user.clone()));
                }
            }
        }
        
        // Clean cache
        let current_time = self.get_timestamp();
        Self::clean_cache(&self.user_cache, self.cache_ttl, current_time).await;
        
        let user = sqlx::query_as!(
            User,
            "SELECT id, username, password_hash, created_at FROM users WHERE id = $1",
            id
        )
        .fetch_optional(&self.pool)
        .await?;
        
        // Add to cache if found
        if let Some(ref user) = user {
            let mut cache = self.user_cache.write().await;
            let expiry = self.get_timestamp() + self.cache_ttl;
            cache.insert(user.id.clone(), (user.clone(), expiry));
            cache.insert(user.username.clone(), (user.clone(), expiry));
        }
        
        Ok(user)
    }
    
    // Message operations
    pub async fn create_message(&self, content: &str, sender_id: &str, recipient_id: &str, marker_id: &str, is_encrypted: bool) -> Result<Message, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("create_message");
        
        let message = sqlx::query_as!(
            Message,
            "INSERT INTO messages (id, content, sender_id, recipient_id, marker_id, is_encrypted, created_at) VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id, content, sender_id, recipient_id, marker_id, is_encrypted, created_at",
            uuid::Uuid::new_v4().to_string(),
            content,
            sender_id,
            recipient_id,
            marker_id,
            is_encrypted,
            chrono::Utc::now()
        )
        .fetch_one(&self.pool)
        .await?;
        
        // Add to cache
        let mut cache = self.message_cache.write().await;
        let expiry = self.get_timestamp() + self.cache_ttl;
        cache.insert(message.id.clone(), (message.clone(), expiry));
        
        Ok(message)
    }
    
    pub async fn get_message_by_id(&self, id: &str) -> Result<Option<Message>, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("get_message_by_id");
        
        // Check cache first
        {
            let cache = self.message_cache.read().await;
            if let Some((message, expiry)) = cache.get(id) {
                if *expiry > self.get_timestamp() {
                    return Ok(Some(message.clone()));
                }
            }
        }
        
        // Clean cache
        let current_time = self.get_timestamp();
        Self::clean_cache(&self.message_cache, self.cache_ttl, current_time).await;
        
        let message = sqlx::query_as!(
            Message,
            "SELECT id, content, sender_id, recipient_id, marker_id, is_encrypted, created_at FROM messages WHERE id = $1",
            id
        )
        .fetch_optional(&self.pool)
        .await?;
        
        // Add to cache if found
        if let Some(ref message) = message {
            let mut cache = self.message_cache.write().await;
            let expiry = self.get_timestamp() + self.cache_ttl;
            cache.insert(message.id.clone(), (message.clone(), expiry));
        }
        
        Ok(message)
    }
    
    // Marker operations
    pub async fn create_marker(&self, marker_type: &str, data: &str) -> Result<Marker, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("create_marker");
        
        let marker = sqlx::query_as!(
            Marker,
            "INSERT INTO markers (id, marker_type, data, created_at) VALUES ($1, $2, $3, $4) RETURNING id, marker_type, data, created_at",
            uuid::Uuid::new_v4().to_string(),
            marker_type,
            data,
            chrono::Utc::now()
        )
        .fetch_one(&self.pool)
        .await?;
        
        // Add to cache
        let mut cache = self.marker_cache.write().await;
        let expiry = self.get_timestamp() + self.cache_ttl;
        cache.insert(marker.id.clone(), (marker.clone(), expiry));
        
        Ok(marker)
    }
    
    pub async fn get_marker_by_id(&self, id: &str) -> Result<Option<Marker>, sqlx::Error> {
        let _monitor = PerformanceMonitor::new("get_marker_by_id");
        
        // Check cache first
        {
            let cache = self.marker_cache.read().await;
            if let Some((marker, expiry)) = cache.get(id) {
                if *expiry > self.get_timestamp() {
                    return Ok(Some(marker.clone()));
                }
            }
        }
        
        // Clean cache
        let current_time = self.get_timestamp();
        Self::clean_cache(&self.marker_cache, self.cache_ttl, current_time).await;
        
        let marker = sqlx::query_as!(
            Marker,
            "SELECT id, marker_type, data, created_at FROM markers WHERE id = $1",
            id
        )
        .fetch_optional(&self.pool)
        .await?;
        
        // Add to cache if found
        if let Some(ref marker) = marker {
            let mut cache = self.marker_cache.write().await;
            let expiry = self.get_timestamp() + self.cache_ttl;
            cache.insert(marker.id.clone(), (marker.clone(), expiry));
        }
        
        Ok(marker)
    }
}