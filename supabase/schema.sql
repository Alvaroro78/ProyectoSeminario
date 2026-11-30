-- ProyectoSeminarioAlvaro · esquema de la base de datos (sale de docs/modelo.md)
-- Pegar completo en Supabase → SQL Editor → Run.

-- usuarios: el id es el mismo de la cuenta de Supabase Auth
create table usuarios (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null,
  correo text not null unique,
  rol text not null check (rol in ('organizador', 'invitado')),
  foto_url text
);

create table series (
  id uuid primary key default gen_random_uuid(),
  organizador_id uuid not null references usuarios (id),
  nombre text not null,
  descripcion text,
  creada_en timestamptz not null default now()
);

create table ediciones (
  id uuid primary key default gen_random_uuid(),
  serie_id uuid not null references series (id) on delete cascade,
  edicion_origen_id uuid references ediciones (id),
  numero int not null,
  fecha_hora timestamptz not null,
  lugar text not null,
  capacidad int not null check (capacidad > 0),
  cupo int not null check (cupo > 0),
  estado text not null default 'borrador' check (estado in ('borrador', 'publicada', 'cerrada'))
);

create table campos (
  id uuid primary key default gen_random_uuid(),
  edicion_id uuid not null references ediciones (id) on delete cascade,
  etiqueta text not null,
  tipo text not null check (tipo in ('texto', 'numero', 'si_no')),
  obligatorio boolean not null default false,
  orden int not null,
  heredado boolean not null default false
);

create table mensajes (
  id uuid primary key default gen_random_uuid(),
  edicion_id uuid not null references ediciones (id) on delete cascade,
  tipo text not null check (tipo in ('invitacion', 'recordatorio', 'agradecimiento', 'otro')),
  asunto text not null,
  cuerpo text not null,
  dias_offset int not null,
  enviado boolean not null default false,
  heredado boolean not null default false
);

create table tareas (
  id uuid primary key default gen_random_uuid(),
  edicion_id uuid not null references ediciones (id) on delete cascade,
  titulo text not null,
  responsable text not null,
  dias_offset int not null,
  completada_en date,
  heredada boolean not null default false
);

create table inscripciones (
  id uuid primary key default gen_random_uuid(),
  edicion_id uuid not null references ediciones (id) on delete cascade,
  usuario_id uuid not null references usuarios (id),
  codigo text not null,
  inscrita_en timestamptz not null default now(),
  asistio boolean not null default false,
  unique (edicion_id, usuario_id),
  unique (edicion_id, codigo)
);

create table respuestas (
  id uuid primary key default gen_random_uuid(),
  inscripcion_id uuid not null references inscripciones (id) on delete cascade,
  campo_id uuid not null references campos (id) on delete cascade,
  valor text not null
);

create table decisiones (
  id uuid primary key default gen_random_uuid(),
  edicion_id uuid not null references ediciones (id) on delete cascade,
  regla text not null check (regla in ('R1', 'R2', 'R3', 'R4', 'R5')),
  referencia text,
  aceptada boolean not null,
  decidida_en timestamptz not null default now()
);

-- Seguridad básica: solo usuarios con sesión pueden leer y escribir.
-- (Las reglas finas por organizador quedan como trabajo futuro, según la spine.)
do $$
declare t text;
begin
  foreach t in array array['usuarios','series','ediciones','campos','mensajes','tareas','inscripciones','respuestas','decisiones'] loop
    execute format('alter table %I enable row level security', t);
    execute format('create policy "con sesion" on %I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- Storage: fotos de perfil (bucket público para poder mostrarlas con su URL)
insert into storage.buckets (id, name, public) values ('fotos', 'fotos', true)
on conflict (id) do nothing;

create policy "subir fotos con sesion" on storage.objects
  for insert to authenticated with check (bucket_id = 'fotos');
create policy "cambiar fotos con sesion" on storage.objects
  for update to authenticated using (bucket_id = 'fotos');
create policy "ver fotos" on storage.objects
  for select using (bucket_id = 'fotos');
