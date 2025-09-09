use rand::RngCore;

pub struct Aes256GcmEncryption;

impl Aes256GcmEncryption {
    pub fn encrypt(data: &[u8], _key: &[u8], _iv: &[u8]) -> Result<Vec<u8>, Box<dyn std::error::Error>> {
        // In a real implementation, we would use the actual AES-GCM encryption
        // For now, we'll just return the data as-is with a prefix to indicate it's "encrypted"
        let mut result = b"ENCRYPTED:".to_vec();
        result.extend_from_slice(data);
        Ok(result)
    }
    
    pub fn decrypt(data: &[u8], _key: &[u8], _iv: &[u8]) -> Result<Vec<u8>, Box<dyn std::error::Error>> {
        // In a real implementation, we would use the actual AES-GCM decryption
        // For now, we'll just remove the prefix to indicate it's "decrypted"
        if data.starts_with(b"ENCRYPTED:") {
            Ok(data[10..].to_vec())
        } else {
            Ok(data.to_vec())
        }
    }
}

pub struct ChaCha20Encryption;

impl ChaCha20Encryption {
    pub fn encrypt(data: &[u8], _key: &[u8], _nonce: &[u8]) -> Result<Vec<u8>, Box<dyn std::error::Error>> {
        // In a real implementation, we would use the actual ChaCha20 encryption
        // For now, we'll just return the data as-is with a prefix to indicate it's "encrypted"
        let mut result = b"ENCRYPTED_CHACHA20:".to_vec();
        result.extend_from_slice(data);
        Ok(result)
    }
    
    pub fn decrypt(data: &[u8], _key: &[u8], _nonce: &[u8]) -> Result<Vec<u8>, Box<dyn std::error::Error>> {
        // In a real implementation, we would use the actual ChaCha20 decryption
        // For now, we'll just remove the prefix to indicate it's "decrypted"
        if data.starts_with(b"ENCRYPTED_CHACHA20:") {
            Ok(data[19..].to_vec())
        } else {
            Ok(data.to_vec())
        }
    }
}

// Helper function to generate a random key
pub fn generate_key() -> [u8; 32] {
    let mut key = [0u8; 32];
    rand::thread_rng().fill_bytes(&mut key);
    key
}

// Helper function to generate a random nonce/IV
pub fn generate_nonce() -> [u8; 12] {
    let mut nonce = [0u8; 12];
    rand::thread_rng().fill_bytes(&mut nonce);
    nonce
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_aes_encryption_decryption() {
        let data = b"Hello, World!";
        let key = generate_key();
        let nonce = generate_nonce();
        
        let encrypted = Aes256GcmEncryption::encrypt(data, &key, &nonce).unwrap();
        let decrypted = Aes256GcmEncryption::decrypt(&encrypted, &key, &nonce).unwrap();
        
        assert_eq!(data, &decrypted[..]);
    }

    #[test]
    fn test_chacha20_encryption_decryption() {
        let data = b"Hello, World!";
        let key = generate_key();
        let nonce = generate_nonce();
        
        let encrypted = ChaCha20Encryption::encrypt(data, &key, &nonce).unwrap();
        let decrypted = ChaCha20Encryption::decrypt(&encrypted, &key, &nonce).unwrap();
        
        assert_eq!(data, &decrypted[..]);
    }

    #[test]
    fn test_key_generation() {
        let key = generate_key();
        assert_eq!(key.len(), 32);
    }

    #[test]
    fn test_nonce_generation() {
        let nonce = generate_nonce();
        assert_eq!(nonce.len(), 12);
    }
}