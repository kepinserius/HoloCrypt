use rsa::{RsaPrivateKey, RsaPublicKey};
use ed25519_dalek::{SigningKey, VerifyingKey, Signature, Signer, Verifier};
use rand::rngs::OsRng;
use rand::RngCore;

pub struct RsaKeyPair {
    private_key: RsaPrivateKey,
    public_key: RsaPublicKey,
}

impl RsaKeyPair {
    pub fn generate(bits: usize) -> Result<Self, Box<dyn std::error::Error>> {
        let mut rng = OsRng;
        let private_key = RsaPrivateKey::new(&mut rng, bits)?;
        let public_key = private_key.to_public_key();
        Ok(RsaKeyPair { private_key, public_key })
    }
    
    pub fn public_key(&self) -> &RsaPublicKey {
        &self.public_key
    }
    
    pub fn private_key(&self) -> &RsaPrivateKey {
        &self.private_key
    }
}

pub struct Ed25519KeyPair {
    keypair: SigningKey,
}

impl Ed25519KeyPair {
    pub fn generate() -> Self {
        let mut rng = OsRng;
        let mut bytes = [0u8; 32];
        rng.fill_bytes(&mut bytes);
        let keypair = SigningKey::from_bytes(&bytes);
        Ed25519KeyPair { keypair }
    }
    
    pub fn public_key(&self) -> VerifyingKey {
        self.keypair.verifying_key()
    }
    
    pub fn sign(&self, message: &[u8]) -> Signature {
        self.keypair.sign(message)
    }
    
    pub fn verify(&self, message: &[u8], signature: &Signature) -> Result<(), ed25519_dalek::SignatureError> {
        self.keypair.verifying_key().verify(message, signature)
    }
}