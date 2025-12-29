# 1) Glossary of user-facing terms (authoritative)

**Container**

* **Vault**: the user’s encrypted space (everything lives here)

**Workspaces / Views**

* **Canvas**: Padlet-like freeform workspace (brain-dump surface)
* **Binder**: the structured “Where Everything Is” index (canonical records)
* **Life Log**: timeline view (diary/life events)

**Content objects**

* **Card**: a unit of capture (text, checklist, attachment, voice transcript)
* **Record**: a structured item in the Binder (Account, Loan, Coverage, Contact, Instruction, etc.)

**Core workflows**

* **Filing Tray**: queue of “things to review” (AI suggestions + unfinished filing)
* **File to Binder**: convert a Card into one or more Binder Records (with user confirmation)
* **Link to Existing**: merge/deduplicate by attaching to an existing Record

**Safety / family features**

* **Just-in-Case Pack**: export for emergencies (redacted print + encrypted package)
* **Guardians**: trusted contacts who can receive a Just-in-Case Pack or help with recovery
* **Check-in**: optional heartbeat mechanism that can release an encrypted pack after missed check-ins (later)

**AI**

* **Private Assistant**: on-device Gemma that helps draft filing suggestions (never sends plaintext)

**Globalization**

* **Templates & Guides**: the “Pack System” (templates, terminology, checklists, institution catalogs)

---

# 2) Product promise (user-facing)

A private Vault where you can drop Cards onto a Canvas, and your Private Assistant helps you **Sort & File** them into a Binder. When needed, you generate a Just-in-Case Pack your family can actually use—without plaintext ever leaving your device.

---

# 3) Universal data model (functional view)

## 3.1 Card (unstructured-first)

* Text / checklist / optional transcript
* Attachments (photos, PDFs)
* Canvas metadata (x/y position, grouping, links)
* Versioning metadata

**All Card content + Canvas metadata is encrypted.**

## 3.2 Binder Record (structured, canonical)

Universal primitives (labels and “required fields” are driven by Templates & Guides):

* **People & Roles**
* **Assets**
* **Liabilities**
* **Coverage & Benefits**
* **Contacts**
* **Documents & Locations**
* **Instructions / Playbooks**
* **Tasks / Reminders**

## 3.3 Designation (generalized nominee/beneficiary/TOD)

* `designationType` (from Terminology Guide)
* `designatedParty` (Person)
* `evidenceRef` (Document pointer)
* `status` (set / not set / unsure)

## 3.4 Filing Suggestion (Private Assistant output)

* Proposed Record type(s)
* Field drafts + confidence
* Evidence spans (what text supports each field)
* Suggested **Link to Existing** targets

---

# 4) Functional requirements by module (with the new terms)

## Module A — Vault setup, identity, devices

**A1. Create Vault (local-first)**

* User can create a Vault offline.
* User configures unlock: passcode + optional biometrics.

**A2. Device identity**

* Each device has a unique device ID + local keypair.
* Vault is usable without server dependency.

**Acceptance criteria**

* Vault is usable in airplane mode after setup.
* Vault cannot be opened without local authentication.

**Scope**

* MVP: A1–A2 (single device)
* v1: multi-device enrollment via QR
* v2: household multi-user (optional)

---

## Module B — E2EE and key management (non-negotiable)

**B1. Encrypt everything sensitive**

* Encrypt: Cards, Binder Records, attachments, Canvas layout metadata, links, tags, and titles.

**B2. Key hierarchy**

* Vault Root Key protected by OS secure storage.
* Per-object Data Encryption Keys; envelope encryption (ciphertext + encrypted DEK).

**B3. Key rewrapping**

* Support adding devices/Guardians by rewrapping keys client-side (server never decrypts).

**B4. Provenance**

* Record whether a field was user-entered vs Private Assistant draft; store evidence pointers (encrypted).

**Acceptance criteria**

* No plaintext user content is present in any API payload.
* Data cannot be decrypted server-side.

**Scope**

* MVP: B1–B2
* v1: B3
* v2: key rotation + advanced auditing

---

## Module C — Templates & Guides (globalization layer)

**C1. Default templates**

