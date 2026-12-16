-- Esquema de la app de traslado de autos (Prueba 2).
-- Sin Supabase Auth: la app usa la clave publishable (rol anon) y los roles están quemados en la app.

create table if not exists public.posiciones (
  id          bigint generated always as identity primary key,
  vehiculo_id text not null default 'AUTO-001',
  latitud     double precision not null,
  longitud    double precision not null,
  creado_en   timestamptz not null default now()
);

create table if not exists public.eventos (
  id          bigint generated always as identity primary key,
  vehiculo_id text not null default 'AUTO-001',
  tipo        text not null check (tipo in ('frenazo', 'conduccion_brusca')),
  lectura     double precision,
  latitud     double precision,
  longitud    double precision,
  fuente      text check (fuente in ('real', 'simulada')),
  ocurrido_en timestamptz not null default now()
);

create table if not exists public.mensajes (
  id        bigint generated always as identity primary key,
  autor     text not null check (autor in ('conductor', 'supervisor', 'sistema')),
  texto     text not null,
  creado_en timestamptz not null default now()
);

create index if not exists posiciones_vehiculo_idx on public.posiciones (vehiculo_id, creado_en desc);
create index if not exists eventos_vehiculo_idx on public.eventos (vehiculo_id, tipo, ocurrido_en desc);
create index if not exists mensajes_creado_idx on public.mensajes (creado_en);

alter table public.posiciones enable row level security;
alter table public.eventos    enable row level security;
alter table public.mensajes   enable row level security;

-- La app no usa Auth: el rol anon puede leer e insertar (no actualizar ni borrar).
do $$
declare t text;
begin
  foreach t in array array['posiciones', 'eventos', 'mensajes'] loop
    execute format('drop policy if exists "anon_select" on public.%I', t);
    execute format('drop policy if exists "anon_insert" on public.%I', t);
    execute format('create policy "anon_select" on public.%I for select to anon using (true)', t);
    execute format('create policy "anon_insert" on public.%I for insert to anon with check (true)', t);
    execute format('grant select, insert on public.%I to anon', t);
  end loop;
end $$;

-- Realtime: chat, posiciones (mapa del supervisor) y eventos (aviso de conducción brusca).
do $$
declare t text;
begin
  foreach t in array array['posiciones', 'eventos', 'mensajes'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;
