# VaultNBinder

An encrypted personal vault app with local-first E2EE architecture. Capture thoughts on a freeform Canvas, organize them into a structured Binder, and track life events in a Timeline - all with zero-knowledge encryption.

## Features

- **Canvas**: Padlet-like freeform workspace for brain-dumping Cards
- **Binder**: Structured "Where Everything Is" index with Records (Assets, Liabilities, Coverage, Contacts, etc.)
- **Life Log**: Timeline view for diary/life events
- **E2EE**: End-to-end encryption - your data never leaves your device unencrypted
- **Local-first**: Works fully offline
- **Just-in-Case Pack**: Export for emergencies (redacted print + encrypted archive)

## Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter (iOS, Android, macOS, Windows, Linux, Web) |
| State Management | Riverpod |
| Local Database | Drift + SQLCipher |
| Encryption | cryptography (Argon2id + XChaCha20-Poly1305) |
| Navigation | go_router |
| Backend | Serverpod Cloud (ciphertext-only sync) |
| Local AI | flutter_gemma (planned) |

## Project Structure (Monorepo)

```
vaultnbinder/
├── lib/                      # Flutter app source
├── vaultnbinder_server/      # Serverpod backend
├── vaultnbinder_client/      # Generated Serverpod client
├── android/                  # Android platform
├── ios/                      # iOS platform
├── macos/                    # macOS platform
├── web/                      # Web platform
├── windows/                  # Windows platform
└── linux/                    # Linux platform
```

### Flutter App (`lib/`)

```
lib/
├── main.dart                 # App entry point
├── bootstrap.dart            # Initialization
├── core/                     # Shared infrastructure
│   ├── errors/              # Error handling utilities
│   │   ├── app_exception.dart
│   │   ├── error_handler.dart
│   │   └── async_value_extensions.dart
│   ├── theme/               # App theming
│   └── widgets/             # Shared widgets
│       ├── app_lifecycle_observer.dart
│       ├── error_boundary.dart
│       └── splash_screen.dart
├── encryption/              # E2EE layer
│   ├── data/services/
│   │   ├── crypto_service.dart
│   │   └── secure_storage_service.dart
│   └── providers/
├── database/                # Drift + SQLCipher
│   ├── database.dart        # Main database with SQLCipher
│   ├── tables/              # Table definitions
│   │   ├── cards_table.dart
│   │   ├── records_table.dart
│   │   ├── attachments_table.dart
│   │   ├── life_log_entries_table.dart
│   │   ├── filing_suggestions_table.dart
│   │   ├── canvas_positions_table.dart
│   │   ├── card_record_links_table.dart
│   │   └── sync_metadata_table.dart
│   ├── daos/                # Data Access Objects
│   │   ├── cards_dao.dart
│   │   ├── records_dao.dart
│   │   ├── attachments_dao.dart
│   │   ├── life_log_dao.dart
│   │   ├── filing_suggestions_dao.dart
│   │   └── sync_dao.dart
│   └── providers/           # Riverpod providers
├── features/
│   ├── vault/              # Unlock/lock/setup
│   ├── canvas/             # Freeform board
│   │   └── presentation/
│   │       ├── screens/canvas_screen.dart
│   │       └── widgets/
│   │           ├── canvas_board.dart
│   │           └── canvas_card.dart
│   ├── binder/             # Structured records
│   │   ├── domain/
│   │   │   ├── entities/record_entity.dart
│   │   │   └── repositories/record_repository.dart
│   │   ├── data/
│   │   │   └── repositories/record_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/record_providers.dart
│   │       ├── screens/
│   │       │   ├── binder_screen.dart
│   │       │   ├── record_detail_screen.dart
│   │       │   ├── record_editor_screen.dart
│   │       │   └── link_cards_screen.dart
│   │       └── widgets/
│   │           ├── record_card.dart
│   │           └── category_chip.dart
│   ├── life_log/           # Timeline view
│   │   ├── domain/
│   │   │   ├── entities/life_log_entry.dart
│   │   │   └── repositories/life_log_repository.dart
│   │   ├── data/
│   │   │   └── repositories/life_log_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/life_log_providers.dart
│   │       ├── screens/
│   │       │   ├── life_log_screen.dart
│   │       │   ├── entry_detail_screen.dart
│   │       │   └── entry_editor_screen.dart
│   │       └── widgets/
│   │           ├── entry_card.dart
│   │           └── month_calendar.dart
│   ├── attachments/        # File attachments
│   │   ├── domain/
│   │   │   ├── entities/attachment_entity.dart
│   │   │   └── repositories/attachment_repository.dart
│   │   ├── data/
│   │   │   ├── repositories/attachment_repository_impl.dart
│   │   │   └── services/file_storage_service.dart
│   │   └── presentation/
│   │       ├── providers/attachment_providers.dart
│   │       └── widgets/
│   │           ├── attachment_picker.dart
│   │           └── attachment_list.dart
│   ├── cards/              # Card capture/edit
│   │   ├── domain/
│   │   │   ├── entities/card_entity.dart
│   │   │   └── repositories/card_repository.dart
│   │   ├── data/
│   │   │   └── repositories/card_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/card_providers.dart
│   │       ├── screens/card_editor_screen.dart
│   │       └── widgets/quick_capture_sheet.dart
│   ├── filing_tray/        # AI suggestions
│   ├── onboarding/         # User onboarding
│   │   └── presentation/
│   │       ├── providers/onboarding_providers.dart
│   │       ├── screens/onboarding_screen.dart
│   │       └── widgets/onboarding_page.dart
│   ├── settings/           # App settings
│   │   ├── domain/
│   │   │   └── entities/app_settings.dart
│   │   └── presentation/
│   │       ├── providers/settings_providers.dart
│   │       ├── screens/settings_screen.dart
│   │       └── widgets/
│   │           ├── settings_section.dart
│   │           └── settings_tile.dart
│   └── sync/               # Cloud sync
│       ├── domain/
│       │   └── entities/sync_entities.dart
│       ├── data/
│       │   └── services/
│       │       ├── sync_service.dart
│       │       ├── sync_orchestrator.dart
│       │       └── offline_queue_service.dart
│       └── presentation/
│           └── providers/sync_providers.dart
└── routing/                # go_router config
```

