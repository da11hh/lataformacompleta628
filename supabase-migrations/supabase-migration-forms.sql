-- =====================================================
-- MIGRAÇÃO DE FORMULÁRIOS - ExecutiveAI Pro
-- =====================================================
-- Este script atualiza as tabelas de formulários no Supabase
-- para suportar TODAS as personaliz açõ

es (cores, designs, etc)
-- 
-- EXECUTE ESTE ARQUIVO NO SQL EDITOR DO SUPABASE
-- =====================================================

-- =====================================================
-- 1. MIGRAR TABELA FORMS (Adicionar colunas faltantes)
-- =====================================================

-- Adicionar coluna title (renomeando name se necessário)
DO $$ 
BEGIN
    -- Verificar se a coluna 'name' existe
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'name'
    ) THEN
        -- Renomear 'name' para 'title'
        ALTER TABLE forms RENAME COLUMN name TO title;
        RAISE NOTICE '✅ Coluna "name" renomeada para "title"';
    END IF;
    
    -- Verificar se a coluna 'title' não existe
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'title'
    ) THEN
        ALTER TABLE forms ADD COLUMN title TEXT NOT NULL DEFAULT 'Formulário Sem Título';
        RAISE NOTICE '✅ Coluna "title" adicionada';
    END IF;
END $$;

-- Adicionar welcome_title
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'welcome_title'
    ) THEN
        ALTER TABLE forms ADD COLUMN welcome_title TEXT;
        RAISE NOTICE '✅ Coluna "welcome_title" adicionada';
    END IF;
END $$;

-- Adicionar welcome_message
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'welcome_message'
    ) THEN
        ALTER TABLE forms ADD COLUMN welcome_message TEXT;
        RAISE NOTICE '✅ Coluna "welcome_message" adicionada';
    END IF;
END $$;

-- Renomear 'fields' para 'questions' (se necessário)
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'fields'
    ) THEN
        ALTER TABLE forms RENAME COLUMN fields TO questions;
        RAISE NOTICE '✅ Coluna "fields" renomeada para "questions"';
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'questions'
    ) THEN
        ALTER TABLE forms ADD COLUMN questions JSONB NOT NULL DEFAULT '[]'::jsonb;
        RAISE NOTICE '✅ Coluna "questions" adicionada';
    END IF;
END $$;

-- Adicionar passing_score
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'passing_score'
    ) THEN
        ALTER TABLE forms ADD COLUMN passing_score INTEGER NOT NULL DEFAULT 0;
        RAISE NOTICE '✅ Coluna "passing_score" adicionada';
    END IF;
END $$;

-- Adicionar score_tiers
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'score_tiers'
    ) THEN
        ALTER TABLE forms ADD COLUMN score_tiers JSONB;
        RAISE NOTICE '✅ Coluna "score_tiers" adicionada';
    END IF;
END $$;

-- Adicionar design_config
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'design_config'
    ) THEN
        ALTER TABLE forms ADD COLUMN design_config JSONB DEFAULT '{
          "colors": {
            "primary": "hsl(221, 83%, 53%)",
            "secondary": "hsl(210, 40%, 96%)",
            "background": "hsl(0, 0%, 100%)",
            "text": "hsl(222, 47%, 11%)"
          },
          "typography": {
            "fontFamily": "Inter",
            "titleSize": "2xl",
            "textSize": "base"
          },
          "logo": null,
          "spacing": "comfortable"
        }'::jsonb;
        RAISE NOTICE '✅ Coluna "design_config" adicionada';
    END IF;
END $$;

-- Adicionar slug
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'slug'
    ) THEN
        ALTER TABLE forms ADD COLUMN slug TEXT;
        RAISE NOTICE '✅ Coluna "slug" adicionada';
    END IF;
END $$;

-- Adicionar status
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'status'
    ) THEN
        ALTER TABLE forms ADD COLUMN status TEXT DEFAULT 'draft';
        RAISE NOTICE '✅ Coluna "status" adicionada';
    END IF;
END $$;

-- Adicionar tags
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'tags'
    ) THEN
        ALTER TABLE forms ADD COLUMN tags JSONB DEFAULT '[]'::jsonb;
        RAISE NOTICE '✅ Coluna "tags" adicionada';
    END IF;
