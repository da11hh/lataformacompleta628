-- ============================================
-- TABELA APP_SETTINGS NO SUPABASE
-- Armazena configurações globais da aplicação
-- ============================================

-- Criar tabela se não existir
CREATE TABLE IF NOT EXISTS public.app_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_name TEXT,
  company_slug TEXT,
  supabase_url TEXT,
  supabase_anon_key TEXT,
  active_form_id UUID,
  redis_commands_today INTEGER DEFAULT 0,
  redis_commands_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Habilitar RLS (Row Level Security)
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

-- Policy para permitir leitura pública
CREATE POLICY "Allow public read access" 
ON public.app_settings 
FOR SELECT 
USING (true);

-- Policy para permitir inserção pública
CREATE POLICY "Allow public insert access" 
ON public.app_settings 
FOR INSERT 
WITH CHECK (true);

-- Policy para permitir atualização pública
CREATE POLICY "Allow public update access" 
ON public.app_settings 
FOR UPDATE 
USING (true);

-- Criar ou atualizar registro padrão
INSERT INTO public.app_settings (id)
VALUES ('00000000-0000-0000-0000-000000000001')
ON CONFLICT (id) DO NOTHING;

-- Comentários
COMMENT ON TABLE public.app_settings IS 'Configurações globais da aplicação (active_form_id, company info, etc)';
COMMENT ON COLUMN public.app_settings.active_form_id IS 'UUID do formulário atualmente ativo para compartilhamento';