* Ship with a **Global Default** Templates & Guides set.

**C2. Template selection**

* User can select Templates & Guides (e.g., “Personal”, “Family”, “Business Owner”, country/region variants).

**C3. Template-driven UI**

* Binder sections/columns, required fields, examples, audit rules, and terminology labels are driven by Templates & Guides.

**C4. Template-driven Private Assistant hints**

* Private Assistant uses the same stable output schema, but adapts labels/field hints based on active Templates & Guides.

**Acceptance criteria**

* Switching Templates & Guides changes labels/checklists without migrating encrypted user data.
* Templates & Guides updates do not require uploading user data.

**Scope**

* MVP: C1–C3
* v1: signed template updates + more templates
* v2: user-created templates (optional)

---

## Module D — Canvas UX and views

**D1. Canvas (freeform board)**

* Create/move/resize Cards on a canvas; zoom/pan; clusters/grouping.

**D2. Multiple views over the same Vault data**

* **Canvas** (freeform)
* **Binder** (columns view based on Templates)
* **Life Log** (timeline)
* **Inventory** (table view; can be v1)

**D3. Links**

* Link Card↔Card, Card↔Record, Record↔Record; show backlinks.

**Acceptance criteria**

* Same objects appear consistently across Canvas/Binder/Life Log.
* Links remain intact after edits and (if enabled) sync.

**Scope**

* MVP: Canvas + Binder + Life Log + basic links
* v1: Inventory view + improved link navigation
* v2: relationship graph visualization

---

## Module E — Card capture, editing, lifecycle

**E1. Fast capture**

* 1-tap add Card.
* Attach photo/PDF to a Card.

**E2. Inbox and states**

* Default **Inbox** area for unfiled Cards.
* States: Draft / Filed / Archived.

**E3. Versioning**

* Autosave + revisions + revert.

**Acceptance criteria**

* Create a Card in < 5 seconds.
* No data loss on app crash.

**Scope**

* MVP: text + attachments + revisions
* v1: voice notes + local transcription
* v2: richer card templates

---

## Module F — Binder (structured “Where Everything Is”)

**F1. Records**

* Create/edit Records of universal types (Assets/Liabilities/Coverage/Contacts/Instructions/etc.).
* Required/optional fields are determined by Templates & Guides.

**F2. Audit mode**

* “What’s missing?” checklist driven by Templates & Guides.
* Each Record shows “Last reviewed”.

**F3. Cross-linking**

* Link a Coverage Record to a Designation, link a Loan to an Asset, link an Agent Contact to a Coverage, etc.

**Acceptance criteria**

* User can build a minimal “critical set” Binder and export it.
* Audit mode correctly flags missing critical Records/fields.

**Scope**

* MVP: core Record types + linking
* v1: completeness scoring + staleness
* v2: AI-guided audit

---

## Module G — Private Assistant (on-device Gemma) and Filing Tray

**G1. Analyze Card**

* Private Assistant classifies a Card and drafts 0–N filing suggestions.

**G2. Draft Record fields**

* For each suggested Record, draft fields with:

  * confidence score
  * evidence spans (highlighted in the Card)
  * provenance (AI vs user)

**G3. Filing Tray**

* Central queue showing “ready to file” suggestions and incomplete filing.
* Actions: **File to Binder**, **Link to Existing**, Ignore, Snooze.

**G4. Context firewall**

* Default: only current Card.
* Optional: minimal local retrieval of related snippets (explicit user opt-in).
* Never uploads plaintext.

**Acceptance criteria**

* No filing becomes canonical Binder data without user confirmation (default).
* Evidence is shown for each AI-filled field.
* Works offline.

**Scope**

* MVP: classify + draft + Filing Tray + File to Binder
* v1: stronger dedup for Link to Existing
* v2: local embeddings + richer retrieval

---

## Module H — Local search and retrieval

**H1. Keyword search**

* Search Cards, Records, attachment names, and links locally.

**H2. Filters**

* By view/type/status/date/tags.

**H3. Optional semantic search**

* Local embeddings + encrypted index at rest (no upload).

**Acceptance criteria**

* Search works offline.
* Filters return correct subsets.

