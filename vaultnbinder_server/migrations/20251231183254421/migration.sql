BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "auth_challenge" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "deviceId" text NOT NULL,
    "challenge" bytea NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "isUsed" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "auth_challenge_vault_device_idx" ON "auth_challenge" USING btree ("vaultId", "deviceId");
CREATE INDEX "auth_challenge_expires_idx" ON "auth_challenge" USING btree ("expiresAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "auth_token" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "deviceId" text NOT NULL,
    "tokenHash" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "isRevoked" boolean NOT NULL DEFAULT false,
    "issuedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "auth_token_vault_device_idx" ON "auth_token" USING btree ("vaultId", "deviceId");
CREATE UNIQUE INDEX "auth_token_hash_idx" ON "auth_token" USING btree ("tokenHash");
CREATE INDEX "auth_token_expires_idx" ON "auth_token" USING btree ("expiresAt");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "vault" ADD COLUMN "publicKey" bytea;
ALTER TABLE "vault" ALTER COLUMN "email" DROP NOT NULL;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "vault_account" (
    "id" bigserial PRIMARY KEY,
    "vaultId" text NOT NULL,
    "tier" text NOT NULL DEFAULT 'free'::text,
    "storageUsedBytes" bigint NOT NULL DEFAULT 0,
    "blobCount" bigint NOT NULL DEFAULT 0,
    "deviceCount" bigint NOT NULL DEFAULT 0,
    "maxStorageBytes" bigint NOT NULL DEFAULT 104857600,
    "maxDevices" bigint NOT NULL DEFAULT 2,
    "maxBlobsPerDay" bigint NOT NULL DEFAULT 100,
    "billingEmail" text,
    "stripeCustomerId" text,
    "stripeSubscriptionId" text,
    "subscriptionExpiresAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL,
    "lastActiveAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "vault_account_vault_id_unique_idx" ON "vault_account" USING btree ("vaultId");
CREATE INDEX "vault_account_tier_idx" ON "vault_account" USING btree ("tier");
CREATE INDEX "vault_account_stripe_customer_idx" ON "vault_account" USING btree ("stripeCustomerId");


--
-- MIGRATION VERSION FOR vaultnbinder_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('vaultnbinder_server', '20251231183254421', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251231183254421', "timestamp" = now();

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
