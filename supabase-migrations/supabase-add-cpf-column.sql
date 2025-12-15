-- =====================================================
-- ADICIONAR COLUNA CPF NO SUPABASE - ExecutiveAI Pro
-- =====================================================
-- Este script adiciona a coluna contact_cpf na tabela
-- form_submissions do Supabase
-- =====================================================

-- Adicionar coluna contact_cpf se ela não existir
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'contact_cpf'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN contact_cpf TEXT;
        RAISE NOTICE '✅ Coluna "contact_cpf" adicionada à tabela form_submissions';
    ELSE
        RAISE NOTICE 'ℹ️  Coluna "contact_cpf" já existe na tabela form_submissions';
    END IF;
END $$;

-- Criar índice para melhor performance nas buscas por CPF
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_indexes 
        WHERE tablename = 'form_submissions' AND indexname = 'idx_form_submissions_cpf'
    ) THEN
        CREATE INDEX idx_form_submissions_cpf ON form_submissions(contact_cpf);
        RAISE NOTICE '✅ Índice "idx_form_submissions_cpf" criado com sucesso';
    ELSE
        RAISE NOTICE 'ℹ️  Índice "idx_form_submissions_cpf" já existe';
    END IF;
END $$;

-- Verificação final
DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '╔════════════════════════════════════════════════════════════════╗';
    RAISE NOTICE '║  ✅ COLUNA CPF ADICIONADA COM SUCESSO!                        ║';
    RAISE NOTICE '╚════════════════════════════════════════════════════════════════╝';
    RAISE NOTICE '';
    RAISE NOTICE '📊 Tabela: form_submissions';
    RAISE NOTICE '📝 Coluna: contact_cpf (TEXT)';
    RAISE NOTICE '🔍 Índice: idx_form_submissions_cpf';
    RAISE NOTICE '';
    RAISE NOTICE '✅ Agora você pode enviar formulários com CPF!';
    RAISE NOTICE '';
END $$;
