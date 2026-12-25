import bcrypt from 'bcryptjs';
import dotenv from 'dotenv';
import { supabaseAdmin } from '../config/supabase.js';

dotenv.config();

async function createSuperAdmin() {
  const username = 'superadmin';
  const password = process.env.SUPERADMIN_PASSWORD;

  if (!password || password.length < 10) {
    console.error('Define SUPERADMIN_PASSWORD en backend/.env (mínimo 10 caracteres).');
    process.exitCode = 1;
    return;
  }

  const passwordHash = await bcrypt.hash(password, 10);

  const { data: roles, error: rolError } = await supabaseAdmin
    .from('roles')
    .select('id, nombre')
    .eq('nombre', 'superadmin')
    .limit(1);

  if (rolError) {
    console.error('Error buscando rol:', rolError.message);
    return;
  }

  if (!roles || roles.length === 0) {
    console.error('No existe el rol superadmin.');
    return;
  }

  const rol = roles[0];

  const { data: existingUsers, error: existingError } = await supabaseAdmin
    .from('usuarios')
    .select('id, username')
    .eq('username', username)
    .limit(1);

  if (existingError) {
    console.error('Error validando usuario:', existingError.message);
    return;
  }

  if (existingUsers.length > 0) {
    // Se conserva la cuenta: de ella dependen noticias y auditoría.
    const { error: updateError } = await supabaseAdmin
      .from('usuarios')
      .update({ password_hash: passwordHash, rol_id: rol.id, estado: 'activo' })
      .eq('id', existingUsers[0].id);

    if (updateError) {
      console.error('Error actualizando superadmin:', updateError.message);
      return;
    }

    console.log('✅ Contraseña del superadmin actualizada');
    return;
  }

  // Crear nuevo superadmin
  const { error } = await supabaseAdmin.from('usuarios').insert([
    {
      nombre: 'Super',
      apellido: 'Admin',
      email: 'superadmin@demo.com',
      username,
      password_hash: passwordHash,
      rol_id: rol.id,
      pais_id: null,
      estado: 'activo'
    }
  ]);

  if (error) {
    console.error('Error creando superadmin:', error.message);
    return;
  }

  console.log('✅ Superadmin creado correctamente');
  console.log('👤 Usuario:', username);
  console.log('📧 Email:', 'superadmin@demo.com');
  console.log('👑 Rol: superadmin');
}

createSuperAdmin();