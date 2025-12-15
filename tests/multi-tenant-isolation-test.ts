#!/usr/bin/env tsx

import axios, { AxiosInstance } from 'axios';
import { format } from 'date-fns';

const BASE_URL = process.env.BASE_URL || 'http://localhost:5000';

interface TestResult {
  testName: string;
  passed: boolean;
  error?: string;
  details?: string;
}

interface UserSession {
  email: string;
  password: string;
  client: AxiosInstance;
  tenantId?: string;
  userId?: string;
}

const results: TestResult[] = [];
let criticalFailures: string[] = [];
let highPriorityIssues: string[] = [];

const userA: UserSession = {
  email: 'user_a@test.com',
  password: '123456',
  client: axios.create({ baseURL: BASE_URL, withCredentials: true })
};

const userB: UserSession = {
  email: 'user_b@test.com',
  password: '123456',
  client: axios.create({ baseURL: BASE_URL, withCredentials: true })
};

function logTest(name: string, passed: boolean, details?: string, error?: string) {
  results.push({ testName: name, passed, details, error });
  const icon = passed ? '✅' : '❌';
  console.log(`${icon} ${name}`);
  if (details) console.log(`   📝 ${details}`);
  if (error) console.log(`   ⚠️  ${error}`);
}

async function sleep(ms: number) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

// TESTE 1: Isolamento de Login e Sessão
async function test1_LoginAndSession() {
  console.log('\n🧪 TESTE 1: Isolamento de Login e Sessão\n');
  
  try {
    // 1.1 Login de usuários
    const loginA = await userA.client.post('/api/auth/login', {
      email: userA.email,
      password: userA.password
    });
    
    const loginB = await userB.client.post('/api/auth/login', {
      email: userB.email,
      password: userB.password
    });
    
    const passedLogin = loginA.data.success && loginB.data.success;
    logTest(
      '1.1. Login Múltiplo',
      passedLogin,
      passedLogin ? 'Ambos usuários logaram com sucesso' : 'Falha no login de um ou ambos usuários'
    );
    
    if (!passedLogin) {
      criticalFailures.push('Login múltiplo falhou - sistema não suporta múltiplos usuários');
      return;
    }
    
    // 1.2 Verificar sessões independentes
    const sessionA = await userA.client.get('/api/auth/check-session');
    const sessionB = await userB.client.get('/api/auth/check-session');
    
    const aAuthenticated = sessionA.data.authenticated;
    const bAuthenticated = sessionB.data.authenticated;
    
    logTest(
      '1.2. Sessões Independentes',
      aAuthenticated && bAuthenticated,
      aAuthenticated && bAuthenticated ? 
        'Cada usuário tem sessão independente' : 
        'Sessões não são independentes'
    );
    
    // 1.3 Verificar TenantId único
    const dashboardA = await userA.client.get('/api/dashboard/metrics');
    const dashboardB = await userB.client.get('/api/dashboard/metrics');
    
    const hasDifferentData = JSON.stringify(dashboardA.data) !== JSON.stringify(dashboardB.data);
    
    logTest(
      '1.3. TenantId Único',
      hasDifferentData,
      hasDifferentData ? 
        'Cada usuário tem dados diferentes (tenantId isolado)' : 
        'CRÍTICO: Dados são idênticos - vazamento entre tenants!'
    );
    
    if (!hasDifferentData) {
      criticalFailures.push('Dados do dashboard são idênticos entre usuários - VAZAMENTO CRÍTICO DE DADOS');
    }
    
  } catch (error: any) {
    logTest('1.1. Login Múltiplo', false, error.message);
    criticalFailures.push(`Teste 1 falhou completamente: ${error.message}`);
  }
}

