-- =====================================================
-- FIX: Remove Foreign Key Constraint on tenant_id
-- =====================================================
-- Execute this SQL in your Supabase Master SQL Editor
-- (https://uniewwcpalbctkahdyxv.supabase.co/project/[PROJECT_ID]/sql)
-- =====================================================

-- Remove the foreign key constraint that blocks multi-tenant UUID generation
ALTER TABLE datacorp_checks 
DROP CONSTRAINT IF EXISTS datacorp_checks_tenant_id_fkey;

ALTER TABLE datacorp_checks 
DROP CONSTRAINT IF EXISTS datacorp_checks_tenant_id_tenants_registry_id_fk;

-- Verify the constraint has been removed
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name = 'datacorp_checks'
AND constraint_type = 'FOREIGN KEY';

-- If the above query returns no rows, the fix was successful!
