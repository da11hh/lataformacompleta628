-- =====================================================
-- SCHEMA COMPLETO DO SUPABASE - ATUALIZADO
-- ExecutiveAI Pro - Business Management SaaS Platform
-- =====================================================
-- Execute este arquivo completo no SQL Editor do Supabase
-- para criar todas as tabelas necessárias
-- =====================================================
-- IMPORTANTE: Se você já tem tabelas criadas, use o arquivo
-- "supabase-migration-forms.sql" ao invés deste
-- =====================================================

-- =====================================================
-- 1. WORKSPACE TABLES (Módulo Notion-style)
-- =====================================================

-- Páginas do Workspace
CREATE TABLE IF NOT EXISTS workspace_pages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  icon TEXT,
  parent_id UUID,
  blocks JSONB DEFAULT '[]'::jsonb,
  databases JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);

CREATE INDEX IF NOT EXISTS idx_workspace_pages_parent ON workspace_pages(parent_id);
CREATE INDEX IF NOT EXISTS idx_workspace_pages_client ON workspace_pages(client_id);

-- Databases do Workspace
CREATE TABLE IF NOT EXISTS workspace_databases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  properties JSONB DEFAULT '{}'::jsonb,
  items JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);

CREATE INDEX IF NOT EXISTS idx_workspace_databases_client ON workspace_databases(client_id);

-- Boards Kanban do Workspace
CREATE TABLE IF NOT EXISTS workspace_boards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  columns JSONB DEFAULT '[]'::jsonb,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  tenant_id TEXT,
  client_id TEXT
);

CREATE INDEX IF NOT EXISTS idx_workspace_boards_client ON workspace_boards(client_id);

-- =====================================================
-- 2. FORMS TABLES (Plataforma de Formulários) - ATUALIZADO
-- =====================================================

-- Páginas de Conclusão Personalizadas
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

-- Templates de Formulários
CREATE TABLE IF NOT EXISTS forms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Informações básicas
  title TEXT NOT NULL,
  description TEXT,
  
  -- Welcome page (ATUALIZADO - inclui welcome_config)
  welcome_title TEXT,
  welcome_message TEXT,
  welcome_config JSONB,
  
  -- Perguntas e estrutura
  questions JSONB NOT NULL DEFAULT '[]'::jsonb,
  elements JSONB DEFAULT '[]'::jsonb,
  
  -- Sistema de pontuação
  passing_score INTEGER NOT NULL DEFAULT 0,
  score_tiers JSONB,
  
  -- Personalização completa de design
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
    "logo": null,
    "spacing": "comfortable"
  }'::jsonb,
  
  -- Página de conclusão customizada
  completion_page_id UUID REFERENCES completion_pages(id) ON DELETE SET NULL,
  
  -- Metadados
  slug TEXT,
  status TEXT DEFAULT 'draft',
  tags JSONB DEFAULT '[]'::jsonb,
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_forms_created ON forms(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_forms_completion_page ON forms(completion_page_id);
CREATE INDEX IF NOT EXISTS idx_forms_status ON forms(status);

-- Submissões de Formulários
CREATE TABLE IF NOT EXISTS form_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  form_id UUID REFERENCES forms(id) ON DELETE CASCADE,
  
  -- Respostas e pontuação
  answers JSONB NOT NULL DEFAULT '{}'::jsonb,
  total_score INTEGER NOT NULL DEFAULT 0,
  passed BOOLEAN NOT NULL DEFAULT false,
  
  -- Dados de contato
  contact_name TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  contact_cpf TEXT,
  
  -- Timestamp
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_form_submissions_form ON form_submissions(form_id);
CREATE INDEX IF NOT EXISTS idx_form_submissions_created ON form_submissions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_form_submissions_phone ON form_submissions(contact_phone);
CREATE INDEX IF NOT EXISTS idx_form_submissions_cpf ON form_submissions(contact_cpf);
CREATE INDEX IF NOT EXISTS idx_form_submissions_passed ON form_submissions(passed);

-- Templates Reutilizáveis de Formulários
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
-- 3. PRODUTO TABLES (Gestão de Produtos)
-- =====================================================

-- Produtos
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  image TEXT,
  barcode TEXT UNIQUE,
  reference TEXT,
  description TEXT NOT NULL,
  number TEXT,
  color TEXT,
  category TEXT,
  subcategory TEXT,
  price NUMERIC(10,2),
  stock INTEGER DEFAULT 0,
  supplier TEXT,
  weight TEXT,
  gold_plating_millesimal TEXT,
  purchase_cost NUMERIC(10,2),
  gold_plating_cost NUMERIC(10,2),
  rhodium_plating_cost NUMERIC(10,2),
  silver_plating_cost NUMERIC(10,2),
  varnish_cost NUMERIC(10,2),
  labor_cost NUMERIC(10,2),
  wholesale_price NUMERIC(10,2),
  nfe_data TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_products_barcode ON products(barcode);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_supplier ON products(supplier);

-- Fornecedores
CREATE TABLE IF NOT EXISTS suppliers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  cpf_cnpj TEXT UNIQUE,
  razao_social TEXT,
  inscricao_estadual TEXT,
  referencia TEXT,
  endereco TEXT,
  numero TEXT,
  bairro TEXT,
  cidade TEXT NOT NULL,
  uf TEXT NOT NULL,
  cep TEXT,
  pais TEXT,
  nome_contato TEXT,
  email TEXT NOT NULL,
  telefone TEXT NOT NULL,
  telefone2 TEXT,
  whatsapp TEXT,
  observacoes TEXT
);