END $$;

-- Remover coluna 'settings' antiga (se existir e não for usada)
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'settings'
    ) THEN
        -- Comentar a linha abaixo se quiser manter a coluna settings
        -- ALTER TABLE forms DROP COLUMN settings;
        RAISE NOTICE 'ℹ️  Coluna "settings" mantida (remova manualmente se não usar)';
    END IF;
END $$;

-- =====================================================
-- 2. CRIAR TABELA COMPLETION_PAGES (se não existir)
-- =====================================================

CREATE TABLE IF NOT EXISTS completion_pages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT 'Obrigado!',
  subtitle TEXT,
  success_message TEXT NOT NULL DEFAULT 'Parabéns! Você está qualificado. Entraremos em contato em breve.',
  failure_message TEXT NOT NULL DEFAULT 'Obrigado pela sua participação. Infelizmente você não atingiu a pontuação mínima.',
  show_score BOOLEAN DEFAULT true,
  show_tier_badge BOOLEAN DEFAULT true,
  logo TEXT,
  logo_align TEXT DEFAULT 'center',
  success_icon_color TEXT DEFAULT 'hsl(142, 71%, 45%)',
  failure_icon_color TEXT DEFAULT 'hsl(0, 84%, 60%)',
  success_icon_image TEXT,
  failure_icon_image TEXT,
  success_icon_type TEXT DEFAULT 'check-circle',
  failure_icon_type TEXT DEFAULT 'x-circle',
  cta_text TEXT,
  cta_url TEXT,
  custom_content TEXT,
  design_config JSONB DEFAULT '{
    "colors": {
      "primary": "hsl(221, 83%, 53%)",
      "secondary": "hsl(210, 40%, 96%)",
      "background": "hsl(0, 0%, 100%)",
      "text": "hsl(222, 47%, 11%)"
    },
    "typography": {
      "fontFamily": "Inter",
      "titleSize": "2xl",
      "textSize": "base"
    },
    "spacing": "comfortable"
  }'::jsonb,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_completion_pages_created ON completion_pages(created_at DESC);

-- Adicionar completion_page_id em forms (se não existir)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'completion_page_id'
    ) THEN
        ALTER TABLE forms ADD COLUMN completion_page_id UUID REFERENCES completion_pages(id) ON DELETE SET NULL;
        CREATE INDEX IF NOT EXISTS idx_forms_completion_page ON forms(completion_page_id);
        RAISE NOTICE '✅ Coluna "completion_page_id" adicionada com foreign key';
    END IF;
END $$;

-- =====================================================
-- 3. CRIAR TABELA FORM_TEMPLATES (se não existir)
-- =====================================================

CREATE TABLE IF NOT EXISTS form_templates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  thumbnail_url TEXT,
  design_config JSONB NOT NULL,
  questions JSONB NOT NULL,
  is_default BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_form_templates_created ON form_templates(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_form_templates_default ON form_templates(is_default);

-- =====================================================
-- 4. MIGRAR TABELA FORM_SUBMISSIONS
-- =====================================================

-- Renomear 'responses' para 'answers' (se necessário)
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'responses'
    ) THEN
        ALTER TABLE form_submissions RENAME COLUMN responses TO answers;
        RAISE NOTICE '✅ Coluna "responses" renomeada para "answers"';
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'answers'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN answers JSONB NOT NULL DEFAULT '{}'::jsonb;
        RAISE NOTICE '✅ Coluna "answers" adicionada';
    END IF;
END $$;

-- Garantir que total_score existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'total_score'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN total_score INTEGER NOT NULL DEFAULT 0;
        RAISE NOTICE '✅ Coluna "total_score" adicionada';
    END IF;
END $$;

-- Garantir que passed existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'passed'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN passed BOOLEAN NOT NULL DEFAULT false;
        RAISE NOTICE '✅ Coluna "passed" adicionada';
    END IF;
END $$;

-- Garantir que contact_name existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'contact_name'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN contact_name TEXT;
        RAISE NOTICE '✅ Coluna "contact_name" adicionada';
    END IF;
END $$;

