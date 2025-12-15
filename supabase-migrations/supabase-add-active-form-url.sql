-- ============================================================================
-- MIGRATION: Adicionar active_form_url à tabela app_settings do Supabase
-- ============================================================================
-- Data: 2025-11-15
-- Descrição: Adiciona coluna active_form_url para armazenar URL pública do
--            formulário ativo selecionado
-- ============================================================================

-- 1. Adicionar coluna active_form_url (se não existir)
ALTER TABLE app_settings 
ADD COLUMN IF NOT EXISTS active_form_url TEXT;

-- 2. Garantir que existe uma linha com o ID fixo (singleton pattern)
INSERT INTO app_settings (
  id,
  created_at,
  updated_at
) VALUES (
  '00000000-0000-0000-0000-000000000001',
  NOW(),
  NOW()
)
ON CONFLICT (id) DO NOTHING;

-- 3. Comentário explicativo
COMMENT ON COLUMN app_settings.active_form_url IS 
'URL pública completa do formulário atualmente ativo (ex: https://workspace.tm8vsuc.repl.co/formulario/publico/UUID)';

-- ============================================================================
-- INSTRUÇÕES DE USO:
-- ============================================================================
-- 1. Acesse seu projeto Supabase: https://app.supabase.com
-- 2. Vá em: SQL Editor → New Query
-- 3. Cole este SQL e clique em RUN
-- 4. Verifique o resultado: SELECT * FROM app_settings;
-- ============================================================================
