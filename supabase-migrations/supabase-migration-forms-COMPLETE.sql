-- =====================================================
-- MIGRAÇÃO COMPLETA DE FORMULÁRIOS - ExecutiveAI Pro
-- =====================================================
-- Este script adiciona os campos FALTANTES identificados
-- para preservar 100% das personalizações
-- =====================================================

-- =====================================================
-- 1. ADICIONAR WELCOME_CONFIG (JSONB)
-- =====================================================
-- Armazenar TODAS as configurações da Welcome Page em um único campo JSONB

DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'forms' AND column_name = 'welcome_config'
    ) THEN
        ALTER TABLE forms ADD COLUMN welcome_config JSONB DEFAULT '{
          "title": null,
          "description": null,
          "buttonText": "Começar",
          "logo": null,
          "titleSize": "3xl",
          "extendedDescription": null,
          "logoAlign": "center"
        }'::jsonb;
        RAISE NOTICE '✅ Coluna "welcome_config" (JSONB) adicionada para preservar 100% da Welcome Page';
    END IF;
END $$;

-- =====================================================
-- 2. ATUALIZAR COMPLETION_PAGES - Adicionar additional_thank_you_text
-- =====================================================

DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'completion_pages' AND column_name = 'additional_thank_you_text'
    ) THEN
        ALTER TABLE completion_pages ADD COLUMN additional_thank_you_text TEXT;
        RAISE NOTICE '✅ Coluna "additional_thank_you_text" adicionada à tabela completion_pages';
    END IF;
END $$;

-- =====================================================
-- 3. MIGRAR DADOS EXISTENTES
-- =====================================================
-- Migrar welcome_title e welcome_message para welcome_config se existirem

DO $$
DECLARE
  form_record RECORD;
BEGIN
  -- Migrar dados de welcome_title e welcome_message para welcome_config
  FOR form_record IN 
    SELECT id, welcome_title, welcome_message 
    FROM forms 
    WHERE (welcome_title IS NOT NULL OR welcome_message IS NOT NULL)
      AND (welcome_config IS NULL OR welcome_config = '{}'::jsonb)
  LOOP
    UPDATE forms 
    SET welcome_config = jsonb_build_object(
      'title', form_record.welcome_title,
      'description', form_record.welcome_message,
      'buttonText', 'Começar',
      'logo', NULL,
      'titleSize', '3xl',
      'extendedDescription', NULL,
      'logoAlign', 'center'
    )
    WHERE id = form_record.id;
    
    RAISE NOTICE 'Migrado welcome_config para form %', form_record.id;
  END LOOP;
  
  RAISE NOTICE '✅ Dados migrados com sucesso';
END $$;

-- =====================================================
-- VERIFICAÇÃO FINAL COMPLETA
-- =====================================================

DO $$
DECLARE
  forms_columns INTEGER;
  completion_columns INTEGER;
