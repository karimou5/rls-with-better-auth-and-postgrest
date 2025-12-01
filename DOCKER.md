# Docker Setup - PostgreSQL + PostgREST + Elysia

## Services

- **PostgreSQL 16** : Base de données sur le port 5432
- **PostgREST** : API REST automatique sur le port 3000
- **Elysia** : Application backend avec Better Auth sur le port 4000

## Démarrage rapide

### 1. Démarrer les services

```bash
docker-compose up -d
```

### 2. Créer les tables avec Drizzle

```bash
# Pousser le schéma vers la base de données
bun run drizzle-kit push

# Ou générer et exécuter les migrations
bun run drizzle-kit generate
bun run drizzle-kit migrate
```

### 3. Vérifier que les services sont actifs

```bash
docker-compose ps
```

### 4. Démarrer l'application Elysia

```bash
bun run dev
```

### 5. Tester les services

#### PostgREST (port 3000)
```bash
# Récupérer tous les utilisateurs
curl http://localhost:3000/user

# Récupérer un utilisateur spécifique
curl "http://localhost:3000/user?id=eq.xxxx"

# Avec des filtres
curl "http://localhost:3000/user?name=like.*John*"
```

#### Elysia + Better Auth (port 4000)
```bash
# Endpoint de base
curl http://localhost:4000/

# Endpoint protégé (nécessite authentification)
curl http://localhost:4000/user
```

## Commandes utiles

### Voir les logs

```bash
# Tous les services
docker-compose logs -f

# Seulement PostgreSQL
docker-compose logs -f postgres

# Seulement PostgREST
docker-compose logs -f postgrest
```

### Arrêter les services

```bash
docker-compose down
```

### Arrêter et supprimer les volumes (attention : supprime les données)

```bash
docker-compose down -v
```

### Accéder à PostgreSQL

```bash
# Via docker exec
docker exec -it postgres_db psql -U user -d dbname

# Via psql local (si installé)
psql -h localhost -U user -d dbname
```

### Redémarrer un service

```bash
docker-compose restart postgres
docker-compose restart postgrest
```

## Architecture

```
┌─────────────────┐     ┌─────────────────┐
│   Frontend      │────▶│  Elysia :4000   │
│  localhost:3001 │     │  Better Auth    │
└─────────────────┘     └────────┬────────┘
                                 │
                        ┌────────▼────────┐
                        │ PostgreSQL:5432 │
                        │   (Drizzle)     │
                        └────────┬────────┘
                                 │
                        ┌────────▼────────┐
                        │ PostgREST:3000  │
                        │   (API REST)    │
                        └─────────────────┘
```

### Ports utilisés

- **5432** : PostgreSQL (base de données)
- **3000** : PostgREST (API REST automatique, lecture seule par défaut)
- **4000** : Elysia (votre application avec Better Auth)

## Configuration

Les variables d'environnement sont définies dans le fichier [.env](.env).

### Variables principales

#### PostgreSQL
- `POSTGRES_USER` : Utilisateur PostgreSQL
- `POSTGRES_PASSWORD` : Mot de passe PostgreSQL
- `POSTGRES_DB` : Nom de la base de données
- `POSTGRES_PORT` : Port PostgreSQL (5432 par défaut)

#### PostgREST
- `POSTGREST_PORT` : Port PostgREST (3000 par défaut)
- `PGRST_DB_SCHEMA` : Schéma utilisé par PostgREST (public par défaut)
- `PGRST_DB_ANON_ROLE` : Rôle anonyme pour les requêtes non authentifiées

#### Elysia Application
- `PORT` : Port de l'application Elysia (4000 par défaut)
- `NODE_ENV` : Environnement (development/production)
- `DATABASE_URL` : URL de connexion PostgreSQL
- `BETTER_AUTH_SECRET` : Secret pour Better Auth (à changer en production !)
- `BETTER_AUTH_URL` : URL de base de l'application
- `CORS_ORIGIN` : URL du frontend autorisée

## Initialisation

### Rôles PostgREST

Le fichier [setup-postgrest-roles.sql](setup-postgrest-roles.sql) est exécuté automatiquement au premier démarrage de PostgreSQL.

Il crée :
- Les rôles `anon` et `authenticator` pour PostgREST
- Les permissions de base sur le schéma `public`

### Schéma de base de données

Les tables sont gérées par **Drizzle ORM** via le fichier [src/db/schema.ts](src/db/schema.ts).

Tables définies :
- `user` - Utilisateurs
- `session` - Sessions utilisateur
- `account` - Comptes liés (OAuth, etc.)
- `verification` - Tokens de vérification

Pour créer/mettre à jour les tables :
```bash
bun run drizzle-kit push
```

## API PostgREST

PostgREST expose automatiquement toutes les tables, vues et fonctions du schéma `public` comme endpoints REST.

### Documentation API

Une fois les services démarrés, la documentation OpenAPI est disponible à :
```
http://localhost:3000/
```

### Exemples de requêtes

```bash
# GET - Lister tous les utilisateurs
curl http://localhost:3000/user

# GET - Filtrer par email
curl "http://localhost:3000/user?email=eq.user@example.com"

# GET - Lister les sessions
curl http://localhost:3000/session

# GET - Session d'un utilisateur
curl "http://localhost:3000/session?userId=eq.xxxx"

# GET - Comptes liés à un utilisateur
curl "http://localhost:3000/account?userId=eq.xxxx"

# POST - Créer (nécessite les permissions appropriées)
curl -X POST http://localhost:3000/user \
  -H "Content-Type: application/json" \
  -d '{"id":"xxx","email":"new@example.com","name":"New User","emailVerified":false,"createdAt":"2024-01-01T00:00:00Z","updatedAt":"2024-01-01T00:00:00Z"}'

# PATCH - Modifier
curl -X PATCH "http://localhost:3000/user?id=eq.xxx" \
  -H "Content-Type: application/json" \
  -d '{"name":"Updated Name"}'

# DELETE - Supprimer
curl -X DELETE "http://localhost:3000/user?id=eq.xxx"
```

> **Note** : Par défaut, le rôle `anon` a uniquement les permissions SELECT. Pour permettre INSERT/UPDATE/DELETE, décommentez les lignes correspondantes dans [setup-postgrest-roles.sql](setup-postgrest-roles.sql).

## Volumes

- `postgres_data` : Données persistantes de PostgreSQL

## Réseau

Les services communiquent via le réseau `app_network`.

## Troubleshooting

### PostgREST ne démarre pas

Vérifiez que PostgreSQL est bien démarré :
```bash
docker-compose logs postgres
```

### Erreur de connexion

Assurez-vous que les credentials dans `.env` correspondent à ceux utilisés dans `docker-compose.yml`.

### Réinitialiser la base de données

```bash
docker-compose down -v
docker-compose up -d
```

Cela supprimera toutes les données et réexécutera `init.sql`.
