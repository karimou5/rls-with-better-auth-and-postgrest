# Application Elysia + PostgreSQL + PostgREST

Stack complète avec authentification Better Auth, base de données PostgreSQL et API REST automatique.

## 🚀 Démarrage rapide

### 1️⃣ Copier le fichier d'environnement

```bash
cp .env.example .env
```

Éditez [.env](.env) et changez au minimum :
- `BETTER_AUTH_SECRET` : Générez un secret fort pour la production
- `POSTGRES_PASSWORD` : Changez le mot de passe par défaut

### 2️⃣ Démarrer PostgreSQL et PostgREST

```bash
docker-compose up -d
```

Vérifiez que les services sont actifs :
```bash
docker-compose ps
```

### 3️⃣ Créer les tables avec Drizzle

```bash
# Installer les dépendances
bun install

# Pousser le schéma vers PostgreSQL
bun run db:generate
bun run db:migrate

# Ou en mode "push" (développement)
bun run drizzle-kit push
```

### 4️⃣ Démarrer l'application Elysia

```bash
bun run dev
```

### 5️⃣ Tester

#### Elysia (port 4000)
```bash
curl http://localhost:4000/
# Réponse : "Hello Elysia"
```

#### PostgREST (port 3000)
```bash
curl http://localhost:3000/user
# Réponse : Liste des utilisateurs au format JSON
```

## 📦 Stack technique

- **[Elysia](https://elysiajs.com/)** - Framework web ultrarapide pour Bun
- **[Better Auth](https://better-auth.com/)** - Système d'authentification moderne
- **[Drizzle ORM](https://orm.drizzle.team/)** - TypeScript ORM
- **[PostgreSQL 16](https://www.postgresql.org/)** - Base de données
- **[PostgREST](https://postgrest.org/)** - API REST automatique

## 🏗️ Architecture

```
Frontend (3001) → Elysia (4000) → PostgreSQL (5432)
                                       ↓
                                  PostgREST (3000)
```

### Ports

| Service | Port | Description |
|---------|------|-------------|
| PostgreSQL | 5432 | Base de données |
| PostgREST | 3000 | API REST automatique (lecture seule par défaut) |
| Elysia | 4000 | Application backend avec Better Auth |
| Frontend | 3001 | Application frontend (à configurer) |

## 📁 Structure du projet

```
.
├── src/
│   ├── index.ts           # Point d'entrée Elysia
│   ├── lib/
│   │   └── auth.ts        # Configuration Better Auth
│   └── db/
│       ├── schema.ts      # Schéma Drizzle (tables)
│       └── index.ts       # Instance Drizzle
├── drizzle/               # Migrations générées
├── docker-compose.yml     # Configuration Docker
├── drizzle.config.ts      # Configuration Drizzle
├── .env                   # Variables d'environnement
└── setup-postgrest-roles.sql  # Rôles pour PostgREST
```

## 🗄️ Base de données

### Tables (Better Auth)

- `user` - Utilisateurs
- `session` - Sessions actives
- `account` - Comptes liés (OAuth, etc.)
- `verification` - Tokens de vérification

Définies dans [src/db/schema.ts](src/db/schema.ts)

### Migrations

```bash
# Générer une migration
bun run db:generate

# Appliquer les migrations
bun run db:migrate

# Mode push (développement rapide)
bun run drizzle-kit push
```

## 🔐 Authentification

Better Auth est configuré avec :
- ✅ Email & Password
- 🔒 Sessions sécurisées
- 🛡️ Protection CSRF
- 📧 Vérification email (à configurer)

### Endpoints Better Auth

Tous les endpoints sont montés sur `/api/auth/*` :

```bash
# S'inscrire
POST http://localhost:4000/api/auth/sign-up

# Se connecter
POST http://localhost:4000/api/auth/sign-in

# Se déconnecter
POST http://localhost:4000/api/auth/sign-out

# Session actuelle
GET http://localhost:4000/api/auth/session
```

## 🌐 PostgREST

API REST automatique sur vos tables PostgreSQL.

### Exemples

```bash
# Lister tous les utilisateurs
curl http://localhost:3000/user

# Filtrer par email
curl "http://localhost:3000/user?email=eq.user@example.com"

# Sessions d'un utilisateur
curl "http://localhost:3000/session?userId=eq.xxx"
```

### Permissions

Par défaut, le rôle `anon` a uniquement **SELECT**. Pour autoriser les modifications, éditez [setup-postgrest-roles.sql](setup-postgrest-roles.sql).

## 🛠️ Commandes utiles

### Docker

```bash
# Démarrer
docker-compose up -d

# Arrêter
docker-compose down

# Logs
docker-compose logs -f

# Redémarrer PostgreSQL
docker-compose restart postgres

# Accéder à la DB
docker exec -it postgres_db psql -U user -d dbname
```

### Développement

```bash
# Mode watch (redémarre automatiquement)
bun run dev

# Build
bun run build

# Linter (si configuré)
bun run lint
```

## 📚 Documentation

- [DOCKER.md](DOCKER.md) - Guide Docker complet
- [Elysia Docs](https://elysiajs.com/)
- [Better Auth Docs](https://better-auth.com/docs)
- [Drizzle Docs](https://orm.drizzle.team/docs/overview)
- [PostgREST Docs](https://postgrest.org/en/stable/)

## 🔧 Troubleshooting

### Port déjà utilisé

```bash
# Vérifier les ports utilisés
lsof -i :3000
lsof -i :4000
lsof -i :5432

# Changer les ports dans .env
```

### PostgreSQL ne démarre pas

```bash
# Voir les logs
docker-compose logs postgres

# Réinitialiser (⚠️ supprime les données)
docker-compose down -v
docker-compose up -d
```

### Elysia ne se connecte pas à PostgreSQL

Vérifiez que `DATABASE_URL` dans [.env](.env) utilise le bon port et les bons credentials.

## 📝 TODO

- [ ] Configurer l'envoi d'emails pour Better Auth
- [ ] Ajouter des tests
- [ ] Ajouter des endpoints personnalisés
- [ ] Configurer la validation des données
- [ ] Ajouter un frontend
- [ ] Déploiement en production

## 📄 License

MIT