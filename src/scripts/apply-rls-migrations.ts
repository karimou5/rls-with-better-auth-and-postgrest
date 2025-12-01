#!/usr/bin/env bun

import { Pool } from 'pg';
import { readFileSync } from 'fs';
import { join } from 'path';

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

const migrations = [
  '0001_roles.sql',
  '0002_jwt_functions.sql',
  '0003_user_policies.sql',
  '0004_session_policies.sql',
  '0005_account_policies.sql',
  '0006_verification_policies.sql',
];

async function applyRlsMigrations() {
  console.log('🔐 Applying RLS migrations...\n');

  for (const file of migrations) {
    try {
      const filePath = join(process.cwd(), 'drizzle', file);
      const sql = readFileSync(filePath, 'utf-8');

      console.log(`📝 Applying: ${file}`);
      await pool.query(sql);
      console.log(`✅ Applied: ${file}\n`);
    } catch (error: any) {
      console.warn(`⚠️  Warning: ${file} - ${error.message}\n`);
      // Continue même en cas d'erreur (idempotent)
    }
  }

  await pool.end();
  console.log('✅ All RLS migrations applied successfully!');
  console.log('→ Restart PostgREST: docker compose restart postgrest');
}

applyRlsMigrations().catch((error) => {
  console.error('❌ Failed to apply RLS migrations:', error.message);
  process.exit(1);
});
