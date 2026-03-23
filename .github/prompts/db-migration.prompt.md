---
name: db-migration
description: Generate a safe, backward-compatible Flyway database migration with rollback plan
mode: edit
---

Generate a Flyway database migration for the following schema change.

**Change Required:** ${input:schemaChangeDescription}
**Service:** ${input:serviceName}

## Migration Rules:

### Safety Requirements (production-safe)
1. **Always backward compatible** — new code must work with old schema AND new schema
2. **No blocking migrations** — avoid operations that lock tables > 1 second in prod
3. **Three-stage approach** for schema changes:
   - Stage 1: Add new columns/tables (nullable, no constraints yet)
   - Stage 2: Deploy new code that writes to both old and new
   - Stage 3: Backfill data, add constraints, remove old columns

### Naming Convention
`V{timestamp}__{description}.sql`
Example: `V20240323163045__add_subscription_tier_to_tenants.sql`

Generate the migration file(s) as:
`services/{service-name}/src/main/resources/db/migration/V{timestamp}__{description}.sql`

### Migration Template:
```sql
-- Migration: V{timestamp}__{description}
-- Jira: PROJ-NNN
-- Author: {author}
-- Date: {date}
-- Description: {what this migration does and why}
-- Rollback: V{timestamp}__rollback_{description}.sql (if manual rollback needed)

-- ============================================================
-- PRE-CHECKS (fail fast if preconditions not met)
-- ============================================================
DO $$
BEGIN
    -- Example: Verify expected table exists before altering
    IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = '{table_name}') THEN
        RAISE EXCEPTION 'Table {table_name} does not exist — migration cannot proceed';
    END IF;
END $$;

-- ============================================================
-- MIGRATION
-- ============================================================

-- Add column (nullable first — backward compatible)
ALTER TABLE {table_name}
    ADD COLUMN IF NOT EXISTS {column_name} {type};

-- Add index CONCURRENTLY (non-blocking in PostgreSQL)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_{table}_{column}
    ON {table_name} ({column_name});

-- Always include tenant_id on new tables
-- Always include audit columns on new tables
-- Example new table:
CREATE TABLE IF NOT EXISTS {new_table} (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    -- ... other columns ...
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ  -- soft delete
);

-- Row Level Security (always on tenant-scoped tables)
ALTER TABLE {new_table} ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON {new_table}
    USING (tenant_id = current_setting('app.current_tenant_id')::UUID);

-- Indexes (always on tenant_id for multi-tenant tables)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_{new_table}_tenant_id
    ON {new_table} (tenant_id);

-- Trigger for updated_at
CREATE OR REPLACE TRIGGER update_{new_table}_updated_at
    BEFORE UPDATE ON {new_table}
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### Avoid in Production Migrations:
- `ALTER TABLE ... ADD COLUMN NOT NULL` without DEFAULT (table rewrite)
- `ALTER TABLE ... ALTER COLUMN TYPE` without USING clause
- `DROP COLUMN` or `DROP TABLE` in same migration as code deployment
- Renaming columns/tables (use alias column approach instead)
- Adding foreign keys without `NOT VALID` first, then `VALIDATE CONSTRAINT` later

### Index Strategy for Large Tables:
```sql
-- Non-blocking index creation (PostgreSQL)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_name ON table_name(column);
-- Note: CONCURRENTLY cannot run inside transaction — Flyway needs outOfOrder=false
```

After generating the migration, also provide:
1. **Rollback script** (V{timestamp+1}__rollback_{description}.sql)
2. **Estimated execution time** for a table with 1M rows
3. **Lock duration** — will this block reads/writes?
4. **Pre-deployment checklist**: any manual steps required before running
