create extension if not exists pgcrypto;

-- Separate QazaqGo tables. Existing legacy public.users/orders/settings are left untouched.
create table if not exists public.qg_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text not null default '',
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.qg_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  progress jsonb not null default '{"completed":[],"xp":0,"streak":0}'::jsonb,
  updated_at timestamptz not null default now()
);
create table if not exists public.qg_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan text not null check (plan in ('plus','pro')),
  status text not null default 'pending' check (status in ('pending','active','expired','cancelled')),
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.qg_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan text not null check (plan in ('plus','pro')),
  amount integer not null check (amount > 0),
  bank text not null check (bank in ('kaspi','halyk')),
  receipt_number text,
  status text not null default 'new' check (status in ('new','review','approved','declined')),
  admin_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.qg_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create or replace function public.qg_handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.qg_profiles (id,email,display_name)
  values (new.id,new.email,coalesce(new.raw_user_meta_data->>'full_name',''))
  on conflict (id) do update set email=excluded.email;
  insert into public.qg_progress (user_id) values (new.id) on conflict (user_id) do nothing;
  return new;
end;
$$;
drop trigger if exists qg_on_auth_user_created on auth.users;
create trigger qg_on_auth_user_created after insert on auth.users
for each row execute procedure public.qg_handle_new_user();

create or replace function public.qg_is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.qg_profiles p where p.id = auth.uid() and p.role = 'admin');
$$;

alter table public.qg_profiles enable row level security;
alter table public.qg_progress enable row level security;
alter table public.qg_subscriptions enable row level security;
alter table public.qg_orders enable row level security;
alter table public.qg_settings enable row level security;

create policy qg_profiles_read on public.qg_profiles for select to authenticated using (id=auth.uid() or public.qg_is_admin());
create policy qg_profiles_update on public.qg_profiles for update to authenticated using (id=auth.uid() or public.qg_is_admin()) with check (id=auth.uid() or public.qg_is_admin());
create policy qg_progress_owner on public.qg_progress for all to authenticated using (user_id=auth.uid() or public.qg_is_admin()) with check (user_id=auth.uid() or public.qg_is_admin());
create policy qg_subscriptions_read on public.qg_subscriptions for select to authenticated using (user_id=auth.uid() or public.qg_is_admin());
create policy qg_subscriptions_admin on public.qg_subscriptions for all to authenticated using (public.qg_is_admin()) with check (public.qg_is_admin());
create policy qg_orders_read on public.qg_orders for select to authenticated using (user_id=auth.uid() or public.qg_is_admin());
create policy qg_orders_insert on public.qg_orders for insert to authenticated with check (user_id=auth.uid());
create policy qg_orders_admin_update on public.qg_orders for update to authenticated using (public.qg_is_admin()) with check (public.qg_is_admin());
create policy qg_settings_read on public.qg_settings for select to authenticated using (true);
create policy qg_settings_admin on public.qg_settings for all to authenticated using (public.qg_is_admin()) with check (public.qg_is_admin());

grant usage on schema public to authenticated;
grant select on public.qg_profiles to authenticated;
grant update (display_name) on public.qg_profiles to authenticated;
grant select,insert,update,delete on public.qg_progress to authenticated;
grant select on public.qg_orders to authenticated;
grant insert (user_id,plan,amount,bank,receipt_number) on public.qg_orders to authenticated;
grant update (status,admin_note) on public.qg_orders to authenticated;
grant select,insert,update,delete on public.qg_subscriptions to authenticated;
grant select,insert,update,delete on public.qg_settings to authenticated;
