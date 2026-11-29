-- AFGHAN MALL: initial database schema
-- Apply only after creating a Supabase project and reviewing this file.
-- No document uploads or sensitive identity fields are stored in V1.

create extension if not exists pgcrypto;

create table if not exists public.service_requests (
  id uuid primary key default gen_random_uuid(),
  request_code text not null unique,
  customer_id uuid not null references auth.users(id) on delete restrict,
  service_key text not null check (service_key in ('document_preparation', 'fida_guidance')),
  customer_note text check (char_length(customer_note) <= 1500),
  status text not null default 'received'
    check (status in ('received', 'reviewing', 'waiting_for_customer', 'in_progress', 'completed', 'rejected')),
  admin_note text check (char_length(admin_note) <= 1500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists service_requests_customer_created_idx
  on public.service_requests (customer_id, created_at desc);
create index if not exists service_requests_code_idx
  on public.service_requests (request_code);

create table if not exists public.request_events (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.service_requests(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  status text not null,
  public_message text not null check (char_length(public_message) <= 1000),
  created_at timestamptz not null default now()
);

create index if not exists request_events_request_created_idx
  on public.request_events (request_id, created_at asc);

create or replace function public.set_request_metadata()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if tg_op = 'INSERT' then
    new.request_code := 'AFM-' || to_char(now(), 'YYMM') || '-' ||
      upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
    new.status := 'received';
    new.admin_note := null;
    new.updated_at := now();
  else
    new.updated_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists service_requests_metadata on public.service_requests;
create trigger service_requests_metadata
before insert or update on public.service_requests
for each row execute function public.set_request_metadata();

alter table public.service_requests enable row level security;
alter table public.request_events enable row level security;

-- A signed-in customer can create a request only for their own account.
drop policy if exists "customers create own requests" on public.service_requests;
create policy "customers create own requests"
on public.service_requests for insert to authenticated
with check (customer_id = (select auth.uid()));

-- Customers can see only their own requests; admins can see all.
drop policy if exists "customers and admins read requests" on public.service_requests;
create policy "customers and admins read requests"
on public.service_requests for select to authenticated
using (
  customer_id = (select auth.uid())
  or (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
);

-- Only an admin may update a request. Never expose the service-role key in a browser.
drop policy if exists "admins update requests" on public.service_requests;
create policy "admins update requests"
on public.service_requests for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- Customers can read public progress events belonging to their own requests.
drop policy if exists "customers and admins read request events" on public.request_events;
create policy "customers and admins read request events"
on public.request_events for select to authenticated
using (
  exists (
    select 1 from public.service_requests r
    where r.id = request_events.request_id
      and (
        r.customer_id = (select auth.uid())
        or (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
      )
  )
);

-- Event creation is reserved for trusted server-side/admin workflows.
drop policy if exists "admins create request events" on public.request_events;
create policy "admins create request events"
on public.request_events for insert to authenticated
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- No anonymous access policies are created. Do not store uploaded documents here.
