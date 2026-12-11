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
