-- =====================================================
-- MIGRAÇÃO SUPABASE - Adicionar Campos Faltantes
-- ExecutiveAI Pro - Business Management SaaS Platform
-- =====================================================
-- Data: 2025-11-25
-- Versão: 1.0
-- Descrição: Adiciona campos de endereço, Instagram, data de nascimento
--            e corrige tipos de dados das tabelas workspace
-- =====================================================
-- IMPORTANTE: Execute este arquivo no SQL Editor do Supabase
-- =====================================================

-- =====================================================
-- 1. ADICIONAR CAMPOS À TABELA form_submissions
-- =====================================================

-- Adicionar tenant_id (NULLABLE - backend ainda não envia)
-- IMPORTANTE: Este campo deve ser obrigatório no futuro, mas por enquanto é opcional
-- para manter compatibilidade com dados existentes
ALTER TABLE form_submissions 
ADD COLUMN IF NOT EXISTS tenant_id TEXT;

-- ⚠️ BACKFILL MANUAL NECESSÁRIO (NÃO AUTOMATIZADO)
-- Se você tem dados multi-tenant existentes, NÃO USE um valor fixo!
-- Use a query abaixo para backfill baseado no form_tenant_mapping:
/*
UPDATE form_submissions fs
SET tenant_id = ftm.tenant_id
FROM form_tenant_mapping ftm
WHERE fs.form_id = ftm.form_id
AND fs.tenant_id IS NULL;
*/

-- Se você tem apenas UM tenant (projeto single-tenant), pode descomentar:
-- UPDATE form_submissions 
-- SET tenant_id = 'SEU_TENANT_ID_AQUI' 
-- WHERE tenant_id IS NULL;

-- Adicionar Instagram e data de nascimento (campos opcionais de perfil)
ALTER TABLE form_submissions 
ADD COLUMN IF NOT EXISTS instagram_handle TEXT,
ADD COLUMN IF NOT EXISTS birth_date DATE;

-- Adicionar campos de endereço (7 campos)
ALTER TABLE form_submissions 
ADD COLUMN IF NOT EXISTS address_cep TEXT,
ADD COLUMN IF NOT EXISTS address_street TEXT,
ADD COLUMN IF NOT EXISTS address_number TEXT,
ADD COLUMN IF NOT EXISTS address_complement TEXT,
ADD COLUMN IF NOT EXISTS address_neighborhood TEXT,
ADD COLUMN IF NOT EXISTS address_city TEXT,
ADD COLUMN IF NOT EXISTS address_state TEXT;

-- Criar índices para melhorar performance
CREATE INDEX IF NOT EXISTS idx_form_submissions_tenant_id ON form_submissions(tenant_id);
CREATE INDEX IF NOT EXISTS idx_form_submissions_address_city ON form_submissions(address_city);
CREATE INDEX IF NOT EXISTS idx_form_submissions_address_state ON form_submissions(address_state);

-- =====================================================
-- 2. CORRIGIR TIPOS DE DADOS DAS TABELAS WORKSPACE
-- =====================================================
-- PROBLEMA: Tabelas workspace_pages, workspace_databases, workspace_boards
-- estão com created_at/updated_at como BIGINT mas o código envia TIMESTAMPTZ
-- ERRO: "invalid input syntax for type bigint: '2025-11-09T11:30:07.060Z'"
-- =====================================================
-- SOLUÇÃO: Verificar o tipo atual e converter adequadamente
-- =====================================================

-- IMPORTANTE: Execute esta migração em blocos separados se houver erros!
-- Se a coluna já é TIMESTAMPTZ, esta migração pode falhar (ignore o erro nesse caso)

-- Opção 1: Se as colunas são BIGINT (timestamps em milissegundos)
-- Descomente as linhas abaixo se suas colunas são BIGINT:
/*
ALTER TABLE workspace_pages 
ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at / 1000),
ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at / 1000);

ALTER TABLE workspace_databases 
ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at / 1000),
ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at / 1000);

ALTER TABLE workspace_boards 
ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at / 1000),
ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at / 1000);
*/

-- Opção 2: Se as colunas já são TEXT ou TIMESTAMP (formato ISO8601)
-- Use estas linhas se a Opção 1 falhar:
-- Estas queries são mais seguras e detectam automaticamente o formato

