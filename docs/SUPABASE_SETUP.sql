-- ANDYCO DIGITAL STORE v0.3.1
-- Ejecutar completo en Supabase > SQL Editor con el proyecto correcto seleccionado.
-- Este esquema usa un espacio de trabajo por cuenta en la primera versión.
-- No expone service_role y aplica RLS a los datos de clientes.

create extension if not exists pgcrypto;

-- Las funciones con privilegios elevados viven en un esquema no expuesto por la Data API.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated;
grant usage on schema public to authenticated;

create table if not exists public.and_workspace_organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.and_workspace_members (
  workspace_id uuid not null references public.and_workspace_organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner','admin','member')),
  created_at timestamptz not null default now(),
  primary key (workspace_id,user_id),
  unique (user_id)
);

create table if not exists public.and_workspace_state (
  workspace_id uuid primary key references public.and_workspace_organizations(id) on delete cascade,
  payload jsonb not null default '{"products":[],"metrics":[],"creatives":[],"funnels":[],"leads":[],"automationRuns":[],"upgradeRequests":[],"integrations":{},"rules":{"lead":true,"follow":true,"order":true,"ads":true,"budget":false}}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint and_workspace_state_payload_object check (jsonb_typeof(payload) = 'object')
);

create table if not exists public.and_subscription_plans (
  code text primary key,
  name text not null,
  monthly_price numeric(10,2) not null check (monthly_price >= 0),
  included_credits integer not null check (included_credits >= 0),
  product_limit integer,
  active boolean not null default true
);

insert into public.and_subscription_plans(code,name,monthly_price,included_credits,product_limit,active) values
  ('free','Gratis',0,10,3,true),
  ('starter','Emprende',29,100,20,true),
  ('growth','Crecimiento',79,500,100,true),
  ('business','Business',149,1500,null,true)
on conflict (code) do update set name=excluded.name,monthly_price=excluded.monthly_price,included_credits=excluded.included_credits,product_limit=excluded.product_limit,active=excluded.active;

create table if not exists public.and_workspace_subscriptions (
  workspace_id uuid primary key references public.and_workspace_organizations(id) on delete cascade,
  plan_code text not null references public.and_subscription_plans(code),
  status text not null default 'active' check (status in ('active','pending','past_due','canceled','expired')),
  current_period_start timestamptz not null default now(),
  current_period_end timestamptz,
  updated_at timestamptz not null default now()
);

create table if not exists public.and_workspace_credit_usage (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.and_workspace_organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  action_code text not null check (action_code ~ '^[a-z0-9_:-]{2,64}$'),
  credits integer not null check (credits > 0 and credits <= 500),
  created_at timestamptz not null default now()
);

create index if not exists and_credit_usage_workspace_created_idx
  on public.and_workspace_credit_usage(workspace_id,created_at desc);

