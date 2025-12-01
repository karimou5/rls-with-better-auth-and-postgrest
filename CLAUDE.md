# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Architecture Overview

This is a **dual-API architecture** combining:
- **Elysia** (port 4000): Custom backend with Better Auth
- **PostgREST** (port 3000): Auto-generated REST API directly from PostgreSQL schema
- **PostgreSQL** (port 5432): Database managed by Drizzle ORM

```
Frontend (3001) → Elysia :4000 (Better Auth) → PostgreSQL :5432 (Drizzle)
                                                      ↓
                                                PostgREST :3000 (Auto REST)
```

### Why This Matters

- **Two ways to access data**: Custom Elysia endpoints (with auth) OR PostgREST (read-only by default)
- **Schema is source of truth**: Drizzle schema in `src/db/schema.ts` drives both APIs
- **PostgREST auto-reflects DB**: Any table created by Drizzle becomes a REST endpoint automatically
- **Better Auth integration**: Uses Drizzle adapter, so auth tables are regular Drizzle tables

## Development Commands

### Essential Workflow

```bash
# Start infrastructure (always first)
docker compose up -d

# After schema changes, push to DB
bun run drizzle-kit push

# Development server (auto-reload)
bun run dev
```

### Database Management

```bash
# Generate migration files (recommended for production)
bun run db:generate

# Apply migrations
bun run db:migrate

# Quick push (development only - no migration files)
bun run drizzle-kit push

# Access PostgreSQL directly
docker exec postgres_db psql -U user -d dbname
```

### Docker Operations

**Important**: Use `docker compose` (not `docker-compose`)

```bash
# View service status
docker compose ps

# View logs
docker compose logs -f postgrest
docker compose logs -f postgres

# Restart services
docker compose restart postgrest
docker compose restart postgres

# Full reset (⚠️ DELETES ALL DATA)
docker compose down -v
docker compose up -d
```

## Critical Setup Steps

### First-Time Setup

1. **Environment**: `cp .env.example .env` (edit `BETTER_AUTH_SECRET` and `POSTGRES_PASSWORD`)
2. **Docker**: `docker compose up -d`
3. **Schema**: `bun run drizzle-kit push`
4. **PostgREST Roles** (MANUAL STEP - only needed once):
   ```bash
   docker exec postgres_db psql -U user -d dbname -f /docker-entrypoint-initdb.d/setup-postgrest-roles.sql
   docker compose restart postgrest
   ```

### Why Manual Role Setup?

PostgreSQL init scripts (`/docker-entrypoint-initdb.d/`) only run when the volume is **empty**. If you created the Docker containers before adding `setup-postgrest-roles.sql`, you must run it manually once.

**Symptom**: PostgREST returns `role "anon" does not exist`
**Fix**: Run the manual setup above

## Authentication Architecture

Better Auth is mounted directly on the Elysia app at `/api/auth/*` via `.mount(auth.handler)`.

### Protected Routes Pattern

```typescript
// src/index.ts macro pattern
.get("/user", ({ user }) => user, {
  auth: true  // <-- Enforces authentication
})
```

The `betterAuth` Elysia plugin provides:
- Macro `auth: true` for route protection
- Automatic session extraction from headers
- Returns 401 if not authenticated

### Auth Configuration

- **Provider**: Email & Password (`src/lib/auth.ts`)
- **Trusted Origins**: Configured in `auth.ts` for CORS
- **Database Adapter**: Drizzle adapter connects Better Auth to PostgreSQL
- **Tables**: `user`, `session`, `account`, `verification` (all in `src/db/schema.ts`)

## PostgREST Specifics

### Default Permissions

PostgREST uses the `anon` role with **SELECT-only** permissions. To enable writes:

1. Edit `setup-postgrest-roles.sql` (uncomment INSERT/UPDATE/DELETE line)
2. Re-run: `docker exec postgres_db psql -U user -d dbname -f /docker-entrypoint-initdb.d/setup-postgrest-roles.sql`
3. Restart: `docker compose restart postgrest`

### Cache Refresh

PostgREST caches the schema. After Drizzle schema changes:

```bash
docker compose restart postgrest
```

**Common error**: `Could not find the table 'public.user' in the schema cache`
**Fix**: Restart PostgREST after creating/modifying tables

### Query Examples

```bash
# List all users
curl http://localhost:3000/user

# Filter by email
curl "http://localhost:3000/user?email=eq.test@example.com"

# Get sessions for a user
curl "http://localhost:3000/session?userId=eq.xxxx"
```

## Database Schema Management

### Schema Definition

All tables are defined in `src/db/schema.ts` using Drizzle's `pgTable` syntax.

**Critical**: Better Auth tables (`user`, `session`, `account`, `verification`) must match Better Auth's expected schema. These are already defined correctly.

### Migration Strategy

- **Development**: Use `drizzle-kit push` for rapid iteration (no migration files)
- **Production**: Use `db:generate` + `db:migrate` to create version-controlled migrations

### Adding New Tables

1. Define in `src/db/schema.ts`
2. Export from schema file
3. Run `bun run drizzle-kit push`
4. Restart PostgREST: `docker compose restart postgrest`
5. Table immediately available at `http://localhost:3000/tablename`

## Environment Variables

### Port Configuration

- `PORT`: Elysia app (default: 4000)
- `POSTGREST_PORT`: PostgREST API (default: 3000)
- `POSTGRES_PORT`: PostgreSQL (default: 5432)
- `CORS_ORIGIN`: Frontend URL (default: http://localhost:3001)

### Database Connection

`DATABASE_URL` format: `postgresql://user:password@localhost:5432/dbname`

**Must match** the Docker PostgreSQL credentials.

## Common Issues

### PostgREST "role does not exist"
Run manual role setup (see Critical Setup Steps)

### PostgREST "table not found"
Restart PostgREST: `docker compose restart postgrest`

### Elysia can't connect to database
Verify `DATABASE_URL` in `.env` matches Docker credentials

### Port conflicts
Change ports in `.env` file, then `docker compose down && docker compose up -d`

## File Structure Notes

```
src/
├── index.ts        # Elysia app + Better Auth mounting
├── lib/
│   └── auth.ts     # Better Auth config (Drizzle adapter)
└── db/
    ├── schema.ts   # ALL tables (Better Auth + custom)
    └── index.ts    # Drizzle instance with connection pool
```

**Important**: `src/db/index.ts` exports the Drizzle instance used by both:
- Your application code
- Better Auth adapter

## Docker Compose Notes

- No `version:` attribute (modern Docker Compose)
- Health checks ensure PostgreSQL is ready before PostgREST starts
- `setup-postgrest-roles.sql` mounted as init script
- Volume `postgres_data` persists data across restarts