## Security Architecture

```
User Passcode
     │
     ▼ Argon2id (64MB, 3 iterations)
┌────────────────────────┐
│   Vault Root Key (VRK) │  ← Stored in OS Keychain
└────────────────────────┘
     │
     ├──► SQLCipher Key (DB encryption)
     │
     └──► Per-Object DEKs (envelope encryption)
           ├── Card DEKs
           ├── Record DEKs
           └── Attachment DEKs
```

**Key Security Properties:**
- VRK never leaves device in plaintext
- Server is zero-knowledge (ciphertext only)
- Per-object DEKs limit blast radius
- XChaCha20-Poly1305 authenticated encryption

## Getting Started

### Prerequisites

- Flutter SDK 3.24+
- Dart 3.24+
- Xcode 15+ (for iOS/macOS builds)
- Android Studio (for Android builds)

### Build Status

| Platform | Status |
|----------|--------|
| Android | ✅ Debug APK builds successfully |
| iOS | ✅ Builds (requires Xcode team configuration) |
| macOS | ✅ Supported |
| Web | ✅ Supported |

### Installation

```bash
# Clone the repository
git clone <repo-url>
cd vaultnbinder

# Install dependencies
flutter pub get

# Run code generation
dart run build_runner build

# Run the app
flutter run
```

### Running on Different Platforms

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# macOS
flutter run -d macos

# Web
flutter run -d chrome
```

## Development

### Code Generation

After modifying freezed classes or Drift tables:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Testing

```bash
flutter test
```

### Serverpod Cloud

**Production URLs:**
| Service | URL |
|---------|-----|
| Web | https://vaultnbinder.serverpod.space/ |
| API | https://vaultnbinder.api.serverpod.space/ |
| Insights | https://vaultnbinder.insights.serverpod.space/ |

**Deployment:**

```bash
# Install Serverpod Cloud CLI (one-time)
dart pub global activate serverpod_cloud_cli
scloud version

# Login to Serverpod Cloud
scloud auth login

# First-time setup (from server directory)
cd vaultnbinder_server
scloud launch

# Subsequent deployments
scloud deploy

# Check deployment status
scloud deployment show
```

### Server Development

```bash
# Start local Postgres via Docker
cd vaultnbinder_server
docker-compose up -d

# Run the server locally
dart run bin/main.dart

