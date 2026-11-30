-- Cada cuenta nueva de Supabase Auth crea su fila en usuarios.
-- nombre y rol llegan en los metadatos del registro (signUp data).
create or replace function public.crear_usuario()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.usuarios (id, nombre, correo, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'nombre', split_part(new.email, '@', 1)),
    new.email,
    coalesce(new.raw_user_meta_data ->> 'rol', 'invitado')
  );
  return new;
end;
$$;

drop trigger if exists al_crear_cuenta on auth.users;
create trigger al_crear_cuenta
  after insert on auth.users
  for each row execute function public.crear_usuario();

-- Borrar la foto propia del bucket
create policy "borrar fotos con sesion" on storage.objects
  for delete to authenticated using (bucket_id = 'fotos');
