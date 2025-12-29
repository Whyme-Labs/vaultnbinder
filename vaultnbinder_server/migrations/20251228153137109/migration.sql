BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "cipher_blob" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "objectId" text NOT NULL,
    "objectType" text NOT NULL,
    "ciphertext" bytea NOT NULL,
    "encryptedDek" bytea NOT NULL,
    "version" bigint NOT NULL,
    "lastModified" timestamp without time zone NOT NULL,
    "lastModifiedBy" text NOT NULL,
    "isDeleted" boolean NOT NULL DEFAULT false
);

-- Indexes
CREATE UNIQUE INDEX "cipher_blob_vault_object_unique_idx" ON "cipher_blob" USING btree ("vaultId", "objectId");
CREATE INDEX "cipher_blob_vault_modified_idx" ON "cipher_blob" USING btree ("vaultId", "lastModified");
CREATE INDEX "cipher_blob_vault_type_idx" ON "cipher_blob" USING btree ("vaultId", "objectType");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "cloud_backup" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "backupId" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "createdByDevice" text NOT NULL,
    "sizeBytes" bigint NOT NULL,
    "encryptedData" bytea NOT NULL,
    "formatVersion" bigint NOT NULL DEFAULT 1,
    "label" text
);

-- Indexes
CREATE UNIQUE INDEX "cloud_backup_vault_backup_unique_idx" ON "cloud_backup" USING btree ("vaultId", "backupId");
CREATE INDEX "cloud_backup_vault_created_idx" ON "cloud_backup" USING btree ("vaultId", "createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "device" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "deviceId" text NOT NULL,
    "deviceName" text NOT NULL,
    "platform" text NOT NULL,
    "registeredAt" timestamp without time zone NOT NULL,
    "lastSyncAt" timestamp without time zone,
    "pushToken" text,
    "isAuthorized" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "device_vault_device_unique_idx" ON "device" USING btree ("vaultId", "deviceId");
CREATE INDEX "device_vault_idx" ON "device" USING btree ("vaultId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "sync_checkpoint" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "deviceId" text NOT NULL,
    "lastSyncAt" timestamp without time zone NOT NULL,
    "vectorClock" text,
    "lastSyncCount" bigint NOT NULL DEFAULT 0
);

-- Indexes
CREATE UNIQUE INDEX "sync_checkpoint_vault_device_unique_idx" ON "sync_checkpoint" USING btree ("vaultId", "deviceId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "vault" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "email" text NOT NULL,
    "keySalt" bytea NOT NULL,
    "keyVerification" bytea NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "lastAccessedAt" timestamp without time zone NOT NULL,
    "isActive" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "vault_id_unique_idx" ON "vault" USING btree ("vaultId");
CREATE INDEX "vault_email_idx" ON "vault" USING btree ("email");


--
-- MIGRATION VERSION FOR vaultnbinder_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('vaultnbinder_server', '20251228153137109', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251228153137109', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20251208110333922-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110333922-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20251208110420531-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110420531-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20251208110412389-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110412389-v3-0-0', "timestamp" = now();


COMMIT;