# Generate Serverpod code after model changes
serverpod generate
```

## Implementation Status

### Phase 1: Foundation (Complete)
- [x] Project structure
- [x] Dependencies configured
- [x] CryptoService (Argon2id + XChaCha20-Poly1305)
- [x] SecureStorageService
- [x] Vault creation/unlock flow
- [x] VaultStateProvider with Riverpod
- [x] go_router with vault guard
- [x] Vault Setup/Unlock screens
- [x] Main app shell with navigation

### Phase 2: Local Database (Complete)
- [x] Drift schema implementation (8 tables)
- [x] SQLCipher integration with VRK-derived key
- [x] DAOs for Cards, Records, Attachments, LifeLog, FilingSuggestions, Sync
- [x] Vault-gated database providers

### Phase 3: Canvas View (Complete)
- [x] Card domain entities with freezed (CardModel, CanvasPositionModel)
- [x] CardRepository with per-card DEK encryption
- [x] Card providers with Riverpod (streams, notifiers, view state)
- [x] Canvas board with pan/zoom gesture handling
- [x] Draggable cards with position persistence
- [x] Quick capture bottom sheet
- [x] Full card editor screen with type selector

### Phase 4: Binder View (Complete)
- [x] Record domain entities with freezed sealed classes
  - 8 record types: Asset, Liability, Coverage, Contact, Medical, Credential, Document, Custom
  - Type-specific data classes (AssetData, LiabilityData, etc.)
- [x] RecordRepository with per-record DEK encryption
- [x] Record providers with Riverpod (streams, notifiers, filters)
- [x] Binder screen with category filter chips and record counts
- [x] Record detail screen with type-specific field display
- [x] Record editor screen with dynamic forms per type
- [x] Card↔Record linking screen with multi-select

### Phase 5: Attachments + Life Log (Complete)
- [x] Attachment domain entities with file type detection
- [x] Streaming file encryption (1MB chunks) with XChaCha20-Poly1305
- [x] FileStorageService for encrypted file persistence
- [x] AttachmentRepository with per-file DEK encryption
- [x] Attachment providers with Riverpod
- [x] Photo/file picker with camera, gallery, and file support
- [x] Attachment list widget with preview support
- [x] LifeLog domain entities (diary, event, milestone, memory types)
- [x] LifeLogRepository with encrypted title/content/location
- [x] LifeLog providers with date filtering
- [x] Timeline screen with calendar navigation
- [x] Entry editor with mood and tag support
- [x] Entry detail screen

### Phase 6: Search + Filing Tray (Complete)
- [x] Local full-text search
- [x] Filing Tray UI
- [x] Manual filing workflow

### Phase 7: Gemma Integration (Complete)
- [x] flutter_gemma package setup
- [x] GGUF model download UI
- [x] GemmaService for inference
- [x] Card analysis with JSON output
- [x] FilingSuggestion parsing

### Phase 8: Just-in-Case Pack (Complete)
- [x] Redacted PDF export
- [x] Encrypted archive export
- [x] Import from archive

### Phase 9: Serverpod Backend (Complete)
- [x] Serverpod project setup
- [x] Data models (Vault, Device, CipherBlob, CloudBackup)
- [x] Sync endpoint with delta sync
- [x] Device registration endpoint
- [x] Backup endpoint

### Phase 10: Sync Integration (Complete)
- [x] SyncService for Serverpod communication
- [x] OfflineQueueService with Drift tables
- [x] SyncOrchestrator for coordinating sync
- [x] Conflict detection and resolution
- [x] Background sync support

### Phase 11: Polish (Complete)
- [x] Settings screen with all configuration options
- [x] Auto-lock timer with configurable timeout
- [x] Biometrics configuration UI
- [x] Onboarding flow for new users
- [x] Error handling utilities (AppException, ErrorHandler)
- [x] AsyncValue extensions for consistent error UI
- [x] App lifecycle observer for auto-lock
- [x] Theme switching (light/dark/system)
- [x] Hide content in app switcher option
- [x] Splash screen

## Architecture Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Encryption | XChaCha20-Poly1305 | Modern AEAD, no nonce reuse issues |
| Key Derivation | Argon2id | Memory-hard, resistant to GPU attacks |
| State Management | Riverpod | Type-safe, testable, async-friendly |
| Database | Drift + SQLCipher | Reactive, type-safe, encrypted |

## License

Proprietary - All rights reserved

## Contributing

This is a private project. Contact the maintainer for contribution guidelines.