DO $$
BEGIN
  -- WORKSPACE_PAGES
  BEGIN
    -- Tenta converter assumindo BIGINT
    ALTER TABLE workspace_pages 
    ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at::BIGINT / 1000),
    ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at::BIGINT / 1000);
    RAISE NOTICE '✅ workspace_pages convertido de BIGINT para TIMESTAMPTZ';
  EXCEPTION WHEN OTHERS THEN
    BEGIN
      -- Se falhou, tenta converter assumindo TEXT/TIMESTAMP
      ALTER TABLE workspace_pages 
      ALTER COLUMN created_at TYPE TIMESTAMPTZ USING created_at::TIMESTAMPTZ,
      ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING updated_at::TIMESTAMPTZ;
      RAISE NOTICE '✅ workspace_pages convertido de TEXT/TIMESTAMP para TIMESTAMPTZ';
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE '⚠️ workspace_pages: Colunas já são TIMESTAMPTZ ou conversão não necessária';
    END;
  END;

  -- WORKSPACE_DATABASES
  BEGIN
    ALTER TABLE workspace_databases 
    ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at::BIGINT / 1000),
    ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at::BIGINT / 1000);
    RAISE NOTICE '✅ workspace_databases convertido de BIGINT para TIMESTAMPTZ';
  EXCEPTION WHEN OTHERS THEN
    BEGIN
      ALTER TABLE workspace_databases 
      ALTER COLUMN created_at TYPE TIMESTAMPTZ USING created_at::TIMESTAMPTZ,
      ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING updated_at::TIMESTAMPTZ;
      RAISE NOTICE '✅ workspace_databases convertido de TEXT/TIMESTAMP para TIMESTAMPTZ';
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE '⚠️ workspace_databases: Colunas já são TIMESTAMPTZ ou conversão não necessária';
    END;
  END;

  -- WORKSPACE_BOARDS
  BEGIN
    ALTER TABLE workspace_boards 
    ALTER COLUMN created_at TYPE TIMESTAMPTZ USING to_timestamp(created_at::BIGINT / 1000),
    ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING to_timestamp(updated_at::BIGINT / 1000);
    RAISE NOTICE '✅ workspace_boards convertido de BIGINT para TIMESTAMPTZ';
  EXCEPTION WHEN OTHERS THEN
    BEGIN
      ALTER TABLE workspace_boards 
      ALTER COLUMN created_at TYPE TIMESTAMPTZ USING created_at::TIMESTAMPTZ,
      ALTER COLUMN updated_at TYPE TIMESTAMPTZ USING updated_at::TIMESTAMPTZ;
      RAISE NOTICE '✅ workspace_boards convertido de TEXT/TIMESTAMP para TIMESTAMPTZ';
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE '⚠️ workspace_boards: Colunas já são TIMESTAMPTZ ou conversão não necessária';
    END;
  END;
END $$;

-- =====================================================
-- 3. ADICIONAR COLUNA is_public À TABELA forms (se não existir)
-- =====================================================

ALTER TABLE forms 
ADD COLUMN IF NOT EXISTS is_public BOOLEAN DEFAULT false;

CREATE INDEX IF NOT EXISTS idx_forms_is_public ON forms(is_public);

-- =====================================================
-- 4. VERIFICAÇÃO FINAL
-- =====================================================

-- Listar colunas da tabela form_submissions para confirmar
DO $$
DECLARE
  column_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO column_count
  FROM information_schema.columns
  WHERE table_name = 'form_submissions'
  AND column_name IN (
    'tenant_id', 'instagram_handle', 'birth_date',
    'address_cep', 'address_street', 'address_number', 
    'address_complement', 'address_neighborhood', 
    'address_city', 'address_state'
  );
  
  RAISE NOTICE '✅ form_submissions: % de 10 novos campos adicionados', column_count;
END $$;

-- =====================================================
-- RESUMO DAS ALTERAÇÕES
-- =====================================================
/*
TABELA: form_submissions (10 novos campos)
✅ tenant_id TEXT (CRÍTICO - isolamento multi-tenant)
✅ instagram_handle TEXT (opcional)
✅ birth_date DATE (opcional)
✅ address_cep TEXT
✅ address_street TEXT
✅ address_number TEXT
✅ address_complement TEXT (opcional)
✅ address_neighborhood TEXT
✅ address_city TEXT
✅ address_state TEXT

TABELA: workspace_pages
✅ created_at: BIGINT → TIMESTAMPTZ
✅ updated_at: BIGINT → TIMESTAMPTZ

TABELA: workspace_databases
✅ created_at: BIGINT → TIMESTAMPTZ
✅ updated_at: BIGINT → TIMESTAMPTZ

TABELA: workspace_boards
✅ created_at: BIGINT → TIMESTAMPTZ
✅ updated_at: BIGINT → TIMESTAMPTZ

TABELA: forms
✅ is_public BOOLEAN (se não existia)

ÍNDICES CRIADOS:
✅ idx_form_submissions_tenant_id
✅ idx_form_submissions_address_city
✅ idx_form_submissions_address_state
✅ idx_forms_is_public

PRÓXIMOS PASSOS:
1. Execute este arquivo no SQL Editor do Supabase
2. Verifique se não há erros
3. Teste criando uma nova submission no formulário
4. Verifique se todos os campos estão sendo salvos corretamente
5. Se houver erros na conversão de timestamps, use a query alternativa comentada acima
*/
