# UniLoop Node.js + Express backend

This folder is intentionally outside the Flutter project at `D:\Uniloop\uniloop`.
This folder contains the Node.js/Express REST API and MySQL database setup for
UniLoop. It is intentionally outside the Flutter project at
`D:\Uniloop\uniloop`.

The API uses parameterized MySQL queries, JWT authentication, role checks,
Helmet, CORS, and request logging.

## Install and configure the API

```powershell
npm install
Copy-Item .env.example .env
```

Keep the local `.env` file private. The defaults match the Docker MySQL setup.

## Start MySQL locally

From this folder:

```powershell
docker compose up -d
npm run dev
```

The API starts at `http://localhost:4000`.

Seeded demo accounts use the password `UniLoop@123`. Change these credentials
before using the database outside local development.

MySQL is exposed on `localhost:3307` with:

- Database: `uniloop`
- User: `uniloop_app`
- Password: `uniloop_dev_password`

The database is initialized from `database/01_schema.sql` and
`database/02_seed.sql` on the first run. The data is persisted in the
`uniloop_mysql_data` Docker volume.

## Connect with MySQL CLI

```powershell
mysql -h 127.0.0.1 -P 3307 -u uniloop_app -p uniloop
```

Enter `uniloop_dev_password` when prompted.

## Main API groups

- `GET /api/health` — API and database health
- `/api/auth` — registration, login, and current user
- `/api/users` — profiles and admin user moderation
- `/api/projects` — project marketplace and applications
- `/api/teams` — teams and members
- `/api/reminders` — personal deadlines and form reminders
- `/api/notifications` — notifications and read state
- `/api/events` — events and registrations
- `/api/alumni` — jobs and mentorship requests
- `/api/admin` — reports and moderation actions

Protected routes use:

```http
Authorization: Bearer <jwt-token>
```

To recreate the database after changing initialization SQL, remove only the
named development volume and start the container again:

```powershell
docker compose down -v
docker compose up -d
```

Do not use the development credentials or the fallback JWT secret in production.
The Flutter app still uses its local mock store until its API client is connected
to these endpoints.