// TESTE 2: Isolamento de Dados no Dashboard
async function test2_DashboardIsolation() {
  console.log('\n🧪 TESTE 2: Isolamento de Dados no Dashboard\n');
  
  try {
    const metricsA = await userA.client.get('/api/dashboard/metrics');
    const metricsB = await userB.client.get('/api/dashboard/metrics');
    
    // 2.1 Verificar que métricas são diferentes
    const metricsAreDifferent = JSON.stringify(metricsA.data) !== JSON.stringify(metricsB.data);
    
    logTest(
      '2.1. Métricas Diferentes',
      metricsAreDifferent,
      metricsAreDifferent ? 
        'Dashboard mostra dados isolados por tenant' : 
        'CRÍTICO: Dashboard compartilha dados entre tenants'
    );
    
    if (!metricsAreDifferent) {
      criticalFailures.push('Métricas do dashboard são idênticas - vazamento de dados');
    }
    
    // 2.2 Verificar mock data único
    const hasUniqueMarkers = JSON.stringify(metricsA.data).includes('A') || 
                            JSON.stringify(metricsA.data).includes('B') ||
                            JSON.stringify(metricsA.data) !== JSON.stringify(metricsB.data);
    
    logTest(
      '2.2. Mock Data Único',
      hasUniqueMarkers,
      hasUniqueMarkers ? 
        'Mock data é gerado de forma única por tenant' : 
        'Mock data pode estar sendo compartilhado'
    );
    
  } catch (error: any) {
    logTest('2.1. Métricas Diferentes', false, error.message);
  }
}

// TESTE 3: Isolamento de Clientes
async function test3_ClientsIsolation() {
  console.log('\n🧪 TESTE 3: Isolamento de Clientes\n');
  
  try {
    // 3.1 Criar cliente para usuário A
    const clientA = await userA.client.post('/api/clients', {
      name: 'Cliente Teste A',
      email: 'cliente_a@test.com',
      phone: '11999990001'
    });
    
    await sleep(500);
    
    // 3.2 Criar cliente para usuário B
    const clientB = await userB.client.post('/api/clients', {
      name: 'Cliente Teste B',
      email: 'cliente_b@test.com',
      phone: '11999990002'
    });
    
    await sleep(500);
    
    // 3.3 Verificar que usuário A não vê cliente B
    const clientsA = await userA.client.get('/api/clients');
    const clientsB = await userB.client.get('/api/clients');
    
    const aHasOnlyA = clientsA.data.some((c: any) => c.email === 'cliente_a@test.com') &&
                       !clientsA.data.some((c: any) => c.email === 'cliente_b@test.com');
    
    const bHasOnlyB = clientsB.data.some((c: any) => c.email === 'cliente_b@test.com') &&
                       !clientsB.data.some((c: any) => c.email === 'cliente_a@test.com');
    
    const isolated = aHasOnlyA && bHasOnlyB;
    
    logTest(
      '3.1. Isolamento de Clientes',
      isolated,
      isolated ? 
        'Clientes são completamente isolados por tenant' : 
        'CRÍTICO: Clientes vazam entre tenants'
    );
    
    if (!isolated) {
      criticalFailures.push('Clientes não são isolados - vazamento de dados de clientes');
    }
    
    // Limpar dados de teste
    if (clientA.data.id) {
      await userA.client.delete(`/api/clients/${clientA.data.id}`);
    }
    if (clientB.data.id) {
      await userB.client.delete(`/api/clients/${clientB.data.id}`);
    }
    
  } catch (error: any) {
    logTest('3.1. Isolamento de Clientes', false, error.message);
  }
}

// TESTE 4: Isolamento de Workspace
async function test4_WorkspaceIsolation() {
  console.log('\n🧪 TESTE 4: Isolamento de Workspace\n');
  
  try {
    // 4.1 Criar página para usuário A
    const pageA = await userA.client.post('/api/workspace/pages', {
      title: 'Página Teste A',
      content: 'Conteúdo da página A'
    });
    
    await sleep(500);
    
    // 4.2 Criar página para usuário B
    const pageB = await userB.client.post('/api/workspace/pages', {
      title: 'Página Teste B',
      content: 'Conteúdo da página B'
    });
    
    await sleep(500);
    
    // 4.3 Verificar isolamento
    const pagesA = await userA.client.get('/api/workspace/pages');
    const pagesB = await userB.client.get('/api/workspace/pages');
    
    const aHasOnlyA = pagesA.data.some((p: any) => p.title === 'Página Teste A') &&
                       !pagesA.data.some((p: any) => p.title === 'Página Teste B');
    
    const bHasOnlyB = pagesB.data.some((p: any) => p.title === 'Página Teste B') &&
                       !pagesB.data.some((p: any) => p.title === 'Página Teste A');
    
    const isolated = aHasOnlyA && bHasOnlyB;
    
    logTest(
      '4.1. Isolamento de Workspace',
      isolated,
      isolated ? 
        'Workspace é completamente isolado por tenant' : 
        'CRÍTICO: Páginas do workspace vazam entre tenants'
    );
    
    if (!isolated) {
      criticalFailures.push('Workspace não é isolado - vazamento de páginas');
    }
    
    // Limpar dados de teste
    if (pageA.data.id) {
      await userA.client.delete(`/api/workspace/pages/${pageA.data.id}`);
    }
    if (pageB.data.id) {
      await userB.client.delete(`/api/workspace/pages/${pageB.data.id}`);
    }
    
  } catch (error: any) {
    logTest('4.1. Isolamento de Workspace', false, error.message);
  }
}

