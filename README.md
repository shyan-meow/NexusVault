# NexusVault

NexusVault is a static Progressive Web App for managing credential and bank-account records. The browser encrypts vault records before local persistence or cloud synchronization.

## Project layout

```text
/
├── index.html
├── config.js                 # public Supabase URL + publishable key
├── manifest.json
├── sw.js
├── vercel.json
├── src/
│   └── app.js
├── styles/
│   ├── styles.css
│   └── theme-overrides.css
├── assets/
│   └── icon.svg
└── docs/
    ├── SECURITY.md
    └── supabase-setup.sql
```

## Deploy to Vercel

1. Import this GitHub repository into Vercel.
2. Select Other as the framework preset (or let Vercel detect the static site).
3. Leave Build Command and Install Command empty.
4. Set Output Directory to . (the repository root) if Vercel asks for one.
5. Deploy.

No build step or package installation is required. The app is served from the repository root.

## Supabase setup

1. Open the Supabase project SQL Editor and run docs/supabase-setup.sql.
2. In Authentication → URL Configuration, set the Site URL to the deployed app origin.
3. Add the deployed origin and its callback paths to Additional Redirect URLs. For example: https://YOUR-PROJECT.vercel.app/**
4. Enable Email/Password and Google providers under Authentication → Providers.
5. In Google Cloud, use the Supabase Auth callback URL shown in Supabase's Google provider settings as the authorized redirect URI. Do not use the app's Vercel URL as Google's Supabase callback URI.
6. In Supabase's Google provider settings, store the Google OAuth Client ID and Client Secret. Never put the Google Client Secret in config.js.

The Supabase URL and publishable/anon key in config.js are intended for browser use. Database access must remain protected by Row Level Security. Never add a Supabase service_role or secret key to frontend files.

## Local preview

Serve the repository root with any static HTTP server. Do not open index.html directly as a file:// URL: service workers, Web Crypto and OAuth require a secure context (localhost is treated as secure).

## Important security limitations

Read docs/SECURITY.md before storing real credentials. The app includes configurable inactivity locking and browser security headers, but it is still not audited password-manager software. This project has not been independently audited and should not yet be treated as an audited password manager.
