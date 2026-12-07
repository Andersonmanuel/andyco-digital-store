-- ANDYCO DIGITAL STORE v0.3.2
-- Tables for secure platform-level integrations and tenant-readable WhatsApp event history.

create table if not exists public.and_platform_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.and_platform_admins enable row level security;
revoke all on public.and_platform_admins from public, anon, authenticated;
grant all on public.and_platform_admins to service_role;

-- Bootstrap the first confirmed workspace owner as the platform administrator.
insert into public.and_platform_admins(user_id, enabled)
select u.id, true
from auth.users u
join public.and_workspace_members m on m.user_id = u.id
where u.email_confirmed_at is not null
  and m.role = 'owner'
order by u.created_at asc
limit 1
on conflict (user_id) do update set enabled = true;

create table if not exists public.and_integration_events (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.and_workspace_organizations(id) on delete cascade,
  provider text not null check (provider in ('whatsapp', 'meta')),
  event_type text not null check (length(event_type) between 2 and 80),
  external_event_id text,
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  received_at timestamptz not null default now(),
  constraint and_integration_events_provider_external_unique unique (provider, external_event_id)
);

create index if not exists and_integration_events_workspace_received_idx
  on public.and_integration_events(workspace_id, received_at desc);

alter table public.and_integration_events enable row level security;
drop policy if exists and_integration_events_member_read on public.and_integration_events;
create policy and_integration_events_member_read
  on public.and_integration_events
  for select to authenticated
  using ((select private.and_is_workspace_member(workspace_id)));

revoke all on public.and_integration_events from public, anon;
revoke insert, update, delete on public.and_integration_events from authenticated;
grant select on public.and_integration_events to authenticated;
grant all on public.and_integration_events to service_role;
