# 📋 Organisation RLS Simplifiée

## ✅ Ce qui a été fait

### 1. Découpage des policies par entité

**Avant** : Tout dans un seul fichier `003-policies.sql` (difficile à maintenir)

**Après** : Un fichier par table dans `features/rls/policies/`
- `user.sql` - Policies pour la table USER
- `session.sql` - Policies pour la table SESSION
- `account.sql` - Policies pour la table ACCOUNT
- `verification.sql` - Policies pour la table VERIFICATION

### 2. Suppression des doublons

**Fichiers supprimés** :
- ❌ `auth-schema.ts` (doublon de `src/db/schema.ts`)
- ❌ `003-policies.sql` (remplacé par `policies/*.sql`)
- ❌ `apply-all.sql` (non utilisé)
- ❌ `docker-compose-changes.yml` (obsolète)

**Fichier unique de schéma** : `src/db/schema.ts`

### 3. Structure finale

```
features/rls/
├── 001-jwt-functions.sql        # Fonctions JWT helpers
├── 002-roles.sql                # Rôles PostgreSQL
├── policies/                    # 📂 Policies par entité
│   ├── user.sql
│   ├── session.sql
│   ├── account.sql
│   └── verification.sql
├── apply-rls.sh                 # Script d'application
└── README.md                    # Documentation
```

## 🎯 Avantages

1. **Clarté** : Chaque table a son propre fichier de policies
2. **Maintenabilité** : Facile d'ajouter/modifier des policies pour une entité
3. **Simplicité** : Plus de confusion avec auth-schema.ts
4. **Organisation** : Structure logique par entité

## 🚀 Utilisation

```bash
# Appliquer toute la configuration RLS
./features/rls/apply-rls.sh

# Ou manuellement par entité
docker exec -i postgres_db psql -U user -d dbname < features/rls/policies/user.sql
```

## 📊 Policies actuelles

| Table | Policy | Action | Description |
|-------|--------|--------|-------------|
| **user** | user_select_own | SELECT | Voir son profil |
| **user** | user_update_own | UPDATE | Modifier son profil |
| **session** | session_select_own | SELECT | Voir ses sessions |
| **session** | session_delete_own | DELETE | Supprimer ses sessions |
| **account** | account_select_own | SELECT | Voir ses comptes OAuth |
| **verification** | *(aucune)* | - | Accès bloqué (sécurité) |

## 🔧 Ajouter une nouvelle entité

1. Créer `features/rls/policies/ma_table.sql`
2. Définir les policies RLS
3. Ajouter dans `apply-rls.sh` :
   ```bash
   run_sql "${SCRIPT_DIR}/policies/ma_table.sql" "   → Policies MA_TABLE"
   ```
4. Exécuter `./features/rls/apply-rls.sh`

## 📝 Note importante

**Schéma unique** : Utilisez uniquement `src/db/schema.ts`
- Convention camelCase du projet
- Source de vérité pour Drizzle
- Pas de doublon avec auth-schema.ts