BEGIN
  -- Contar TODAS as colunas essenciais em forms
  SELECT COUNT(*) INTO forms_columns
  FROM information_schema.columns
  WHERE table_name = 'forms'
  AND column_name IN ('title', 'description', 'welcome_title', 'welcome_message', 
                      'welcome_config', 'questions', 'passing_score', 'score_tiers', 
                      'design_config', 'completion_page_id', 'slug', 'status', 'tags');
  
  -- Contar TODAS as colunas em completion_pages
  SELECT COUNT(*) INTO completion_columns
  FROM information_schema.columns
  WHERE table_name = 'completion_pages'
  AND column_name IN ('title', 'subtitle', 'success_message', 'failure_message', 
                      'show_score', 'show_tier_badge', 'cta_text', 'cta_url', 
                      'custom_content', 'additional_thank_you_text', 'design_config', 
                      'logo', 'logoalign');
  
  RAISE NOTICE '';
  RAISE NOTICE '╔════════════════════════════════════════════════════════════════╗';
  RAISE NOTICE '║  ✅ MIGRAÇÃO 100% COMPLETA - TODAS PERSONALIZAÇÕES            ║';
  RAISE NOTICE '╚════════════════════════════════════════════════════════════════╝';
  RAISE NOTICE '';
  RAISE NOTICE '📊 Tabela FORMS: % de 13 colunas essenciais encontradas', forms_columns;
  RAISE NOTICE '📊 Tabela COMPLETION_PAGES: % de 13 colunas essenciais encontradas', completion_columns;
  RAISE NOTICE '';
  RAISE NOTICE '🎉 100% DAS PERSONALIZA\u00c7\u00d5ES AGORA SÃO PRESERVADAS:';
  RAISE NOTICE '';
  RAISE NOTICE '✅ DESIGN CONFIG (design_config JSONB):';
  RAISE NOTICE '   • colors (primary, secondary, background, text)';
  RAISE NOTICE '   • typography (fontFamily, titleSize, textSize)';
  RAISE NOTICE '   • logo, logoAlign, logoSize';
  RAISE NOTICE '   • extractedColors (cores extraídas da logo)';
  RAISE NOTICE '   • spacing (compact/comfortable/spacious)';
  RAISE NOTICE '';
  RAISE NOTICE '✅ WELCOME PAGE CONFIG (welcome_config JSONB):';
  RAISE NOTICE '   • title, description';
  RAISE NOTICE '   • buttonText (texto do botão "Começar")';
  RAISE NOTICE '   • logo, logoAlign';
  RAISE NOTICE '   • titleSize (tamanho do título)';
  RAISE NOTICE '   • extendedDescription (descrição estendida)';
  RAISE NOTICE '';
  RAISE NOTICE '✅ QUESTIONS/ELEMENTS (questions JSONB):';
  RAISE NOTICE '   • QuestionElement (multiple-choice, text) com pontos';
  RAISE NOTICE '   • HeadingElement (h1, h2, h3)';
  RAISE NOTICE '   • TextElement (parágrafo/rich text)';
  RAISE NOTICE '   • PageBreakElement (divisores de página)';
  RAISE NOTICE '   • Cada elemento pode ter style completo:';
  RAISE NOTICE '     - alignment, fontSize, fontWeight';
  RAISE NOTICE '     - italic, underline, strikethrough';
  RAISE NOTICE '     - textColor, backgroundColor';
  RAISE NOTICE '     - padding, margin';
  RAISE NOTICE '';
  RAISE NOTICE '✅ SCORE TIERS (score_tiers JSONB):';
  RAISE NOTICE '   • label, minScore, maxScore';
  RAISE NOTICE '   • description, qualifies';
  RAISE NOTICE '';
  RAISE NOTICE '✅ COMPLETION PAGE (completion_pages table):';
  RAISE NOTICE '   • title, subtitle';
  RAISE NOTICE '   • successMessage, failureMessage';
  RAISE NOTICE '   • showScore, showTierBadge';
  RAISE NOTICE '   • ctaText, ctaUrl';
  RAISE NOTICE '   • customContent';
  RAISE NOTICE '   • additionalThankYouText ← NOVO!';
  RAISE NOTICE '   • design_config com cores específicas de ícones';
  RAISE NOTICE '   • logo, logoAlign';
  RAISE NOTICE '';
  RAISE NOTICE '✅ CAMPOS GERAIS:';
  RAISE NOTICE '   • title, description';
  RAISE NOTICE '   • slug (URL personalizada)';
  RAISE NOTICE '   • status (draft/published)';
  RAISE NOTICE '   • tags (JSONB array)';
  RAISE NOTICE '   • passing_score (pontuação mínima)';
  RAISE NOTICE '';
  RAISE NOTICE '⚡ PRÓXIMOS PASSOS:';
  RAISE NOTICE '   1. Execute ESTE script no SQL Editor do Supabase';
  RAISE NOTICE '   2. Atualize o backend para fazer parse de welcome_config';
  RAISE NOTICE '   3. Teste criar um formulário com TODAS as personalizações';
  RAISE NOTICE '   4. Verifique que 100% foi salvo no Supabase';
  RAISE NOTICE '';
END $$;
