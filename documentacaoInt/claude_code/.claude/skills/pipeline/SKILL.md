---
name: pipeline
description: Conduz a documentação de integrações passo a passo. Use quando a usuária pedir para continuar, ver o status, ver o próximo passo, ou disser "continue a documentação". Lê o estado, executa o próximo passo com a skill certa, manda validar com o subagente validador e atualiza o estado.
---

# Pipeline da documentação de integrações

## Ciclo de cada passo
1. Rode `python3 scripts/estado.py proximo`. A saída é `chave | ação | descrição`.
2. Conforme a **ação**:
   - `executar` ou `continuar` → rode a skill do passo (tabela abaixo) e, ao terminar, `python3 scripts/estado.py marcar <chave> produzido "<resumo de 1 linha>"`.
   - `validar` → delegue ao **subagente `validador`** a skill `validar-cruzamento` (ou `validar-documento`, para passos de documento), passando os arquivos do passo. Com o relatório:
     - sem itens `incorreto` nem `faltando` → `marcar <chave> validado`;
     - com itens → `marcar <chave> a_corrigir "<n incorretos, n faltando>"` e mostre à usuária só a lista de divergências.
   - `corrigir` → rode de novo a skill do passo, tratando o relatório de validação como **lista de correções obrigatórias**, e marque `produzido`.
3. Depois de cada passo validado, rode `montar-documento` para atualizar os documentos das integrações afetadas.
4. **Pare e reporte** à usuária: o que foi feito, números principais, divergências (se houver) e o próximo passo. Não emende vários passos sem reportar, a menos que ela peça.

## Passos e skills
| Chave | Skill |
|---|---|
| `00-preparacao` | (esta skill) conferir `config.json`, `.claude/settings.json` (CAMINHO_ORG preenchido), esqueletos em `_projeto/templates/`, base em `_projeto/base_de_conhecimento/`; criar `<ORG>/` |
| `01-mapa-objetos` | `mapear-objetos` |
| `01E-mapa-entradas` | `mapear-entradas` |
| `NN-<cruzamento>:<SIGLA>` | `cruzar` (cruzamento NN do `catalogo.md`, para todas as integrações da sigla) |
| `doc:<SIGLA>` | `montar-documento` + `validar-documento` |

**Criação de passos:** quando `01-mapa-objetos` (e `01E`) forem validados, crie os passos dos cruzamentos para cada sigla encontrada, com `python3 scripts/estado.py adicionar <chave> <descrição>`, nesta ordem: `02-gatilhos`, `03-objetos`, `04-classes`, `05-configuracoes`, `06-acesso`, `07-flows-erros`, `08-ui`, `09-ordem-limites`, `10-relacionadas`, `doc` — cada um com seu `:validacao`.

## Status
`pendente` → `em_andamento` → `produzido` → `validado` (ou `a_corrigir` → `produzido` …). `validado` conta como concluído. A revisora pode marcar `aprovado`.
