# DevPost Submission: VaultNBinder

> Copy this content to your DevPost project page

---

## Project Title

**VaultNBinder - Your Encrypted Life Butler**

---

## Tagline (Short Description)

A zero-knowledge personal vault with on-device AI - capture, organize, and protect your life's most important information.

---

## Inspiration

We've all been there: scrambling to find an insurance policy number during an emergency, forgetting where we stored that important password, or realizing our "system" of scattered notes has failed us again.

The tools we have today force a choice: convenience OR privacy. Cloud apps that sync everywhere but read your data. Local apps that are private but trapped on one device.

We wanted a butler that keeps all our secrets - and actually keeps them secret.

---

## What it does

VaultNBinder is a personal life assistant with three integrated views:

**Canvas** - A freeform workspace for capturing anything: thoughts, photos, voice memos, checklists. Drag cards anywhere, zoom out to see the big picture.

**Binder** - Structured organization for what matters: assets, insurance policies, medical records, credentials, contacts, and more. Eight purpose-built record types with smart fields.

**Life Log** - A timeline of your life. Diary entries, milestones, and memories - all searchable by date, mood, and tags.

**Private AI Assistant** - Ask questions about your data, get smart tag suggestions, generate summaries. Powered by Gemma running 100% on-device. Your data never leaves your phone.

**Zero-Knowledge Sync** - Multi-device access powered by Serverpod Cloud, but with a twist: the server only stores encrypted blobs. Even we can't read your data.

---

## How we built it

### Frontend: Flutter
- **State Management:** Riverpod for type-safe, testable state
- **Database:** Drift + SQLCipher for encrypted local storage
- **Navigation:** go_router with vault-aware guards
- **Platforms:** iOS, Android, macOS, Windows, Linux, Web

### Backend: Serverpod Cloud
- **Authentication:** Ed25519 challenge-response (passwordless, no secrets on server)
- **Sync:** Delta sync protocol with encrypted blob storage
- **Endpoints:** Auth, Vault, Device, Sync, Backup, Model delivery
- **Zero-Knowledge:** Server stores only ciphertext - can't decrypt anything

### Security Stack
- **Key Derivation:** Argon2id (64MB memory, 3 iterations)
- **Encryption:** XChaCha20-Poly1305 (modern AEAD, no nonce reuse issues)
- **Architecture:** Per-object DEKs for envelope encryption
- **Storage:** Vault Root Key in OS Keychain, never transmitted

### On-Device AI
- **Model:** Gemma 3 Nano (FunctionGemma 270M)
- **Inference:** flutter_gemma package
- **Privacy:** 100% local processing, no API calls
- **Features:** Chat, tagging, summarization, filing suggestions

### Design System
- **Philosophy:** "Heritage Archive" - warm, tactile, premium feel
- **Inspiration:** Archival libraries, brass fixtures, premium stationery
- **Typography:** Source Serif 4 + DM Sans
- **Icons:** Phosphor Icons

---

## Challenges we ran into

**Encryption Performance:** Encrypting large attachments (photos, documents) could block the UI. We solved this with streaming encryption - processing 1MB chunks with XChaCha20-Poly1305.

**On-Device AI on Desktop:** flutter_gemma's `fromAsset()` doesn't work on macOS/Windows/Linux. We built a Serverpod endpoint to deliver the model URL, with automatic fallback to Google's hosted Gemma.

**Zero-Knowledge Sync Conflicts:** When the same record changes on two devices offline, which wins? We implemented last-write-wins with full audit trail, plus user notification of conflicts.

**Challenge-Response Auth:** Traditional JWT auth requires storing secrets. We implemented Ed25519 challenge-response: server sends random bytes, client signs with private key, server verifies with public key. No password ever touches the network.

---

## Accomplishments that we're proud of

- **True Zero-Knowledge:** Our Serverpod backend literally cannot read user data. The encryption keys never leave the device.

- **Private AI That's Actually Useful:** The AI assistant has full context of your decrypted data but runs entirely on-device. Privacy and intelligence, together.

- **57,000+ Lines of Dart:** A complete, production-quality app with real encryption, real sync, real AI - not a prototype.

- **Heritage Archive Design:** We escaped the generic tech aesthetic. VaultNBinder feels warm and premium, like a leather-bound journal.

- **Multi-Platform from Day One:** Same Flutter codebase runs on iOS, Android, macOS, Windows, Linux, and Web.

---

## What we learned

- **Serverpod Cloud is powerful:** Deploying our backend was straightforward, and the zero-config database made sync implementation much simpler.

- **SQLCipher + Drift work beautifully together:** Type-safe queries with transparent encryption - exactly what a privacy-focused app needs.

- **On-device AI is ready:** Gemma 3 Nano runs smoothly on mobile devices. The future of private AI is here.

- **Design matters:** Spending time on the Heritage Archive design system paid off. Users feel the difference between "another app" and "something special."

---

## What's next for VaultNBinder

- **Semantic Search:** Natural language queries across all vault data ("find my car insurance from last year")
- **Voice Transcription:** On-device STT for voice memo searchability
- **Family Vault Sharing:** Delegate read-only access to trusted contacts for emergencies
- **Premium Tiers:** Expanded storage and device limits via Serverpod-backed subscriptions

---

## Built With

- Flutter
- Dart
- Serverpod
- Serverpod Cloud
- Riverpod
- Drift
- SQLCipher
- XChaCha20-Poly1305
- Argon2id
- Ed25519
- flutter_gemma
- Gemma 3 Nano
- go_router

---

## Try it out

- **GitHub:** [Your repository URL]
- **Web Demo:** https://vaultnbinder.serverpod.space/
- **API:** https://vaultnbinder.api.serverpod.space/

---

## Team

[Your name/team info]

---

# Screenshots to Include

Upload these to your DevPost gallery:

1. **Vault Unlock Screen** - The secure entry point
2. **Canvas View** - Freeform cards with drag/zoom
3. **Binder View** - Category chips and record list
4. **Record Detail** - Type-specific fields
5. **Life Log** - Calendar with entries
6. **AI Assistant** - Chat interface
7. **Settings** - Security options
8. **Architecture Diagram** - Zero-knowledge flow

---

# Video

Upload your 3-minute demo video (see DEMO_VIDEO_SCRIPT.md)