-- Garantir que contact_email existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'contact_email'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN contact_email TEXT;
        RAISE NOTICE '✅ Coluna "contact_email" adicionada';
    END IF;
END $$;

-- Garantir que contact_phone existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'form_submissions' AND column_name = 'contact_phone'
    ) THEN
        ALTER TABLE form_submissions ADD COLUMN contact_phone TEXT;
        RAISE NOTICE '✅ Coluna "contact_phone" adicionada';
    END IF;
END $$;

-- =====================================================
-- 5. ATUALIZAR TRIGGERS E FUNÇÕES
-- =====================================================

-- Criar função update_updated_at_column se não existir
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger para atualizar updated_at automaticamente em completion_pages
DROP TRIGGER IF EXISTS update_completion_pages_updated_at ON completion_pages;
CREATE TRIGGER update_completion_pages_updated_at 
BEFORE UPDATE ON completion_pages
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger para atualizar updated_at automaticamente em form_templates
DROP TRIGGER IF EXISTS update_form_templates_updated_at ON form_templates;
CREATE TRIGGER update_form_templates_updated_at 
BEFORE UPDATE ON form_templates
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger para atualizar updated_at automaticamente em forms (se não existir)
DROP TRIGGER IF EXISTS update_forms_updated_at ON forms;
CREATE TRIGGER update_forms_updated_at 
BEFORE UPDATE ON forms
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- VERIFICAÇÃO FINAL
-- =====================================================

DO $$
DECLARE
  forms_columns INTEGER;
  submissions_columns INTEGER;
BEGIN
  -- Contar colunas em forms
  SELECT COUNT(*) INTO forms_columns
  FROM information_schema.columns
  WHERE table_name = 'forms'
  AND column_name IN ('title', 'description', 'welcome_title', 'welcome_message', 
                      'questions', 'passing_score', 'score_tiers', 'design_config',
                      'completion_page_id', 'slug', 'status', 'tags');
  
  -- Contar colunas em form_submissions
  SELECT COUNT(*) INTO submissions_columns
  FROM information_schema.columns
  WHERE table_name = 'form_submissions'
  AND column_name IN ('answers', 'total_score', 'passed', 'contact_name', 
                      'contact_email', 'contact_phone');
  
  RAISE NOTICE '';
  RAISE NOTICE '╔════════════════════════════════════════════════════════════════╗';
  RAISE NOTICE '║  ✅ MIGRAÇÃO DE FORMULÁRIOS CONCLUÍDA!                        ║';
  RAISE NOTICE '╚════════════════════════════════════════════════════════════════╝';
  RAISE NOTICE '';
  RAISE NOTICE '📊 Tabela FORMS: % de 12 colunas essenciais verificadas', forms_columns;
  RAISE NOTICE '📊 Tabela FORM_SUBMISSIONS: % de 6 colunas essenciais verificadas', submissions_columns;
  RAISE NOTICE '';
  RAISE NOTICE '✅ Tabelas adicionadas:';
  RAISE NOTICE '   - completion_pages (páginas de conclusão personalizadas)';
  RAISE NOTICE '   - form_templates (templates reutilizáveis)';
  RAISE NOTICE '';
  RAISE NOTICE '🎉 Agora sua plataforma de formulários suporta:';
  RAISE NOTICE '   ✓ Cores e designs personalizados (design_config)';
  RAISE NOTICE '   ✓ Welcome pages com título e mensagem customizados';
  RAISE NOTICE '   ✓ Sistema de pontuação com score tiers';
  RAISE NOTICE '   ✓ Páginas de conclusão totalmente personalizadas';
  RAISE NOTICE '   ✓ Templates reutilizáveis';
  RAISE NOTICE '   ✓ Tags e status de formulários';
  RAISE NOTICE '   ✓ Slugs personalizados';
  RAISE NOTICE '';
  RAISE NOTICE '⚡ PRÓXIMOS PASSOS:';
  RAISE NOTICE '   1. Teste criar um formulário no frontend';
  RAISE NOTICE '   2. Personalize cores e designs';
  RAISE NOTICE '   3. Verifique que tudo está sendo salvo no Supabase';
  RAISE NOTICE '';
END $$;
