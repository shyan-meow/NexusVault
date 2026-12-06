# Security and first-time setup

## Data protection model

- Supabase Auth handles the account sign-in identity.
- The separate vault master password derives an AES-256-GCM key in the browser using PBKDF2-SHA-256 (600,000 iterations). The derived key is held in memory only while the vault is unlocked.
- Vault entry payloads are encrypted in the browser before local persistence or cloud synchronization.
- Supabase stores encrypted entry payloads, initialization vectors, KDF salt and an encrypted key-verification value.
- The master password and derived encryption key are not intentionally uploaded.
- The vault auto-locks after 5 minutes of inactivity by default (configurable to 1, 5, 10, or 15 minutes) and after the app has remained in the background for 30 seconds. Navigating away locks the vault and clears visible form fields.
- The browser applies a Content Security Policy that limits script sources and network connections to the app's dependencies and Supabase.
- Failed master-password attempts receive progressive client-side delays after repeated failures. This is a usability safeguard, not a server-enforced defense; an attacker with local access can bypass browser-side throttling and attack a copied encrypted backup offline.

## Step-up verification for sensitive actions

- Editing an existing vault entry requires re-entering the vault master password. The app checks the password locally by deriving the existing PBKDF2 key and decrypting the existing verifier; the password is not sent to Supabase.
- Copying bank-account details from the bank-entry quick-copy or detail-copy actions also requires master-password verification.
- Verification is required for each protected action; it is not cached as a long-lived approval.
- Failed verification uses the existing client-side progressive-delay guard. This is a UI safeguard, not a defense against someone who can run code in the browser, modify local storage, or inspect a compromised device.
- This step-up prompt does not re-encrypt data or replace the vault's encryption. The decrypted vault remains in browser memory while unlocked, so continue to use automatic locking and protect the device/browser session.

## Critical recovery limitation

Supabase account-password recovery does not recover or reset the vault master password. If the master password is lost, existing encrypted vault contents cannot be decrypted. Keep an encrypted JSON backup and keep the master password safe.

## Supabase configuration

Run supabase-setup.sql in the Supabase SQL Editor. The script enables Row Level Security and limits each authenticated user to rows whose user_id matches auth.uid().

The frontend may contain only the Supabase project URL and publishable/anon key. Never expose a Supabase service_role or secret key, Google OAuth Client Secret, database password, or personal access token in this repository.

## Before using real credentials

This is an initial implementation, not audited security software. Before relying on it for high-value credentials:

1. Review the complete encryption, import/export and synchronization flows.
2. Test isolation with two separate Supabase accounts.
3. Test backup restoration on a second device.
4. Test account recovery separately from master-password handling.
5. Consider an independent security audit and threat model.
6. Test automatic lock, tab-background lock, and restoration after lock on every supported browser.
7. Verify the deployed Content Security Policy against the OAuth, Supabase, font, and service-worker flows.

Do not assume that a public repository or HTTPS hosting alone makes a password manager secure.


## Legacy plaintext table

The older `public.vault_items` table uses ordinary text columns for credential fields. Do not rename it to `nexus_vault_items`, do not delete it until any needed records have been safely exported and verified, and do not assume it is encrypted. The current application uses `public.nexus_vault_items` for browser-encrypted ciphertext. The setup SQL revokes browser-role access to the legacy table and removes `anon` access to the encrypted vault tables.
