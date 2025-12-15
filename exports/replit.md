# ExecutiveAI Pro - Replit Configuration

## Overview
ExecutiveAI Pro is a full-stack Business Management SaaS Platform designed to centralize and automate key business operations. It offers an integrated suite of tools including an executive dashboard, advanced workspace features, and critical third-party integrations to streamline management and communication. Key capabilities include real-time metrics, WhatsApp Business integration, biometric authentication, Google Calendar synchronization, banking integration, PWA support with push notifications, and a professional Canva-style label designer with thermal printer support. The platform is built with a multi-tenant architecture, ensuring secure and efficient operation for multiple organizations. Its business vision is to provide a comprehensive, automated solution for modern businesses, enhancing efficiency and market competitiveness.

## User Preferences
Language preference: Portuguese (Brazilian) for UI messages and console logs

## System Architecture
The application features a full-stack architecture with a clear separation between frontend and backend, built for multi-tenancy and high isolation.

### UI/UX Decisions
-   **Frontend Frameworks:** React 18 with TypeScript and Vite.
-   **Styling:** Tailwind CSS, Radix UI, and Shadcn/ui for a modern, responsive, and professional user interface.
-   **User Experience:** Supports PWA installation, push notifications, and biometric authentication. UI adapts for mobile and desktop.
-   **Label Designer:** A Canva-style interface using Fabric.js for creating labels with text, images, barcodes, and QR codes. Supports multiple label sizes, templates, PDF generation, and universal browser-based printing.

### Technical Implementations
-   **Backend Framework:** Express.js with TypeScript.
-   **Database:** Supabase PostgreSQL, managed with Drizzle ORM.
-   **Authentication:** JWT and session-based, designed for multi-tenant isolation.
-   **Multi-Tenant Isolation:** Complete data and configuration separation between tenants with explicit `tenantId` filtering.
-   **Form System:** Multi-page wizard for public forms with page-level validation and progress tracking. Supports professional slug-based URLs (e.g., `/minha-empresa/form/cadastro-clientes`) with automatic slug generation and backward compatibility for UUID-based URLs.
-   **CPF Compliance Consultant System:** Utilizes a dual Supabase setup for workspace data and a global, multi-tenant CPF compliance cache, with intelligent cache reuse for BigDataCorp API, LGPD-compliant encryption, and automatic cost tracking. Includes PDF download functionality for compliance reports with secure tenant isolation.
-   **CPF Compliance → WhatsApp Label Sync:** Automatic polling system monitors CPF compliance status changes in Supabase Master and updates WhatsApp lead labels (e.g., "CPF aprovado", "CPF reprovado").
-   **Core Features:** Robust authentication, database connectivity, background job queues, rate limiting, and file upload support.
-   **Printing System:** 100% browser-based printing for any printer via PDFKit + bwip-js for server-side PDF generation with embedded barcodes/QR codes.
-   **Revendedora Feature Export System:** Comprehensive export configuration for the revendedora feature module, including all admin, reseller, and public pages, hooks, components, services, contexts, and layouts.

### System Design Choices
-   **Deployment Environment:** Node.js 20 on Replit.
-   **Development Workflow:** `npm run dev` for development, `npm run build` for production, `npm start` to run the production server.
-   **Database Management:** Drizzle ORM for schema synchronization (`npm run db:push`).
-   **State Management & Routing:** React Query (TanStack) for data fetching, React Router DOM for primary routes, and Wouter for sub-application routing.
-   **Configuration Storage:** Supabase credentials can be stored in the database, a local file (`data/supabase-config.json`), or environment variables, with a defined priority for retrieval.

## External Dependencies
-   **Supabase PostgreSQL:** Main database and authentication service.
-   **Evolution API:** For WhatsApp Business integration.
-   **BigDataCorp API:** For Brazilian CPF compliance and judicial process queries (optional, configurable via UI).
-   **Google Calendar API:** For synchronizing calendar events (optional, configurable via UI).
-   **Pluggy Banking:** Integrates with over 200 Brazilian banks (optional, configurable via UI).
-   **Redis (e.g., Upstash):** Recommended for caching (currently using in-memory cache, optional, configurable via UI).
-   **Sentry:** For error monitoring and reporting (optional, configurable via UI).
-   **Resend:** For email delivery services (optional, configurable via UI).
-   **Fabric.js:** Used for the Canva-style label designer.
-   **PDFKit + bwip-js:** For server-side PDF generation with barcodes/QR codes for printing.
-   **Tailwind CSS, Radix UI, Shadcn/ui:** Frontend styling and UI components.
-   **React Query (TanStack), React Router DOM, Wouter:** Frontend state management and routing.

## Recent Changes (December 2025)