CREATE INDEX IF NOT EXISTS idx_suppliers_cpf_cnpj ON suppliers(cpf_cnpj);
CREATE INDEX IF NOT EXISTS idx_suppliers_nome ON suppliers(nome);

-- Revendedores
CREATE TABLE IF NOT EXISTS resellers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  cpf TEXT UNIQUE,
  telefone TEXT NOT NULL,
  email TEXT NOT NULL,
  tipo TEXT NOT NULL,
  nivel TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_resellers_cpf ON resellers(cpf);
CREATE INDEX IF NOT EXISTS idx_resellers_nome ON resellers(nome);

-- Categorias de Produtos
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT UNIQUE NOT NULL,
  etiqueta TEXT,
  etiqueta_customizada TEXT,
  produtos_vinculados INTEGER DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_categories_nome ON categories(nome);

-- Fila de Impressão
CREATE TABLE IF NOT EXISTS print_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product JSONB NOT NULL,
  quantity INTEGER NOT NULL,
  parcelas INTEGER NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_print_queue_created ON print_queue(created_at DESC);

-- =====================================================
-- 4. BILLING TABLE (Faturamento - Upload de Arquivos)
-- =====================================================

-- Arquivos (Recibos, Notas Fiscais, etc)
CREATE TABLE IF NOT EXISTS files (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  file_path TEXT NOT NULL,
  file_type TEXT,
  file_size BIGINT,
  upload_date TIMESTAMPTZ DEFAULT NOW(),
  category TEXT,
  tenant_id TEXT,
  client_id TEXT,
  metadata JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS idx_files_client ON files(client_id);
CREATE INDEX IF NOT EXISTS idx_files_category ON files(category);
CREATE INDEX IF NOT EXISTS idx_files_upload_date ON files(upload_date DESC);

-- =====================================================
-- 5. DASHBOARD TABLE (Legacy - Compatibilidade)
-- =====================================================

-- Dashboard Completo V5 (Mantido para compatibilidade)
CREATE TABLE IF NOT EXISTS dashboard_completo_v5_base (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT,
  email TEXT,
  telefone TEXT,
  status TEXT,
  ultimo_contato TIMESTAMPTZ,
  valor_total NUMERIC(10,2),
  tags TEXT[],
  observacoes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_dashboard_nome ON dashboard_completo_v5_base(nome);
CREATE INDEX IF NOT EXISTS idx_dashboard_ultimo_contato ON dashboard_completo_v5_base(ultimo_contato DESC);
CREATE INDEX IF NOT EXISTS idx_dashboard_status ON dashboard_completo_v5_base(status);

-- =====================================================
-- 6. ROW LEVEL SECURITY (RLS) - OPCIONAL MAS RECOMENDADO
-- =====================================================
-- Descomente as linhas abaixo se quiser habilitar RLS
-- para maior segurança multi-tenant

/*
-- Habilitar RLS em todas as tabelas
ALTER TABLE workspace_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_databases ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_boards ENABLE ROW LEVEL SECURITY;
ALTER TABLE forms ENABLE ROW LEVEL SECURITY;
ALTER TABLE form_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE completion_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE form_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE resellers ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE print_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE files ENABLE ROW LEVEL SECURITY;
ALTER TABLE dashboard_completo_v5_base ENABLE ROW LEVEL SECURITY;

-- Exemplo de política RLS (ajuste conforme necessário)
-- Permite acesso completo usando a anon key (modo desenvolvimento)
CREATE POLICY "Allow anon access" ON workspace_pages FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON workspace_databases FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON workspace_boards FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON forms FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON form_submissions FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON completion_pages FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON form_templates FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON products FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON suppliers FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON resellers FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON categories FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON print_queue FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON files FOR ALL USING (true);
CREATE POLICY "Allow anon access" ON dashboard_completo_v5_base FOR ALL USING (true);
*/

-- =====================================================
-- 7. FUNÇÕES ÚTEIS
-- =====================================================

-- Função para atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers para atualizar updated_at
CREATE TRIGGER update_forms_updated_at BEFORE UPDATE ON forms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_completion_pages_updated_at BEFORE UPDATE ON completion_pages
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_form_templates_updated_at BEFORE UPDATE ON form_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_dashboard_updated_at BEFORE UPDATE ON dashboard_completo_v5_base
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- FINALIZAÇÃO
-- =====================================================

-- Verificar se todas as tabelas foram criadas
DO $$
DECLARE
  table_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO table_count
  FROM information_schema.tables
  WHERE table_schema = 'public'
  AND table_name IN (
    'workspace_pages', 'workspace_databases', 'workspace_boards',
    'forms', 'form_submissions', 'completion_pages', 'form_templates',
    'products', 'suppliers', 'resellers', 'categories', 'print_queue',
    'files',
    'dashboard_completo_v5_base'
  );
  
  RAISE NOTICE '✅ Schema criado com sucesso! % tabelas encontradas.', table_count;
END $$;

-- =====================================================
-- RESUMO DAS TABELAS CRIADAS
-- =====================================================
/*
TOTAL: 14 tabelas

WORKSPACE (3):
  - workspace_pages
  - workspace_databases
  - workspace_boards

FORMULÁRIOS (4): ⭐ ATUALIZADO COM TODAS AS PERSONALIZAÇÕES
  - forms (com design_config, score_tiers, welcome pages, etc)
  - form_submissions (com answers, scores, dados de contato)
  - completion_pages (páginas de conclusão personalizadas)
  - form_templates (templates reutilizáveis)

PRODUTO (5):
  - products
  - suppliers
  - resellers
  - categories
  - print_queue

FATURAMENTO (1):
  - files

DASHBOARD (1):
  - dashboard_completo_v5_base

PRÓXIMOS PASSOS:
1. Execute este arquivo completo no SQL Editor do Supabase
2. Verifique se as 14 tabelas foram criadas no Table Editor
3. Configure as credenciais na aplicação (/configuracoes)
4. Teste a conexão usando o botão "Testar Conexão"
5. Crie um formulário e personalize cores/designs
6. Verifique que tudo está sendo salvo no Supabase!

PERSONALIZ AÇÕES SUPORTADAS:
✅ Cores customizadas (primary, secondary, background, text)
✅ Tipografia personalizada (fonte, tamanhos)
✅ Welcome pages com título e mensagem
✅ Sistema de pontuação com score tiers
✅ Páginas de conclusão totalmente personalizadas
✅ Templates reutilizáveis
✅ Tags e status de formulários
✅ Slugs personalizados

DOCUMENTAÇÃO COMPLETA:
Consulte o arquivo SUPABASE_TABLES_MAPPING.md para detalhes
sobre campos, endpoints e uso de cada tabela.
*/
