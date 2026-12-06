# Security and first-time setup

## Data protection model

- Supabase Auth handles the account sign-in identity.
- The separate vault master password derives an AES-256-GCM key in the browser using PBKDF2-SHA-256 (600,000 iterations).
- Vault entry payloads are encrypted in the browser before local persistence or cloud synchronization.
- Supabase stores encrypted entry payloads, initialization vectors, KDF salt and an encrypted key-verification value.
- The master password and derived encryption key are not intentionally uploaded.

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

Do not assume that a public repository or HTTPS hosting alone makes a password manager secure.


## Legacy plaintext table

The older `public.vault_items` table uses ordinary text columns for credential fields. Do not rename it to `nexus_vault_items`, do not delete it until any needed records have been safely exported and verified, and do not assume it is encrypted. The current application uses `public.nexus_vault_items` for browser-encrypted ciphertext. The setup SQL revokes browser-role access to the legacy table and removes `anon` access to the encrypted vault tables.