### Replit Environment Setup (December 5, 2025 - Fresh GitHub Import)
-   **Status:** ✅ Successfully configured for Replit environment
-   **Node.js Version:** Installed and active (nodejs-20)
-   **Dependencies:** All 996 npm packages installed successfully
-   **Environment Variables:** 
    - JWT_SECRET: ✅ Configured in Replit Secrets (required)
    - SESSION_SECRET: ✅ Auto-configured by Replit
    - DATABASE_URL: ✅ Auto-configured by Replit PostgreSQL
    - REACT_APP_SUPABASE_URL: ✅ Configured - Connected to external Supabase
    - REACT_APP_SUPABASE_ANON_KEY: ✅ Configured - Connected to external Supabase
-   **Workflow:** "Start application" running on port 5000 with Vite HMR
-   **Frontend:** ✅ React app successfully loading with Vite dev server on 0.0.0.0:5000
-   **Backend:** ✅ Express server running with Vite middleware integration on localhost:5000
-   **Database:** ✅ PostgreSQL database initialized with all tables via Drizzle
-   **Deployment:** ✅ Configured for VM deployment (npm run build → npm start)
-   **Import Status:** ✅ Complete - fully operational in Replit environment

### Database Configuration
-   **Status:** ✅ Replit PostgreSQL configured and initialized
-   **Mode:** Hybrid mode (Replit PostgreSQL + optional external Supabase)
-   **Local PostgreSQL (Replit):** All core application tables via Drizzle ORM
    - Workspace: workspace_pages, workspace_databases, workspace_boards
    - Formulários: forms, form_submissions
    - Produto: products, suppliers, resellers, categories, print_queue
    - Sistema: app_settings, supabase_config, sentry_config, whatsapp_labels
    - Background: job queues, leads pipeline
-   **External Supabase (Optional):** Can be configured via UI at /configuracoes
    - Used for multi-tenant workspace data when configured
    - Falls back to local PostgreSQL when not configured
-   **Multi-tenant:** System in development mode (open access for testing)
-   **Production:** Configure external Supabase for full multi-tenant isolation

### Supabase-Only Mode (December 5, 2025)
-   **Status:** ✅ Fully operational
-   **Purpose:** Application runs entirely on Supabase without local PostgreSQL tables
-   **Local tables NOT used:** leads, whatsapp_labels, app_settings, supabase_config, sentry_config
-   **Fallback mechanisms:**
    - LeadsPipeline: Reads directly from Supabase form_submissions + dados_cliente tables
    - LeadSyncService: Automatically detects Supabase-only mode and skips local sync
    - Supabase credentials: Falls back to SECRETS when supabase_config table doesn't exist
-   **Expected errors (can be ignored):** "relation X does not exist" for local-only tables

### Leads Pipeline / Kanban Integration (December 5, 2025)
-   **Status:** ✅ Working with Supabase-only mode + Security hardened
-   **Data sources:**
    - form_submissions: Form completions
    - dados_cliente: Clients from WhatsApp before form submission
-   **Pipeline stages:**
    - CONTATO INICIAL: New clients from dados_cliente (before form sent)
    - FORMULÁRIO ENVIADO: Form sent but not opened
    - FORMULÁRIO ABERTO: Form opened but not completed
    - FORMULÁRIO INCOMPLETO: Form started but not finished
    - FORMULÁRIO APROVADO/REPROVADO: Form completed and scored
    - CPF APROVADO/REPROVADO: CPF compliance checked
    - REUNIÃO PENDENTE/AGENDADA/REALIZADA: Meeting stages
-   **Automatic label assignment:** Clients in dados_cliente auto-assigned to "contato inicial" stage
-   **Data persistence:** All client data accumulates across stages (cpfStatus, qualificationStatus, meeting info)

### Security Improvements (December 5, 2025)
-   **SQL Injection Prevention:** All database queries use Drizzle ORM parameterized queries
-   **Multi-Tenant Isolation (Read):** All Supabase queries filter by tenant_id to prevent data leakage
-   **Multi-Tenant Isolation (Write):** All update/create endpoints require and validate tenantId format
-   **TenantId Validation:** Regex validation (`^[a-zA-Z0-9-_]+$`) on all write paths
-   **Supabase-Only Mode:** PATCH endpoints detect when local tables don't exist and update Supabase directly with tenant isolation
-   **API Endpoints Secured:**
    - `GET /api/leads-pipeline/:tenantId` - Tenant-scoped reads
    - `PATCH /api/leads-pipeline/:leadId` - Requires tenantId, applies tenant filter
    - `PATCH /api/leads-pipeline/supabase/:leadId` - Requires tenantId, validates format, tenant-scoped updates
    - `POST /api/leads-pipeline/supabase/dados-cliente` - Requires and validates tenantId for inserts

### Vite Configuration
-   **Host:** 0.0.0.0 (configured for Replit)
-   **Port:** 5000 (mapped to webview)
-   **Allowed Hosts:** all (enables Replit proxy/iframe)
-   **HMR:** Configured with Replit domain support via REPLIT_DEV_DOMAIN
-   **Status:** ✅ Working correctly with live reload

