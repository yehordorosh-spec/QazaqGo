create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create or replace function private.qg_is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.qg_profiles p where p.id=auth.uid() and p.role='admin');
$$;
revoke all on function private.qg_is_admin() from public, anon;
grant execute on function private.qg_is_admin() to authenticated;

create or replace function private.qg_handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
 insert into public.qg_profiles(id,email,display_name,role)
 values(
   new.id,
   new.email,
   coalesce(new.raw_user_meta_data->>'full_name',''),
   case when lower(coalesce(new.email,'')) = lower('Yehor.dorosh@gmail.com') then 'admin' else 'user' end
 )
 on conflict(id) do update set email=excluded.email;
 insert into public.qg_progress(user_id) values(new.id) on conflict(user_id) do nothing;
 return new;
end;
$$;
revoke all on function private.qg_handle_new_user() from public, anon, authenticated;

drop policy if exists qg_profiles_read on public.qg_profiles;
drop policy if exists qg_profiles_update on public.qg_profiles;
drop policy if exists qg_progress_owner on public.qg_progress;
drop policy if exists qg_subscriptions_read on public.qg_subscriptions;
drop policy if exists qg_subscriptions_admin on public.qg_subscriptions;
drop policy if exists qg_orders_read on public.qg_orders;
drop policy if exists qg_orders_admin_update on public.qg_orders;
drop policy if exists qg_settings_admin on public.qg_settings;

drop trigger if exists qg_on_auth_user_created on auth.users;
create trigger qg_on_auth_user_created after insert on auth.users
for each row execute procedure private.qg_handle_new_user();

drop function if exists public.qg_is_admin();
drop function if exists public.qg_handle_new_user();

create policy qg_profiles_read on public.qg_profiles for select to authenticated using(id=auth.uid() or private.qg_is_admin());
create policy qg_profiles_update on public.qg_profiles for update to authenticated using(id=auth.uid() or private.qg_is_admin()) with check(id=auth.uid() or private.qg_is_admin());
create policy qg_progress_owner on public.qg_progress for all to authenticated using(user_id=auth.uid() or private.qg_is_admin()) with check(user_id=auth.uid() or private.qg_is_admin());
create policy qg_subscriptions_read on public.qg_subscriptions for select to authenticated using(user_id=auth.uid() or private.qg_is_admin());
create policy qg_subscriptions_admin on public.qg_subscriptions for all to authenticated using(private.qg_is_admin()) with check(private.qg_is_admin());
create policy qg_orders_read on public.qg_orders for select to authenticated using(user_id=auth.uid() or private.qg_is_admin());
create policy qg_orders_admin_update on public.qg_orders for update to authenticated using(private.qg_is_admin()) with check(private.qg_is_admin());
create policy qg_settings_admin on public.qg_settings for all to authenticated using(private.qg_is_admin()) with check(private.qg_is_admin());
