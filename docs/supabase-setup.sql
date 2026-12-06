-- NexusVault Supabase schema and safe migration.
-- Run in Supabase Dashboard > SQL Editor as project owner.
-- Vault payloads are encrypted in the browser; Postgres stores ciphertext only.
-- Never put a service_role key in this repository or browser code.

-- The legacy public.vault_items table has a different, plaintext schema.
-- Do NOT rename it: that would make the encrypted app incompatible with its columns.
-- Keep it intact until you have safely exported/verified any legacy data.

create table if not exists public.vault_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  kdf_salt text not null,
  verifier_ciphertext text not null,
  verifier_iv text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.nexus_vault_items (
  user_id uuid not null references auth.users(id) on delete cascade,
  item_id uuid not null,
  ciphertext text not null,
  iv text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, item_id)
);

alter table public.vault_profiles enable row level security;
alter table public.nexus_vault_items enable row level security;

drop policy if exists "Users manage own vault profile" on public.vault_profiles;
create policy "Users manage own vault profile" on public.vault_profiles
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users manage own vault items" on public.nexus_vault_items;
create policy "Users manage own vault items" on public.nexus_vault_items
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Restrict browser API access to signed-in users. RLS remains the row-level boundary.
-- The legacy table is included because it contains old plaintext credential columns.
revoke all privileges on table public.vault_profiles, public.nexus_vault_items, public.vault_items from public, anon;
revoke all privileges on table public.vault_items from authenticated;
grant select, insert, update, delete on table public.vault_profiles, public.nexus_vault_items to authenticated;

create index if not exists nexus_vault_items_updated_at_idx
  on public.nexus_vault_items (user_id, updated_at desc);
