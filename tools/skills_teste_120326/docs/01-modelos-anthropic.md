# 01 - Modelos Anthropic: para que e como usar

Fonte: docs da Anthropic (platform.claude.com/docs/en/models/overview), consultada em 03/12/2026. Reconfira IDs e precos antes de fixar.

## Linha atual (familia 5.5)

| Modelo | API ID | Posicionamento | Contexto / saida | Preco (in/out por MTok) |
|---|---|---|---|---|
| Claude Fable 5.2 | claude-fable-5-2 | Raciocinio exigente e tarefas agenticas de longo horizonte | n/d | n/d (confirmar na doc) |
| Claude Opus 5.5 | claude-opus-5-5 | Padrao recomendado pela Anthropic; codificacao agentica longa | 1M / 128K | $4 / $20 |
| Claude Sonnet 5.5 | claude-sonnet-5-5 | Melhor equilibrio velocidade x inteligencia | 1M / 128K | $2 / $10 |
| Claude Haiku 5.5 | claude-haiku-5-5 | Alto volume e baixa latencia: classificacao, extracao, subagentes | 1M / 128K | a partir de $0,10 / $0,50 |

Anteriores ainda disponiveis: Opus 5, 4.8, 4.7, 4.6 ($5/$25), Opus 4.1 ($15/$75), Sonnet 5 ($2/$10), Haiku 4.5 ($1/$5). Prefira a geracao mais recente.

## Mapa de uso para projetos Salesforce

| Tarefa | Modelo sugerido | Esforco |
|---|---|---|
| Analise de org inteira, migracao de arquitetura, refatoracao multiarquivo | Opus 5.5 (Fable 5.2 se falhar nos evals) | Alto |
| Gerar/ajustar Apex, triggers, LWC, testes | Sonnet 5.5 | Medio |
| Documentacao a partir de metadados | Sonnet 5.5 | Baixo/Medio |
| Varrer metadados, dependencias, classificar, extrair | Haiku 5.5 | n/a |
| Revisao final / seguranca (FLS, sharing, SOQL injection) | Opus 5.5 | Alto |

## Como usar com eficiencia
1. Comece no Sonnet e escale por evidencia (evals).
2. Haiku em subagentes de trabalho simples.
3. Ajuste o esforco (adaptive thinking) antes de trocar de modelo.
4. Use prompt caching para contexto estavel (guia de estilo, esquema de objetos).
5. Nao despeje a org inteira no contexto; filtre os metadados relevantes.
6. Fixe IDs de modelo em CI/automacao; aliases so em uso interativo.

## Configuracao no Claude Code
- Interativo: /model.
- Por skill: campo model no frontmatter do SKILL.md.
- Por subagente: campo model em .claude/agents/<nome>.md (haiku, sonnet, opus, inherit).
