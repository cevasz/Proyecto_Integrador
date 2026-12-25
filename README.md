<div align="center">

<img src="Img/logo-latinoamerica.jpeg" alt="Latinoamérica Comparte" width="180">

# CMS Multipaís — Latinoamérica Comparte

**Gestor de contenidos para una red social de varios países: un solo panel, un portal público por país, y permisos que no se cruzan.**

![Node.js](https://img.shields.io/badge/Node.js-20+-339933?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express-API%20REST-000000?logo=express&logoColor=white)
![React](https://img.shields.io/badge/React-18-61DAFB?logo=react&logoColor=black)
![Vite](https://img.shields.io/badge/Vite-646CFF?logo=vite&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3FCF8E?logo=supabase&logoColor=white)
![JWT](https://img.shields.io/badge/Auth-JWT-000000?logo=jsonwebtokens&logoColor=white)

<img src="Img/logo-argentina.jpeg" alt="Argentina" width="70">&nbsp;
<img src="Img/logo-chile.jpeg" alt="Chile" width="70">&nbsp;
<img src="Img/logo-ecuador.jpeg" alt="Ecuador" width="70">

</div>

---

## Qué resuelve

La fundación publica noticias, testimonios y recibe solicitudes en varios países.
Cada país tiene su equipo y su portal, pero la administración es una sola. El CMS
separa el contenido por país y por rol: un editor de Chile no ve ni toca lo de
Argentina, y solo el SuperAdmin ve el conjunto.

<div align="center">
<img src="Img/portal-publico.jpeg" alt="Portal público" width="720">
</div>

## Funcionalidades

| Área | Qué hace |
|---|---|
| **Contenido** | Noticias por país (borrador → publicada → despublicada), testimonios con destacados, subida de imágenes |
| **Portal público** | Noticias y testimonios por país, formulario de contacto, cambio de país |
| **Administración** | Dashboard con estadísticas, gestión de usuarios, bitácora de auditoría |
| **Seguridad** | JWT, protección contra fuerza bruta, recuperación con pregunta de seguridad, contraseñas con bcrypt |

### Roles

| | SuperAdmin | Admin país | Editor |
|---|:-:|:-:|:-:|
| Ver contenido de todos los países | ✅ | — | — |
| Gestionar usuarios | ✅ | — | — |
| Ver auditoría | ✅ | Su país | — |
| Gestionar solicitudes de su país | ✅ | ✅ | — |
| Crear y editar contenido de su país | ✅ | ✅ | ✅ |
| Eliminar contenido | ✅ | ✅ | — |

## Arquitectura

```
frontend/  React + Vite + React Router + Bootstrap 5
   │  Axios (VITE_API_URL)
   ▼
backend/   Express · rutas → controladores → servicios
   │       middlewares: auth JWT, rol/país, subida con Multer
   ▼
Supabase   PostgreSQL + Storage
```

API: `auth`, `users`, `paises`, `noticias`, `testimonios`, `solicitudes`,
`archivos`, `audit` y `public` (esta última sin autenticación, para el portal).

<details>
<summary>Modelo de datos</summary>
<br>
<img src="Img/modelo-datos.jpeg" alt="Modelo de datos" width="720">
</details>

## Arrancar en local

Requisitos: Node.js 20+ y un proyecto en [Supabase](https://supabase.com). Ejecuta primero
[`database/esquema.sql`](database/esquema.sql) en su SQL Editor: crea las tablas, los roles,
los tres países y el espacio para imágenes.

```bash
git clone https://github.com/cevasz/Proyecto_Integrador.git
cd Proyecto_Integrador

# Backend
cd backend && npm ci
cp .env.example .env         # complétalo: ver la tabla de abajo
npm run test-connection      # comprueba la conexión y las tablas
npm run create-superadmin    # crea el usuario «superadmin»
npm run dev                  # http://localhost:3001

# Frontend (otra terminal)
cd frontend && npm ci
cp .env.example .env
npm run dev                  # http://localhost:5173  ·  panel en /admin/login
```

`start-dev.sh` levanta ambos a la vez y `verificar-requisitos.sh` revisa el entorno.

### Variables de entorno

| Archivo | Variable | Para qué |
|---|---|---|
| `backend/.env` | `PORT` | Puerto de la API (3001) |
| | `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` | Conexión a Supabase |
| | `JWT_SECRET` | Firma de tokens: usa una cadena larga y aleatoria |
| | `JWT_EXPIRES_IN` | Duración de la sesión, p. ej. `60m` |
| | `SUPERADMIN_PASSWORD` | Contraseña del primer administrador (mínimo 10 caracteres) |
| `frontend/.env` | `VITE_API_URL` | URL de la API, p. ej. `http://localhost:3001/api` |

### Scripts del backend

| Comando | |
|---|---|
| `npm run dev` / `npm start` | Desarrollo con nodemon / producción |
| `npm run create-superadmin` | Crea el SuperAdmin o le cambia la contraseña |
| `npm run create-test-users` | Usuarios de prueba por rol y país |
| `npm run create-sample-news` | Seis noticias de ejemplo, dos por país |
| `npm run test-connection` | Comprueba claves y muestra roles, países y usuarios |

---

<div align="center">
Proyecto integrador · Universidad Santo Tomás · 2026 · <a href="https://github.com/cevasz">@cevasz</a>
</div>