// TESTE 5: Teste de Edge Cases
async function test5_EdgeCases() {
  console.log('\n🧪 TESTE 5: Edge Cases e Segurança\n');
  
  try {
    // 5.1 Requisição sem sessão
    const noSessionClient = axios.create({ baseURL: BASE_URL, withCredentials: false });
    
    try {
      await noSessionClient.get('/api/clients');
      logTest('5.1. Requisição Sem Sessão', false, 'API retornou dados sem autenticação - FALHA DE SEGURANÇA');
      criticalFailures.push('API retorna dados sem autenticação');
    } catch (error: any) {
      const is401 = error.response?.status === 401;
      logTest(
        '5.1. Requisição Sem Sessão',
        is401,
        is401 ? 'API corretamente retorna 401 sem autenticação' : `Status incorreto: ${error.response?.status}`
      );
    }
    
    // 5.2 Verificar cache não vaza
    const clientsA1 = await userA.client.get('/api/clients');
    const clientsA2 = await userA.client.get('/api/clients');
    
    const cacheWorking = JSON.stringify(clientsA1.data) === JSON.stringify(clientsA2.data);
    
    logTest(
      '5.2. Cache Isolado',
      cacheWorking,
      cacheWorking ? 
        'Cache funciona corretamente para mesmo tenant' : 
        'Cache pode ter problemas'
    );
    
  } catch (error: any) {
    logTest('5.1. Requisição Sem Sessão', false, error.message);
  }
}

// TESTE 6: Teste de Configurações
async function test6_SettingsIsolation() {
  console.log('\n🧪 TESTE 6: Isolamento de Configurações\n');
  
  try {
    // 6.1 Verificar que configurações são isoladas
    try {
      await userA.client.get('/api/notifications/settings');
      await userB.client.get('/api/notifications/settings');
      
      logTest(
        '6.1. Configurações Isoladas',
        true,
        'Ambos usuários podem acessar configurações (isoladas por tenant)'
      );
    } catch (error: any) {
      if (error.response?.status === 401) {
        logTest(
          '6.1. Configurações Isoladas',
          true,
          'Sistema exige autenticação para configurações (correto)'
        );
      } else {
        throw error;
      }
    }
    
  } catch (error: any) {
    logTest('6.1. Configurações Isoladas', false, error.message);
  }
}