**Scope**

* MVP: H1–H2
* v1/v2: H3

---

## Module I — Attachments and document handling

**I1. Encrypted attachments**

* Encrypt attachments client-side; streaming encryption for large files.

**I2. Import flows**

* Camera attach, file import; link to Cards and/or Records.

**I3. Reuse**

* One attachment can be referenced by multiple Cards/Records without duplication.

**Acceptance criteria**

* Attachments cannot be opened without Vault unlock.
* Linking remains consistent across views.

**Scope**

* MVP: I1–I2
* v1: scanning + annotation
* v2: local OCR + classification

---

## Module J — Just-in-Case Pack (export and portability)

**J1. Redacted print export**

* Produce a printable “quick binder” with redaction profiles (template-driven).

**J2. Encrypted archive export**

* Encrypted archive for backup/transfer; import restores Vault.

**J3. Export profiles**

* “Quick Sheet”, “Full Binder”, “Contacts Only” (template-driven).

**Acceptance criteria**

* Default redaction never includes restricted identifiers.
* Encrypted archive cannot be opened without keys.

**Scope**

* MVP: J1–J2
* v1: multiple profiles
* v2: audience-specific profiles (medical vs estate)

---

## Module K — Ciphertext-only sync (optional MVP, core in v1)

**K1. Ciphertext sync**

* Sync blobs + encrypted key bundles + minimal sync metadata only.

**K2. Offline queue**

* Queue edits and replay when online.

**K3. Conflict handling**

* MVP: last-writer-wins for Cards with revision retention.
* v1: Record-level conflict resolution UI (keep both, prompt user).

**Acceptance criteria**

* No silent data loss from conflicts.
* Multi-device edits do not corrupt Vault state.

**Scope**

* MVP: optional (local-only acceptable)
* v1: full sync + conflicts
* v2: household collaboration (ciphertext)

---

## Module L — Guardians, recovery, and Check-in (later)

**L1. Guardians**

* Manage trusted contacts who can receive a Just-in-Case Pack.

**L2. Guardian pack**

* Create a Just-in-Case Pack encrypted to Guardian public keys.

**L3. Recovery**

* Backup Phrase (v1) and/or guardian threshold recovery (v2).

**L4. Check-in**

* If enabled, missed check-ins can trigger release of an encrypted Guardian pack (v2).

**Acceptance criteria**

* Guardians cannot access anything beyond what the encrypted pack allows.
* Revocation is supported by reissuing packs and rotating pack keys.

**Scope**

* MVP: export only (no Guardians)
* v1: Guardians + Backup Phrase
* v2: threshold recovery + Check-in

---

## Module M — Reminders, audits, lifecycle prompts

**M1. Review reminders**

* Default 6-month review reminder; configurable.

**M2. “Worth filing” nudges**

* If Private Assistant detects a likely Asset/Liability/Coverage/Contact, nudge user to file.

**Acceptance criteria**

* Reminders work offline via local notifications.
* Audit flows are actionable and template-driven.

**Scope**

* MVP: M1
* v1: M2 + staleness scoring
* v2: AI-guided audit runbooks

---

## Module N — Settings, transparency, and controls

**N1. Vault safety controls**

* Auto-lock timer, biometric toggle, privacy blur.

**N2. Private Assistant controls**

* Enable/disable; analysis mode; context scope; run-on-charging.

**N3. Transparency**

* Clear “What leaves your device” page: ciphertext-only storage and sync.

**Acceptance criteria**

* User can disable the Private Assistant without losing core Vault utility.
* Security settings apply immediately.

**Scope**

* MVP: N1 + basic N2
* v1: model management polish
* v2: advanced governance

---

# 5) MVP scope (using the new terms)

**MVP = Vault + Canvas + Binder + Life Log + Filing Tray**

* Vault (local-only E2EE)
* Canvas (freeform Cards) + Binder (columns) + Life Log (timeline)
* Private Assistant drafts filing suggestions into the Filing Tray
* File to Binder (confirm-based) + basic Link to Existing
* Local search
* Just-in-Case Pack: redacted print + encrypted archive
* Basic reminders