### Deployment Configuration
-   **Type:** VM (persistent server for stateful application)
-   **Build Command:** npm run build
-   **Run Command:** npm start
-   **Port:** 5000
-   **Status:** ✅ Ready for deployment

### Optional Integrations (Configurable Later)
-   **Supabase:** Not configured (optional - configure via UI at /configuracoes)
-   **Redis:** Not configured (using in-memory cache as fallback)
-   **WhatsApp/Evolution API:** Not configured (optional)
-   **Google Calendar:** Not configured (optional)
-   **Pluggy Banking:** Not configured (optional)
-   **Sentry:** Not configured (optional)
-   **Resend:** Not configured (optional)

### Slug-Based URL System for Forms (December 3, 2025)
-   **Status:** ✅ Implemented and working
-   **URLs:** Professional format like `/formulario/elena/form/cadastro-clientes`
-   **Slug Generation:** Automatic from form title with collision handling (adds numeric suffix)
-   **Backward Compatibility:** ✅ Old UUID-based URLs continue to work
-   **API Endpoints:**
    -   `GET /api/forms/public/by-slug/:companySlug/:formSlug` - Fetch form by slug
    -   `GET /api/company-slug` - Fetch company name/slug from Supabase
    -   Standard UUID endpoints still available as fallback
-   **Database Fields:** Added `slug` to `forms` and `formTenantMapping` tables

### Company Settings in Supabase (December 3, 2025)
-   **Status:** ✅ Implemented and working
-   **Table:** `company_settings` in Supabase (not local PostgreSQL)
-   **Purpose:** Store company name and slug to persist across Replit exports/imports
-   **Current Config:** Company name "Elena", slug "elena"
-   **Data Flow:**
    1. `/api/company-slug` reads from `supabase_config` table to get tenant credentials
    2. Decrypts credentials and connects to Supabase
    3. Fetches from `company_settings` table
    4. Falls back to local `app_settings` if Supabase unavailable
-   **SQL to Update Company Name in Supabase:**
    ```sql
    UPDATE company_settings SET 
      company_name = 'YourCompanyName',
      company_slug = 'yourcompanyslug',
      updated_at = NOW();
    ```

### Mobile Responsiveness Improvements (December 3, 2025)
-   **Status:** ✅ Implemented and architect-reviewed
-   **Goal:** Improve mobile experience 100% while preserving 100% desktop experience

#### BottomNav Redesign
-   Added Drawer-based "Mais" (More) menu with 5 organized sections:
    - Formulários: Form builder, view forms, completion pages
    - Ferramentas: WhatsApp, Kanban, Label Designer
    - Compliance: CPF Consultation, Query History
    - Administração: Workspace Settings, Billing, Notifications
    - Revendedora: Admin dashboard, Products, Resellers
-   4 main nav items at bottom + "Mais" button for organized access

#### SimplifiedFormWizard (Form Builder)
-   Desktop: PanelGroup horizontal with resizable panels (unchanged)
-   Mobile: Vertical stack with floating "Pré-visualizar" button
-   Preview opens in full-screen Dialog on mobile
-   Responsive heights, grids, touch targets (min-h-[44px])

#### Admin Pages (Products, Orders, Resellers)
-   Headers stack vertically on mobile
-   Tables wrapped in horizontal scroll container
-   Hidden less important columns on mobile (sm/md breakpoints)
-   Touch-friendly inputs with min-h-[44px]
-   Stats grids: 2 columns on mobile, 4 columns on desktop

#### Routes Added to MobileApp
-   `/export` - Data export page
-   `/notifications/test` - Notification testing
-   12 product admin routes (`/produto/admin/*`)

### Default Login Credentials
-   **Email:** admin@example.com
-   **Password:** Will be auto-generated on first startup (check server logs)
-   **Note:** Change these in production via environment variables or Replit Secrets

### Data Export System (December 6, 2025)
-   **Status:** ✅ Fully operational
-   **Page:** `/export` - Exportação de Dados
-   **Features:**
    - Export 46+ database tables to JSON or Excel (.xlsx)
    - Select individual tables or export all at once
    - Includes metadata with export timestamp, record counts
    - Tables organized by category (Configurações, Workspace, Formulários, etc.)
-   **Technical Implementation:**
    - Export routes registered BEFORE requireTenant middleware in development mode
    - Uses Drizzle ORM to query PostgreSQL tables
    - XLSX library for Excel generation
-   **Supabase Connection:**
    - ✅ 12/12 Supabase tables connected via secrets
    - Workspace: 3 tables (pages, databases, boards)
    - Formulários: 2 tables (forms, form_submissions)
    - Produto: 5 tables (products, suppliers, resellers, categories, print_queue)
    - Faturamento: 1 table (files)
    - Dashboard: 1 table (dashboard_completo_v5_base)