NEXUSVAULT SECURITY & FIRST-TIME SETUP

1. In Supabase Dashboard > SQL Editor, run supabase-setup.sql.
2. In Supabase Authentication > URL Configuration, add https://nexusvault.hatchable.site as a Site URL / allowed redirect URL after the app is public. For Google OAuth, configure Google in Supabase Auth providers and add the Supabase callback URL in Google Cloud.
3. The browser uses the Supabase publishable key only. Never place a Supabase service_role/secret key in public files.
4. Vault data is encrypted in the browser with AES-256-GCM. A key is derived from the master password using PBKDF2-SHA-256 (600,000 iterations). The master password and derived key are never uploaded. Supabase stores ciphertext, IVs and a random salt only.
5. If the master password is lost, the encrypted vault cannot be recovered. Keep encrypted JSON backups.
6. This is an initial implementation. Before storing high-value credentials, review the code, test account isolation with two accounts, test restore on a second device, and consider an independent security audit. A browser password manager should not be treated as audited security software.
7. App login and vault master password are separate: Supabase authenticates your account; the master password decrypts your vault.