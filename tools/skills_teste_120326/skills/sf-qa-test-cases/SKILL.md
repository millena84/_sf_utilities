---
name: sf-qa-test-cases
description: Formata casos de teste (manuais e automatizaveis) a partir do contexto de uma historia de usuario ou bug Salesforce. Usar quando pedirem casos de teste, cenarios de QA, criterios de aceite testaveis, plano de regressao ou roteiro de reteste de bug.
allowed-tools: Read, Grep, Glob, Bash(sf:*)
model: sonnet
---

# QA: casos de teste a partir de historia ou bug

## Entradas obrigatorias
Se faltar algo, liste como "Lacuna" e siga com premissas explicitas:
- Texto da historia/bug (ID, titulo, descricao, criterios de aceite, passos de reproducao, esperado x atual).
- Componentes tocados (objetos, campos, flows, Apex, LWC, OmniScripts, perfis/permission sets).
- Ambiente e dados (sandbox, record types, volumes).

## Passos
1. Resuma em 5 linhas: objetivo, atores, pre-condicoes, regras de negocio, componentes afetados.
2. Derive cenarios: caminho feliz e cada criterio de aceite; negativos e validacoes; permissoes (FLS, CRUD, sharing, Record Type); bulk (1, 200, 201+); integracoes (payload valido/invalido, timeout, idempotencia); regressao em automacoes vizinhas. Para bug: caso de reproducao (deve falhar antes da correcao), reteste e regressao adjacente.
3. Escreva cada caso no formato abaixo.
4. Marque a automacao sugerida: Apex test, Jest, Flow test, UI ou Manual.
5. Gere matriz de rastreabilidade (criterio -> casos); todo criterio precisa de ao menos 1 caso.

## Formato do caso
```
ID: TC-<ID historia/bug>-<nn>
Titulo:
Tipo: Funcional | Negativo | Permissao | Bulk | Integracao | Regressao | Reproducao de bug
Prioridade: P1-P3
Rastreia: <criterio de aceite / passo do bug>
Pre-condicoes / Dados:
Perfil/Persona:
Passos:
 1.
Resultado esperado:
Automacao sugerida:
```

## Criterios de saida
- Matriz de rastreabilidade sem criterios descobertos.
- Dados sem PII real.
- Resultados esperados observaveis, nunca "funciona corretamente".
- Lacunas e premissas listadas no fim.

## Nao fazer
Inventar regras de negocio ausentes; depender de dados de producao; duplicar casos sem ganho de cobertura (use tabela de dados).
