-- Cuentas de demostración (clave 123456). El trigger al_crear_cuenta crea su fila en usuarios.
with demo (nombre, correo, rol) as (values
  ('Laura Gómez', 'laura@eventos.co', 'organizador'),
  ('Jorge Ramírez', 'jorge@eventos.co', 'organizador'),
  ('Ana María Torres', 'ana.torres@correo.co', 'invitado'),
  ('Juan David Rojas', 'juan.rojas@correo.co', 'invitado'),
  ('Camila Herrera', 'camila.herrera@correo.co', 'invitado'),
  ('Santiago Morales', 'santiago.morales@correo.co', 'invitado'),
  ('Daniela Castillo', 'daniela.castillo@correo.co', 'invitado'),
  ('Felipe Cardona', 'felipe.cardona@correo.co', 'invitado'),
  ('Mariana Ospina', 'mariana.ospina@correo.co', 'invitado'),
  ('Andrés Quintero', 'andres.quintero@correo.co', 'invitado'),
  ('Paula Andrea Vélez', 'paula.velez@correo.co', 'invitado'),
  ('Sebastián Muñoz', 'sebastian.munoz@correo.co', 'invitado'),
  ('Natalia Guzmán', 'natalia.guzman@correo.co', 'invitado'),
  ('Mateo Salazar', 'mateo.salazar@correo.co', 'invitado'),
  ('Valentina Ríos', 'valentina.rios@correo.co', 'invitado'),
  ('Julián Arango', 'julian.arango@correo.co', 'invitado'),
  ('Isabella Zapata', 'isabella.zapata@correo.co', 'invitado'),
  ('Nicolás Restrepo', 'nicolas.restrepo@correo.co', 'invitado'),
  ('Sara Londoño', 'sara.londono@correo.co', 'invitado'),
  ('Tomás Giraldo', 'tomas.giraldo@correo.co', 'invitado'),
  ('Manuela Duque', 'manuela.duque@correo.co', 'invitado'),
  ('Alejandro Pineda', 'alejandro.pineda@correo.co', 'invitado'),
  ('Gabriela Montoya', 'gabriela.montoya@correo.co', 'invitado'),
  ('Esteban Correa', 'esteban.correa@correo.co', 'invitado'),
  ('Luisa Fernanda Ruiz', 'luisa.ruiz@correo.co', 'invitado'),
  ('David Escobar', 'david.escobar@correo.co', 'invitado'),
  ('Carolina Mesa', 'carolina.mesa@correo.co', 'invitado')
), nuevos as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, email_change, email_change_token_new, recovery_token
  )
  select '00000000-0000-0000-0000-000000000000', gen_random_uuid(), 'authenticated', 'authenticated',
         d.correo, extensions.crypt('123456', extensions.gen_salt('bf')), now(),
         '{"provider":"email","providers":["email"]}'::jsonb,
         jsonb_build_object('nombre', d.nombre, 'rol', d.rol), now(), now(), '', '', '', ''
  from demo d
  where not exists (select 1 from auth.users u where u.email = d.correo)
  returning id, email
)
insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), n.id, n.id::text,
       jsonb_build_object('sub', n.id::text, 'email', n.email, 'email_verified', true),
       'email', now(), now(), now()
from nuevos n;