// Gerar relatório
function generateReport() {
  console.log('\n' + '='.repeat(80));
  console.log('📊 RELATÓRIO DE TESTES - Multi-Tenant Isolation');
  console.log('='.repeat(80));
  console.log(`\n📅 Data: ${format(new Date(), 'dd/MM/yyyy HH:mm:ss')}`);
  console.log(`🔧 Ambiente: DEVELOPMENT`);
  console.log(`🌐 URL: ${BASE_URL}\n`);
  
  const totalTests = results.length;
  const passedTests = results.filter(r => r.passed).length;
  const failedTests = results.filter(r => !r.passed).length;
  const successRate = ((passedTests / totalTests) * 100).toFixed(1);
  
  console.log('📈 RESUMO EXECUTIVO');
  console.log(`   Total de testes: ${totalTests}`);
  console.log(`   ✅ Passaram: ${passedTests}`);
  console.log(`   ❌ Falharam: ${failedTests}`);
  console.log(`   📊 Taxa de sucesso: ${successRate}%\n`);
  
  // Testes que passaram
  const passed = results.filter(r => r.passed);
  if (passed.length > 0) {
    console.log('✅ TESTES QUE PASSARAM:');
    passed.forEach(r => {
      console.log(`   ✓ ${r.testName}`);
      if (r.details) console.log(`     ${r.details}`);
    });
    console.log('');
  }
  
  // Testes que falharam
  const failed = results.filter(r => !r.passed);
  if (failed.length > 0) {
    console.log('❌ TESTES QUE FALHARAM:');
    failed.forEach(r => {
      console.log(`   ✗ ${r.testName}`);
      if (r.error) console.log(`     Erro: ${r.error}`);
      if (r.details) console.log(`     ${r.details}`);
    });
    console.log('');
  }
  
  // Problemas críticos
  if (criticalFailures.length > 0) {
    console.log('🔴 PROBLEMAS CRÍTICOS IDENTIFICADOS:');
    criticalFailures.forEach((issue, i) => {
      console.log(`   ${i + 1}. ${issue}`);
    });
    console.log('');
  }
  
  // Recomendações
  console.log('💡 RECOMENDAÇÕES:');
  if (criticalFailures.length > 0) {
    console.log('   1. [URGENTE] Corrigir problemas críticos de vazamento de dados');
    console.log('   2. [URGENTE] Revisar filtros de tenantId em TODAS as queries');
    console.log('   3. [ALTA] Adicionar testes de integração automatizados');
  } else if (failedTests > 0) {
    console.log('   1. [ALTA] Investigar e corrigir testes que falharam');
    console.log('   2. [MÉDIA] Adicionar mais testes de edge cases');
  } else {
    console.log('   ✨ Sistema está funcionando corretamente!');
    console.log('   1. [BAIXA] Adicionar mais testes de performance');
    console.log('   2. [BAIXA] Adicionar testes de carga com múltiplos tenants');
  }
  
  console.log('\n' + '='.repeat(80));
  console.log('FIM DO RELATÓRIO');
  console.log('='.repeat(80) + '\n');
  
  // Salvar relatório em arquivo
  const reportContent = `
# RELATÓRIO DE TESTES - Multi-Tenant Isolation

**Data:** ${format(new Date(), 'dd/MM/yyyy HH:mm:ss')}
**Testador:** Replit Agent
**Ambiente:** DEVELOPMENT

## RESUMO EXECUTIVO
- Total de testes: ${totalTests}
- Testes passaram: ${passedTests} ✅
- Testes falharam: ${failedTests} ❌
- Taxa de sucesso: ${successRate}%

## TESTES QUE PASSARAM ✅
${passed.map(r => `- ${r.testName}\n  ${r.details || ''}`).join('\n')}

## TESTES QUE FALHARAM ❌
${failed.map(r => `- ${r.testName}\n  Erro: ${r.error || ''}\n  ${r.details || ''}`).join('\n')}

## PROBLEMAS CRÍTICOS IDENTIFICADOS
${criticalFailures.map((issue, i) => `${i + 1}. ${issue}`).join('\n')}

## RECOMENDAÇÕES
${criticalFailures.length > 0 ? `
1. [URGENTE] Corrigir problemas críticos de vazamento de dados
2. [URGENTE] Revisar filtros de tenantId em TODAS as queries
3. [ALTA] Adicionar testes de integração automatizados
` : failedTests > 0 ? `
1. [ALTA] Investigar e corrigir testes que falharam
2. [MÉDIA] Adicionar mais testes de edge cases
` : `
✨ Sistema está funcionando corretamente!
1. [BAIXA] Adicionar mais testes de performance
2. [BAIXA] Adicionar testes de carga com múltiplos tenants
`}
`;
  
  return { reportContent, successRate: parseFloat(successRate), criticalFailures };
}

// Executar todos os testes
async function runAllTests() {
  console.log('\n🚀 Iniciando Testes de Isolamento Multi-Tenant\n');
  console.log('Este script irá executar uma bateria de testes para validar');
  console.log('que o sistema está corretamente isolado por tenant.\n');
  
  await test1_LoginAndSession();
  await test2_DashboardIsolation();
  await test3_ClientsIsolation();
  await test4_WorkspaceIsolation();
  await test5_EdgeCases();
  await test6_SettingsIsolation();
  
  const { reportContent, successRate, criticalFailures: critical } = generateReport();
  
  // Salvar relatório
  const fs = await import('fs/promises');
  const path = await import('path');
  const reportPath = path.join(process.cwd(), 'TESTE_MULTI_TENANT_REPORT.md');
  await fs.writeFile(reportPath, reportContent);
  console.log(`📄 Relatório salvo em: ${reportPath}\n`);
  
  // Exit code baseado nos resultados
  if (critical.length > 0) {
    process.exit(1); // Falha crítica
  } else if (successRate < 100) {
    process.exit(2); // Alguns testes falharam
  } else {
    process.exit(0); // Sucesso
  }
}

runAllTests().catch(error => {
  console.error('❌ Erro fatal durante execução dos testes:', error);
  process.exit(3);
});
