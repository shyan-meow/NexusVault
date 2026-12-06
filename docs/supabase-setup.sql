-- NexusVault Supabase schema and safe migration.
-- Run in Supabase Dashboard > SQL Editor as project owner.
-- Vault payloads are encrypted in the browser; Postgres stores ciphertext only.
-- Never put a service_role key in this repository or browser code.

-- Older setup scripts created public.vault_items, while the app uses
-- public.nexus_vault_items. Rename the old table when possible to preserve rows.
do $$
begin
  if to_regclass('public.vault_items') is not null
     and to_regclass('public.nexus_vault_items') is null then
    alter table public.vault_items rename to nexus_vault_items;
  end if;
end $$;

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

create index if not exists nexus_vault_items_updated_at_idx
  on public.nexus_vault_items (user_id, updated_at desc);
