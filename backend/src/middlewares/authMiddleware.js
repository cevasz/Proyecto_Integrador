import jwt from 'jsonwebtoken';
import { getUserById } from '../services/userService.js';

export async function verifyToken(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader) {
    return res.status(401).json({
      error: 'Token no proporcionado'
    });
  }

  const [type, token] = authHeader.split(' ');

  if (type !== 'Bearer' || !token) {
    return res.status(401).json({
      error: 'Formato de token inválido'
    });
  }

  let decoded;

  try {
    decoded = jwt.verify(token, process.env.JWT_SECRET);
  } catch (error) {
    return res.status(401).json({
      error: 'Token inválido o expirado'
    });
  }

  // Se consulta en cada petición: desactivar a alguien o cambiar su rol surte efecto de inmediato.
  let user;

  try {
    user = await getUserById(decoded.id);
  } catch (error) {
    return res.status(503).json({
      error: 'No fue posible verificar la sesión'
    });
  }

  if (user?.estado !== 'activo') {
    return res.status(401).json({
      error: 'Usuario inactivo o eliminado'
    });
  }

  req.user = {
    id: user.id,
    username: user.username,
    rol: user.rol?.nombre,
    pais_id: user.pais?.id || null
  };

  next();
}

export function authorizeRoles(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        error: 'Usuario no autenticado'
      });
    }

    if (!allowedRoles.includes(req.user.rol)) {
      return res.status(403).json({
        error: 'No tienes permisos para realizar esta acción'
      });
    }

    next();
  };
}