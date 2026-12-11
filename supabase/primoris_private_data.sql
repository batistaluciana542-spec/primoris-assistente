-- PRIMORIS: armazenamento privado de dados do proprietário.
-- Execute no Supabase SQL Editor, no projeto já conectado ao Render.
-- A aplicação acessa esta tabela somente pelo servidor, usando SUPABASE_SECRET_KEY.
create table if not exists public.primoris_private_data (
  id text primary key check (id = 'primary'),
  payload jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.primoris_private_data enable row level security;

revoke all on table public.primoris_private_data from anon, authenticated;
grant select, insert, update, delete on table public.primoris_private_data to service_role;

comment on table public.primoris_private_data is
  'Dados privados do PRIMORIS. Acesso exclusivo pelo backend autenticado do proprietário.';

-- Controle otimista de concorrência: impede um dispositivo de sobrescrever
-- uma versão mais recente gravada por outro dispositivo.
alter table public.primoris_private_data
  add column if not exists revision bigint not null default 1;

-- Histórico de snapshots: cada atualização preserva a versão anterior.
create table if not exists public.primoris_private_backups (
  id uuid primary key default gen_random_uuid(),
  payload jsonb not null,
  revision bigint not null,
  reason text not null default 'before_sync',
  created_at timestamptz not null default now()
);

create index if not exists primoris_private_backups_created_at_idx
  on public.primoris_private_backups (created_at desc);

alter table public.primoris_private_backups enable row level security;
revoke all on table public.primoris_private_backups from anon, authenticated;
grant select, insert, delete on table public.primoris_private_backups to service_role;

comment on table public.primoris_private_backups is
  'Snapshots anteriores dos dados privados do PRIMORIS para recuperação.';


-- Diário técnico da autonomia: prompts, respostas, código gerado e resultados.
-- O acesso é exclusivo ao backend autenticado via service_role.
create table if not exists public.primoris_autonomy_logs (
  id uuid primary key default gen_random_uuid(),
  event_type text not null default 'analysis',
  status text not null default 'completed',
  provider text,
  model text,
  title text not null default 'Atividade do PRIMORIS',
  input_text text not null default '',
  output_text text not null default '',
  generated_code text not null default '',
  result_json jsonb,
  error_text text not null default '',
  duration_ms bigint,
  created_at timestamptz not null default now()
);

create index if not exists primoris_autonomy_logs_created_at_idx
  on public.primoris_autonomy_logs (created_at desc);
create index if not exists primoris_autonomy_logs_event_type_idx
  on public.primoris_autonomy_logs (event_type, created_at desc);

alter table public.primoris_autonomy_logs enable row level security;
revoke all on table public.primoris_autonomy_logs from anon, authenticated;
grant select, insert on table public.primoris_autonomy_logs to service_role;

comment on table public.primoris_autonomy_logs is
  'Trilha de auditoria privada do PRIMORIS: prompts, saídas, código gerado e resultados verificáveis.';
