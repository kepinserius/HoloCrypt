# HoloCrypt Development Setup

## Prerequisites

- Rust (latest stable version)
- Flutter SDK (3.0 or higher)
- Android Studio / Xcode
- PostgreSQL (for backend development)
- Git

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

## Backend Setup

1. Install Rust:
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

2. Install PostgreSQL:
   ```bash
   # macOS
   brew install postgresql
   
   # Ubuntu/Debian
   sudo apt install postgresql postgresql-contrib
   ```

3. Set up the database:
   ```bash
   createdb holocrypt_dev
   ```

4. Run the backend:
   ```bash
   cd backend/holocrypt_api
   cargo run
   ```

## Frontend Setup

1. Install Flutter:
   ```bash
   # Follow official installation guide at https://docs.flutter.dev/get-started/install
   ```

2. Install dependencies:
   ```bash
   cd frontend/holocrypt_app
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Development Workflow

### Backend Development

1. Create a new feature branch:
   ```bash
   git checkout -b feature/new-feature
   ```

2. Make changes to the Rust code

3. Run tests:
   ```bash
   cargo test
   ```

4. Format code:
   ```bash
   cargo fmt
   ```

5. Commit and push changes

### Frontend Development

1. Create a new feature branch:
   ```bash
   git checkout -b feature/new-ui-feature
   ```

2. Make changes to the Dart code

3. Run tests:
   ```bash
   flutter test
   ```

4. Format code:
   ```bash
   flutter format lib/
   ```

5. Commit and push changes

## Testing

### Backend Tests

Run all backend tests:
```bash
cargo test --all
```

### Frontend Tests

Run all frontend tests:
```bash
cd frontend/holocrypt_app
flutter test
```

## Deployment

### Backend Deployment

1. Build release version:
   ```bash
   cargo build --release
   ```

2. Deploy to server

### Frontend Deployment

1. Build for Android:
   ```bash
   flutter build apk
   ```

2. Build for iOS:
   ```bash
   flutter build ios
   ```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request