create table if not exists public.and_plan_upgrade_requests (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.and_workspace_organizations(id) on delete cascade,
  requested_by uuid not null references auth.users(id) on delete cascade,
  plan_code text not null references public.and_subscription_plans(code),
  monthly_price_snapshot numeric(10,2) not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected','cancelled')),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

create index if not exists and_plan_requests_workspace_created_idx
  on public.and_plan_upgrade_requests(workspace_id,created_at desc);

create or replace function private.and_is_workspace_member(target_workspace uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.and_workspace_members m
    where m.workspace_id = target_workspace and m.user_id = auth.uid()
  );
$$;

create or replace function private.ensure_my_workspace()
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_workspace uuid;
  v_email text;
  v_name text;
  v_slug text;
begin
  if v_user is null then
    raise exception 'AUTH_REQUIRED';
  end if;

  select workspace_id into v_workspace
  from public.and_workspace_members
  where user_id = v_user
  limit 1;

  if v_workspace is not null then
    return v_workspace;
  end if;

  select email, coalesce(nullif(raw_user_meta_data->>'workspace_name',''), nullif(raw_user_meta_data->>'full_name',''))
    into v_email, v_name
  from auth.users where id = v_user;

  v_name := coalesce(v_name, split_part(coalesce(v_email,'mi-tienda@local'),'@',1), 'Mi tienda');
  v_slug := trim(both '-' from regexp_replace(lower(v_name), '[^a-z0-9]+', '-', 'g')) || '-' || substr(replace(gen_random_uuid()::text,'-',''),1,8);

  insert into public.and_workspace_organizations(name,slug)
  values (v_name,v_slug)
  returning id into v_workspace;

  insert into public.and_workspace_members(workspace_id,user_id,role)
  values (v_workspace,v_user,'owner');

  insert into public.and_workspace_state(workspace_id)
  values (v_workspace)
  on conflict (workspace_id) do nothing;

  insert into public.and_workspace_subscriptions(workspace_id,plan_code,status,current_period_start,current_period_end)
  values (v_workspace,'free','active',now(),null)
  on conflict (workspace_id) do nothing;

  return v_workspace;
end;
$$;

create or replace function private.get_my_workspace_snapshot()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_workspace uuid;
  v_result jsonb;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if;
  select workspace_id into v_workspace from public.and_workspace_members where user_id=auth.uid() limit 1;
  if v_workspace is null then raise exception 'WORKSPACE_NOT_FOUND'; end if;

  select jsonb_build_object(
    'payload', coalesce(s.payload,'{}'::jsonb),
    'subscription', jsonb_build_object(
      'plan', coalesce(sub.plan_code,'free'),
      'status', coalesce(sub.status,'active'),
      'creditsUsed', coalesce((select sum(u.credits) from public.and_workspace_credit_usage u where u.workspace_id=o.id and u.created_at >= date_trunc('month',now())),0),
      'periodStart', sub.current_period_start,
      'periodEnd', sub.current_period_end
    ),
    'upgradeRequests', coalesce((
      select jsonb_agg(jsonb_build_object('id',r.id,'planCode',r.plan_code,'price',r.monthly_price_snapshot,'status',r.status,'createdAt',r.created_at) order by r.created_at desc)
      from public.and_plan_upgrade_requests r where r.workspace_id=o.id
    ), '[]'::jsonb),
    'creditUsage', coalesce((
      select jsonb_agg(jsonb_build_object('action',u.action_code,'credits',u.credits,'createdAt',u.created_at) order by u.created_at desc)
      from (select action_code,credits,created_at from public.and_workspace_credit_usage where workspace_id=o.id order by created_at desc limit 20) u
    ), '[]'::jsonb)
  ) into v_result
  from public.and_workspace_organizations o
  left join public.and_workspace_state s on s.workspace_id=o.id
  left join public.and_workspace_subscriptions sub on sub.workspace_id=o.id
  where o.id=v_workspace;

  return coalesce(v_result,jsonb_build_object('payload','{}'::jsonb,'subscription',jsonb_build_object('plan','free','status','active','creditsUsed',0)));
end;
$$;

create or replace function private.save_my_workspace_state(p_payload jsonb)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_workspace uuid;
  v_limit integer;
  v_plan_code text;
  v_count integer;
  v_existing_count integer;
  v_size integer;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if;
  if p_payload is null or jsonb_typeof(p_payload) <> 'object' then raise exception 'INVALID_PAYLOAD'; end if;
  v_size := octet_length(p_payload::text);
  if v_size > 6000000 then raise exception 'PAYLOAD_TOO_LARGE'; end if;

  select workspace_id into v_workspace from public.and_workspace_members where user_id=auth.uid() limit 1;
  if v_workspace is null then raise exception 'WORKSPACE_NOT_FOUND'; end if;

  select s.plan_code into v_plan_code
  from public.and_workspace_subscriptions s
  where s.workspace_id=v_workspace and s.status='active';
  v_plan_code := coalesce(v_plan_code,'free');
  select product_limit into v_limit from public.and_subscription_plans where code=v_plan_code;

  if jsonb_typeof(coalesce(p_payload->'products','[]'::jsonb)) <> 'array' then raise exception 'INVALID_PRODUCTS'; end if;
  v_count := jsonb_array_length(coalesce(p_payload->'products','[]'::jsonb));
  select jsonb_array_length(coalesce(payload->'products','[]'::jsonb)) into v_existing_count
  from public.and_workspace_state where workspace_id=v_workspace;
  v_existing_count := coalesce(v_existing_count,0);
  -- Tras un downgrade se permite editar/eliminar productos existentes, pero no añadir más.
  if v_limit is not null and v_count > v_limit and v_count > v_existing_count then
    raise exception 'PRODUCT_LIMIT_REACHED: %',v_limit;
  end if;

  insert into public.and_workspace_state(workspace_id,payload,updated_at)
  values (v_workspace,p_payload - 'subscription',now())
  on conflict (workspace_id) do update set payload=excluded.payload,updated_at=now();

  return true;
end;
$$;



create or replace function private.consume_my_credits(p_action_code text, p_credits integer default 1)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_workspace uuid;
  v_plan_code text;
  v_included integer;
  v_used integer;
  v_remaining integer;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if;
  if p_action_code is null or p_action_code !~ '^[a-z0-9_:-]{2,64}$' then raise exception 'INVALID_ACTION'; end if;
  if p_credits is null or p_credits < 1 or p_credits > 500 then raise exception 'INVALID_CREDIT_AMOUNT'; end if;

  select workspace_id into v_workspace
  from public.and_workspace_members where user_id=auth.uid() limit 1;
  if v_workspace is null then raise exception 'WORKSPACE_NOT_FOUND'; end if;

  -- Serialize debits for this workspace to prevent concurrent requests overspending the balance.
  select plan_code into v_plan_code
  from public.and_workspace_subscriptions
  where workspace_id=v_workspace and status='active'
  for update;
  v_plan_code := coalesce(v_plan_code,'free');

  select included_credits into v_included
  from public.and_subscription_plans where code=v_plan_code and active=true;
  if v_included is null then raise exception 'PLAN_NOT_AVAILABLE'; end if;

  -- Until recurring billing is connected, credits reset on the first day of each calendar month.
  select coalesce(sum(credits),0)::integer into v_used
  from public.and_workspace_credit_usage
  where workspace_id=v_workspace and created_at >= date_trunc('month',now());

  if v_used + p_credits > v_included then
    raise exception 'INSUFFICIENT_CREDITS: available %, requested %', greatest(0,v_included-v_used), p_credits;
  end if;

  insert into public.and_workspace_credit_usage(workspace_id,user_id,action_code,credits)
  values (v_workspace,auth.uid(),p_action_code,p_credits);

  v_used := v_used + p_credits;
  v_remaining := greatest(0,v_included-v_used);
  return jsonb_build_object('success',true,'plan',v_plan_code,'creditsUsed',v_used,'creditsRemaining',v_remaining,'creditsIncluded',v_included,'action',p_action_code,'createdAt',now());
end;
$$;

create or replace function private.request_plan_upgrade(p_plan_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_workspace uuid;
  v_price numeric(10,2);
  v_request uuid;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if;
  select workspace_id into v_workspace from public.and_workspace_members where user_id=auth.uid() limit 1;
  if v_workspace is null then raise exception 'WORKSPACE_NOT_FOUND'; end if;
  select monthly_price into v_price from public.and_subscription_plans where code=p_plan_code and active=true;
  if v_price is null or p_plan_code='free' then raise exception 'INVALID_PLAN'; end if;

  select id into v_request from public.and_plan_upgrade_requests
  where workspace_id=v_workspace and status='pending'
  order by created_at desc limit 1;

  if v_request is not null then
    update public.and_plan_upgrade_requests
      set plan_code=p_plan_code,monthly_price_snapshot=v_price,requested_by=auth.uid(),created_at=now()
      where id=v_request;
    return v_request;
  end if;

  insert into public.and_plan_upgrade_requests(workspace_id,requested_by,plan_code,monthly_price_snapshot)
  values (v_workspace,auth.uid(),p_plan_code,v_price)
  returning id into v_request;
  return v_request;
end;
$$;

-- La Data API solo expone estos wrappers SECURITY INVOKER en public.
-- La lógica SECURITY DEFINER real vive en private, que no debe exponerse en Data API.
-- Las funciones privilegiadas fijan search_path vacío y usan nombres de objetos cualificados.
create or replace function public.ensure_my_workspace()
returns uuid language sql security invoker set search_path = ''
as $$ select private.ensure_my_workspace(); $$;

create or replace function public.get_my_workspace_snapshot()
returns jsonb language sql security invoker set search_path = ''
as $$ select private.get_my_workspace_snapshot(); $$;

create or replace function public.save_my_workspace_state(p_payload jsonb)
returns boolean language sql security invoker set search_path = ''
as $$ select private.save_my_workspace_state(p_payload); $$;

create or replace function public.consume_my_credits(p_action_code text, p_credits integer default 1)
returns jsonb language sql security invoker set search_path = ''
as $$ select private.consume_my_credits(p_action_code,p_credits); $$;

create or replace function public.request_plan_upgrade(p_plan_code text)
returns uuid language sql security invoker set search_path = ''
as $$ select private.request_plan_upgrade(p_plan_code); $$;

-- RLS: los clientes solo pueden consultar filas de su propio espacio de trabajo.
alter table public.and_workspace_organizations enable row level security;
alter table public.and_workspace_members enable row level security;
alter table public.and_workspace_state enable row level security;
alter table public.and_subscription_plans enable row level security;
alter table public.and_workspace_subscriptions enable row level security;
alter table public.and_plan_upgrade_requests enable row level security;
alter table public.and_workspace_credit_usage enable row level security;

drop policy if exists and_workspace_org_select on public.and_workspace_organizations;
create policy and_workspace_org_select on public.and_workspace_organizations
for select to authenticated using (private.and_is_workspace_member(id));

drop policy if exists and_workspace_members_select on public.and_workspace_members;
create policy and_workspace_members_select on public.and_workspace_members
for select to authenticated using (private.and_is_workspace_member(workspace_id));

drop policy if exists and_workspace_state_select on public.and_workspace_state;
create policy and_workspace_state_select on public.and_workspace_state
for select to authenticated using (private.and_is_workspace_member(workspace_id));

-- La escritura del estado y los cambios de suscripción se ejecutan en funciones privadas SECURITY DEFINER llamadas por wrappers RPC SECURITY INVOKER.
drop policy if exists and_subscription_plans_select on public.and_subscription_plans;
create policy and_subscription_plans_select on public.and_subscription_plans
for select to authenticated using (active=true);

drop policy if exists and_workspace_subscriptions_select on public.and_workspace_subscriptions;
create policy and_workspace_subscriptions_select on public.and_workspace_subscriptions
for select to authenticated using (private.and_is_workspace_member(workspace_id));

drop policy if exists and_workspace_credit_usage_select on public.and_workspace_credit_usage;
create policy and_workspace_credit_usage_select on public.and_workspace_credit_usage
for select to authenticated using (private.and_is_workspace_member(workspace_id));

drop policy if exists and_plan_upgrade_requests_select on public.and_plan_upgrade_requests;
create policy and_plan_upgrade_requests_select on public.and_plan_upgrade_requests
for select to authenticated using (private.and_is_workspace_member(workspace_id));

-- Funciones privadas elevadas: solo authenticated puede ejecutarlas indirectamente
-- mediante los wrappers públicos; private no debe aparecer en Exposed schemas.
revoke all on function private.and_is_workspace_member(uuid) from public, anon, authenticated;
revoke all on function private.ensure_my_workspace() from public, anon, authenticated;
revoke all on function private.get_my_workspace_snapshot() from public, anon, authenticated;
revoke all on function private.save_my_workspace_state(jsonb) from public, anon, authenticated;
revoke all on function private.request_plan_upgrade(text) from public, anon, authenticated;
revoke all on function private.consume_my_credits(text,integer) from public, anon, authenticated;
grant execute on function private.and_is_workspace_member(uuid) to authenticated;
grant execute on function private.ensure_my_workspace() to authenticated;
grant execute on function private.get_my_workspace_snapshot() to authenticated;
grant execute on function private.save_my_workspace_state(jsonb) to authenticated;
grant execute on function private.request_plan_upgrade(text) to authenticated;
grant execute on function private.consume_my_credits(text,integer) to authenticated;

-- Wrappers RPC expuestos: SECURITY INVOKER y solo para usuarios autenticados.
revoke all on function public.ensure_my_workspace() from public, anon, authenticated;
revoke all on function public.get_my_workspace_snapshot() from public, anon, authenticated;
revoke all on function public.save_my_workspace_state(jsonb) from public, anon, authenticated;
revoke all on function public.request_plan_upgrade(text) from public, anon, authenticated;
revoke all on function public.consume_my_credits(text,integer) from public, anon, authenticated;
grant execute on function public.ensure_my_workspace() to authenticated;
grant execute on function public.get_my_workspace_snapshot() to authenticated;
grant execute on function public.save_my_workspace_state(jsonb) to authenticated;
grant execute on function public.request_plan_upgrade(text) to authenticated;
grant execute on function public.consume_my_credits(text,integer) to authenticated;

-- Revoke any inherited/default Data API grants first; grant only what is needed.
revoke all on table public.and_workspace_organizations from public, anon, authenticated;
revoke all on table public.and_workspace_members from public, anon, authenticated;
revoke all on table public.and_workspace_state from public, anon, authenticated;
revoke all on table public.and_subscription_plans from public, anon, authenticated;
revoke all on table public.and_workspace_subscriptions from public, anon, authenticated;
revoke all on table public.and_plan_upgrade_requests from public, anon, authenticated;
revoke all on table public.and_workspace_credit_usage from public, anon, authenticated;
grant select on public.and_workspace_organizations to authenticated;
grant select on public.and_workspace_members to authenticated;
grant select on public.and_workspace_state to authenticated;
grant select on public.and_subscription_plans to authenticated;
grant select on public.and_workspace_subscriptions to authenticated;
grant select on public.and_plan_upgrade_requests to authenticated;
grant select on public.and_workspace_credit_usage to authenticated;

-- Créditos: se descuentan en el servidor por RPC y se reinician por mes calendario hasta enlazar la facturación recurrente.
-- Nota de alcance: esta primera base persiste el estado del workspace como JSONB.
-- En la siguiente etapa se normalizarán leads, creatividades, embudos y métricas en tablas independientes.
-- Las solicitudes de mejora NO cobran ni activan planes pagados: requieren pasarela y webhook verificado.
