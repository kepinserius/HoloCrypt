use std::time::Instant;
use log::info;

pub struct PerformanceMonitor {
    start_time: Instant,
    operation: String,
}

impl PerformanceMonitor {
    pub fn new(operation: &str) -> Self {
        Self {
            start_time: Instant::now(),
            operation: operation.to_string(),
        }
    }
    
    pub fn log_duration(&self) {
        let duration = self.start_time.elapsed();
        info!("{} took {:?}", self.operation, duration);
    }
}

impl Drop for PerformanceMonitor {
    fn drop(&mut self) {
        self.log_duration();
    }
}

// Connection pooling configuration
pub struct DatabaseConfig {
    pub max_connections: u32,
    pub min_connections: u32,
    pub acquire_timeout: u64, // in seconds
    pub idle_timeout: u64,    // in seconds
}

impl Default for DatabaseConfig {
    fn default() -> Self {
        Self {
            max_connections: 10,
            min_connections: 2,
            acquire_timeout: 30,
            idle_timeout: 600,
        }
    }
}

// Caching configuration
pub struct CacheConfig {
    pub max_entries: usize,
    pub ttl_seconds: u64,
}

impl Default for CacheConfig {
    fn default() -> Self {
        Self {
            max_entries: 1000,
            ttl_seconds: 300, // 5 minutes
        }
    }
}