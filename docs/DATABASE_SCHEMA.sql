-- ANDYCO DIGITAL STORE — esquema inicial de referencia PostgreSQL / Supabase
-- No ejecutar directamente en producción sin revisar políticas, índices y migraciones.

create extension if not exists pgcrypto;

create table if not exists organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  currency char(3) not null default 'PEN',
  timezone text not null default 'America/Lima',
  created_at timestamptz not null default now()
);

create table if not exists organization_members (
  organization_id uuid not null references organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','marketer','operator','analyst')),
  created_at timestamptz not null default now(),
  primary key (organization_id, user_id)
);

create table if not exists stores (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  platform text not null default 'manual',
  external_store_id text,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  unique (organization_id, platform, external_store_id)
);

create table if not exists products (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  store_id uuid references stores(id) on delete set null,
  sku text,
  name text not null,
  category text,
  description text,
  audience text,
  differentiator text,
  product_url text,
  currency char(3) not null default 'PEN',
  sale_price numeric(14,2) not null check (sale_price >= 0),
  product_cost numeric(14,2) not null default 0 check (product_cost >= 0),
  variable_fulfillment_cost numeric(14,2) not null default 0 check (variable_fulfillment_cost >= 0),
  payment_fee_rate numeric(7,4) not null default 0 check (payment_fee_rate >= 0),
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  image_path text,
  status text not null default 'draft' check (status in ('draft','active','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists products_org_created_idx on products(organization_id, created_at desc);

create table if not exists product_assessments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  product_id uuid not null references products(id) on delete cascade,
  total_score numeric(5,2) not null check (total_score between 0 and 100),
  confidence numeric(5,2) not null default 0 check (confidence between 0 and 100),
  factors jsonb not null default '{}'::jsonb,
  evidence jsonb not null default '[]'::jsonb,
  methodology_version text not null,
  created_at timestamptz not null default now()
);

create table if not exists creatives (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  product_id uuid not null references products(id) on delete cascade,
  channel text not null default 'meta',
  format text not null,
  angle text,
  headline text,
  primary_text text,
  call_to_action text,
  asset_path text,
  status text not null default 'draft' check (status in ('draft','review','approved','published','rejected')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists funnels (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  product_id uuid not null references products(id) on delete cascade,
  name text not null,
  channel text not null default 'whatsapp',
  status text not null default 'draft',
  created_at timestamptz not null default now()
);

create table if not exists funnel_steps (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  funnel_id uuid not null references funnels(id) on delete cascade,
  step_order integer not null,
  stage_key text not null,
  title text not null,
  message_template text,
  trigger_config jsonb not null default '{}'::jsonb,
  unique (funnel_id, step_order)
);

create table if not exists leads (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  store_id uuid references stores(id) on delete set null,
  source text,
  external_contact_id text,
  name text,
  phone_e164 text,
  email text,
  consent_status text not null default 'unknown' check (consent_status in ('unknown','opted_in','opted_out')),
  stage text not null default 'new',
  last_contact_at timestamptz,
  created_at timestamptz not null default now(),
  unique (organization_id, source, external_contact_id)
);

create index if not exists leads_org_stage_idx on leads(organization_id, stage, created_at desc);

create table if not exists conversations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  lead_id uuid not null references leads(id) on delete cascade,
  channel text not null,
  external_conversation_id text,
  status text not null default 'open',
  last_message_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  conversation_id uuid not null references conversations(id) on delete cascade,
  direction text not null check (direction in ('inbound','outbound')),
  content text,
  provider_message_id text,
  template_name text,
  delivery_status text,
  sent_by_automation boolean not null default false,
  created_at timestamptz not null default now(),
  unique (organization_id, provider_message_id)
);

create table if not exists campaigns (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  platform text not null default 'meta',
  external_campaign_id text,
  name text not null,
  status text not null default 'draft',
  daily_budget numeric(14,2),
  lifetime_budget numeric(14,2),
  currency char(3) not null default 'PEN',
  approved_by uuid references auth.users(id) on delete set null,
  approved_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists campaign_daily_metrics (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  campaign_id uuid not null references campaigns(id) on delete cascade,
  metric_date date not null,
  spend numeric(14,2) not null default 0,
  impressions bigint not null default 0,
  reach bigint not null default 0,
  clicks bigint not null default 0,
  leads integer not null default 0,
  purchases integer not null default 0,
  attributed_revenue numeric(14,2) not null default 0,
  refunds numeric(14,2) not null default 0,
  currency char(3) not null default 'PEN',
  source_payload jsonb not null default '{}'::jsonb,
  unique (campaign_id, metric_date)
);

create table if not exists orders (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  store_id uuid references stores(id) on delete set null,
  lead_id uuid references leads(id) on delete set null,
  external_order_id text,
  status text not null,
  currency char(3) not null default 'PEN',
  subtotal numeric(14,2) not null default 0,
  shipping_amount numeric(14,2) not null default 0,
  discount_amount numeric(14,2) not null default 0,
  tax_amount numeric(14,2) not null default 0,
  refund_amount numeric(14,2) not null default 0,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  unique (organization_id, store_id, external_order_id)
);

create table if not exists order_items (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  order_id uuid not null references orders(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  sku text,
  quantity integer not null check (quantity > 0),
  unit_price numeric(14,2) not null,
  unit_cost numeric(14,2) not null default 0
);

create table if not exists automation_rules (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  event_key text not null,
  conditions jsonb not null default '{}'::jsonb,
  actions jsonb not null default '[]'::jsonb,
  enabled boolean not null default false,
  approval_required boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists automation_runs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  rule_id uuid references automation_rules(id) on delete set null,
  event_id text,
  status text not null default 'queued' check (status in ('queued','running','waiting_approval','succeeded','failed','cancelled')),
  input_payload jsonb not null default '{}'::jsonb,
  output_payload jsonb not null default '{}'::jsonb,
  error_message text,
  attempts integer not null default 0,
  started_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (organization_id, event_id)
);

create table if not exists approval_requests (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  action_type text not null,
  action_payload jsonb not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected','expired')),
  requested_by uuid references auth.users(id) on delete set null,
  decided_by uuid references auth.users(id) on delete set null,
  decided_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists integration_connections (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  provider text not null,
  external_account_id text,
  status text not null default 'pending',
  secret_reference text,
  scopes text[] not null default '{}',
  connected_at timestamptz,
  created_at timestamptz not null default now(),
  unique (organization_id, provider, external_account_id)
);

create table if not exists audit_logs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  actor_type text not null default 'user',
  action text not null,
  resource_type text,
  resource_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Ejemplo de helper RLS. Revisar como migración separada y probar con roles reales.
create or replace function public.is_org_member(target_org uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org and m.user_id = auth.uid()
  );
$$;

-- Habilitar RLS en las tablas multi-tenant después de crear el esquema:
-- alter table products enable row level security;
-- create policy products_select_org on products for select using (public.is_org_member(organization_id));
-- create policy products_insert_org on products for insert with check (public.is_org_member(organization_id));
-- create policy products_update_org on products for update using (public.is_org_member(organization_id)) with check (public.is_org_member(organization_id));
-- create policy products_delete_org on products for delete using (public.is_org_member(organization_id));
-- Repetir políticas apropiadas para cada tabla. Evitar políticas amplias en tablas de secretos o logs.


-- Catálogo de planes y control de suscripciones de ANDYCO DIGITAL STORE.
create table if not exists subscription_plans (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  currency char(3) not null default 'PEN',
  monthly_price numeric(14,2) not null default 0 check (monthly_price >= 0),
  included_credits integer not null default 0 check (included_credits >= 0),
  product_limit integer, -- NULL = sin límite definido; aplicar fair-use por backend.
  store_limit integer not null default 0 check (store_limit >= 0),
  member_limit integer not null default 1 check (member_limit > 0),
  feature_entitlements jsonb not null default '{}'::jsonb,
  provider_price_ids jsonb not null default '{}'::jsonb,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists organization_subscriptions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  plan_id uuid not null references subscription_plans(id),
  provider text,
  provider_customer_id text,
  provider_subscription_id text,
  status text not null default 'incomplete' check (status in ('trialing','active','past_due','cancel_at_period_end','canceled','incomplete','expired')),
  currency char(3) not null default 'PEN',
  amount numeric(14,2) not null default 0 check (amount >= 0),
  billing_interval text not null default 'month' check (billing_interval in ('month','year')),
  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  canceled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (provider, provider_subscription_id)
);

create index if not exists org_subscriptions_active_idx on organization_subscriptions(organization_id, status, current_period_end desc);

create table if not exists billing_invoices (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  subscription_id uuid references organization_subscriptions(id) on delete set null,
  provider text not null,
  provider_invoice_id text,
  status text not null check (status in ('draft','open','paid','failed','void','refunded','uncollectible')),
  currency char(3) not null default 'PEN',
  subtotal numeric(14,2) not null default 0,
  tax numeric(14,2) not null default 0,
  total numeric(14,2) not null default 0,
  hosted_invoice_url text,
  due_at timestamptz,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  unique (provider, provider_invoice_id)
);

create table if not exists usage_ledger (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  subscription_id uuid references organization_subscriptions(id) on delete set null,
  action_key text not null,
  credits integer not null check (credits <> 0),
  status text not null default 'committed' check (status in ('reserved','committed','released','reversed')),
  idempotency_key text not null,
  resource_type text,
  resource_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (organization_id, idempotency_key)
);

create index if not exists usage_ledger_org_created_idx on usage_ledger(organization_id, created_at desc);

create table if not exists billing_provider_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  provider_event_id text not null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  processed_at timestamptz,
  processing_error text,
  created_at timestamptz not null default now(),
  unique (provider, provider_event_id)
);

-- Semillas de planes: precios y límites iniciales propuestos, validar antes del lanzamiento.
insert into subscription_plans (code, name, monthly_price, included_credits, product_limit, store_limit, member_limit, feature_entitlements) values
('free','Gratis',0,10,3,0,1,'{"creative_basic":true,"funnel_demo":true,"manual_metrics":true}'::jsonb),
('starter','Emprende',29,100,20,1,1,'{"creative_basic":true,"product_analysis":true,"crm_basic":true,"funnel_builder":true}'::jsonb),
('growth','Crecimiento',79,500,100,2,3,'{"creative_pro":true,"product_analysis":true,"crm_advanced":true,"automations":true,"advanced_analytics":true}'::jsonb),
('business','Business',149,1500,null,5,10,'{"creative_pro":true,"product_analysis":true,"crm_advanced":true,"automations_advanced":true,"advanced_analytics":true,"team_permissions":true}'::jsonb)
on conflict (code) do update set name=excluded.name, monthly_price=excluded.monthly_price, included_credits=excluded.included_credits, product_limit=excluded.product_limit, store_limit=excluded.store_limit, member_limit=excluded.member_limit, feature_entitlements=excluded.feature_entitlements, updated_at=now();


-- Seguridad adicional para billing (aplicar en migraciones y validar con pruebas):
-- subscription_plans: lectura pública solo de planes active=true; escritura únicamente desde service role/admin interno.
-- organization_subscriptions: lectura para owner/admin de la organización; mutaciones solo por backend de billing.
-- billing_invoices: lectura para owner/admin de la organización; inserción/actualización solo por backend tras webhook verificado.
-- usage_ledger: lectura de acuerdo con rol de organización; inserción/reversión solo desde backend/worker.
-- billing_provider_events: nunca exponer payloads al cliente final; service role únicamente.
-- No activar RLS sin crear y probar políticas específicas para SELECT/INSERT/UPDATE/DELETE.
