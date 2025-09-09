# HoloCrypt

A futuristic AR-based secret messaging platform that uses advanced cryptography and zero-knowledge proofs to securely display messages only when users point their smartphone camera at specific physical objects.

## Features

- **AR Secret Message Viewer**: View encrypted messages in augmented reality by pointing your camera at specially generated markers
- **End-to-End Encryption**: All messages are encrypted before leaving your device and can only be decrypted by the intended recipient
- **Zero-Knowledge Authentication**: Prove your identity to access messages without revealing sensitive information
- **Cross-Platform Mobile App**: Built with Flutter for both iOS and Android
- **Multiple Marker Types**: Choose from QR codes, image markers, or custom 3D models
- **Offline Mode**: View previously accessed messages even without an internet connection

## Tech Stack

### Frontend (Flutter)
- Cross-platform mobile app (iOS/Android)
- ARCore (Android) and ARKit (iOS) integration
- Cryptography libraries (AES-256-GCM, ChaCha20)
- QR code generation and scanning
- Local storage for offline mode

### Backend (Rust)
- High-performance API built with Rocket
- PostgreSQL database for metadata storage
- Cryptographic operations (AES-256, ChaCha20, RSA, Ed25519)
- Zero-knowledge proof verification

### Cryptography
- Symmetric encryption: AES-256-GCM, ChaCha20
- Asymmetric encryption: RSA, Ed25519
- Zero-knowledge proofs: zk-SNARKs, Bulletproofs

## Project Structure

```
holocrypt/
├── backend/
│   └── holocrypt_api/     # Rust backend API
├── frontend/
│   └── holocrypt_app/     # Flutter mobile app
├── crypto/                # Cryptography library
├── zkp/                   # Zero-knowledge proofs library
├── ar/                    # AR marker generation
├── markers/               # Marker templates and assets
├── docs/                  # Documentation
└── Cargo.toml             # Workspace configuration
```

## Getting Started

### Prerequisites
- Rust (latest stable version)
- Flutter SDK (3.0 or higher)
- Android Studio / Xcode
- PostgreSQL (for backend development)

### Backend Setup
1. Install Rust: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
2. Install PostgreSQL
3. Set up the database: `createdb holocrypt_dev`
4. Run the backend: `cd backend/holocrypt_api && cargo run`

### Frontend Setup
1. Install Flutter: Follow the official installation guide
2. Install dependencies: `cd frontend/holocrypt_app && flutter pub get`
3. Run the app: `flutter run`

## Security

HoloCrypt implements multiple layers of security:
- Messages are encrypted end-to-end using AES-256
- User authentication uses zero-knowledge proofs
- Markers are cryptographically signed to prevent tampering
- All communication is encrypted in transit

## Development

See [Development Setup](docs/development_setup.md) for detailed instructions on setting up the development environment.

## Testing

See [Test Plan](docs/test_plan.md) for comprehensive testing guidelines.

## Demo

See [Demo Script](docs/demo_script.md) for instructions on presenting HoloCrypt.

## Documentation

- [Technical Overview](docs/technical_overview.md)
- [User Guide](docs/user_guide.md)
- [Development Setup](docs/development_setup.md)
- [Test Plan](docs/test_plan.md)
- [Demo Script](docs/demo_script.md)