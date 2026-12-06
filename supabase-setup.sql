-- NexusVault Supabase setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- The app stores only ciphertext, IVs and a random KDF salt. Vault fields never enter Postgres as plaintext.
create table if not exists public.vault_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  kdf_salt text not null,
  verifier_ciphertext text not null,
  verifier_iv text not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.vault_items (
  user_id uuid not null references auth.users(id) on delete cascade,
  item_id uuid not null,
  ciphertext text not null,
  iv text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, item_id)
);
alter table public.vault_profiles enable row level security;
alter table public.vault_items enable row level security;
drop policy if exists "Users manage own vault profile" on public.vault_profiles;
create policy "Users manage own vault profile" on public.vault_profiles
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users manage own vault items" on public.vault_items;
create policy "Users manage own vault items" on public.vault_items
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create index if not exists vault_items_updated_at_idx on public.vault_items(user_id, updated_at desc);