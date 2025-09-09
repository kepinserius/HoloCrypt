# HoloCrypt Technical Overview

## Architecture

HoloCrypt is composed of several components working together to provide a secure, AR-based messaging platform:

1. **Mobile Application (Flutter)**
   - Cross-platform AR experience (iOS/Android)
   - ARCore (Android) and ARKit (iOS) integration
   - End-to-end encryption implementation
   - Zero-knowledge proof authentication

2. **Backend API (Rust)**
   - High-performance, secure API built with Rocket
   - PostgreSQL database for metadata storage
   - Cryptographic operations (AES-256, ChaCha20, RSA, Ed25519)
   - ZKP verification and authentication

3. **Cryptography Libraries**
   - Symmetric encryption: AES-256-GCM, ChaCha20
   - Asymmetric encryption: RSA, Ed25519
   - Zero-knowledge proofs: zk-SNARKs, Bulletproofs

## Security Model

### End-to-End Encryption
Messages are encrypted on the client side before being sent to the server. Only the intended recipient can decrypt the message using their private key.

### Zero-Knowledge Authentication
Users prove ownership of messages without revealing their private keys. This is accomplished through zero-knowledge proofs that verify the user's credentials without exposing sensitive information.

### AR Marker Security
Markers are generated with cryptographic signatures to prevent tampering. Each marker is uniquely tied to a specific message and recipient.

## Data Flow

1. **Message Creation**
   - User creates a message in the Flutter app
   - Message is encrypted with recipient's public key
   - Encrypted message is sent to backend
   - Backend stores encrypted message and metadata

2. **Marker Generation**
   - System generates AR marker (QR code, 3D model, etc.)
   - Marker is cryptographically signed
   - Marker is linked to encrypted message

3. **Message Retrieval**
   - User points camera at marker
   - App recognizes marker and retrieves message ID
   - App fetches encrypted message from backend
   - User proves ownership via ZKP
   - Message is decrypted and displayed in AR