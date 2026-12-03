# 02 - Modelos Devin Enterprise: para que e como usar

Fonte: docs.devin.ai (Models CLI/Desktop), precos de 09/11/2026 e atualizacoes ate 02/12/2026. Planos Enterprise novos cobram em ACUs; legados em creditos. Confirme precos e disponibilidade no seletor de modelos do seu plano.

## Modelos exclusivos da Cognition

| Modelo | Uso | Observacoes |
|---|---|---|
| SWE-2.1 | Modelo de engenharia mais recente; uso geral | Esforco Low/Medium/High/XHigh/Max (Medium padrao). Variante Ultrafast ($5 in / $25 out por MTok). Em sessoes cloud, preview ate 04/01/2027. Enterprise: $0,50/$2,50 ate 30/01/2027; depois $2/$10 |
| SWE-2 | Edicoes diretas, bugs, perguntas | Esforco Medium/High/Max. Enterprise: $0,50/$2,50 ate 31/12/2026; depois $3/$15 |
| SWE-2 Flash | Tarefas rapidas e baratas | So Desktop/CLI. $0,10 in / $0,50 out |
| SWE-1.7 / 1.6 | Geracoes anteriores | Manter por compatibilidade |
| SWE-1-mini | Sugestoes passivas do Tab | Latencia em tempo real |
| swe-grep | Recuperacao de contexto / Fast Context | Interno |
| swe-check | Quick Review | Pre-revisao de PR |

## Modelos de terceiros via Devin
Anthropic (aliases opus, sonnet; Claude Fable 5.2 em planos pagos, niveis Low a Max, Fast Mode ao dobro do preco; $8/$40 por MTok), OpenAI (alias gpt/codex), Google (Gemini) e open source (DeepSeek, Kimi, GLM).

## Fusion e roteamento
- Fusion: modelo lider de fronteira + sidekick economico; cada um cobrado a sua taxa. Recomendado pela Cognition para a maioria dos casos.
- Adaptive routing: o Devin roteia a tarefa ao modelo adequado.

## Mapa de uso para Salesforce

| Tarefa | Escolha |
|---|---|
| Refatoracao multiarquivo, arquitetura, analise de org | opus/gpt, ou Fusion com Fable lider |
| Bugs, ajustes Apex/LWC, testes, perguntas ao codigo | swe (SWE-2.1 Medium) |
| Lotes de documentacao, tarefas repetitivas | SWE-2 Flash ou SWE-2.1 Low |
| Revisao rapida antes do PR | swe-check |
| Interacao em tempo real | SWE-2.1 Ultrafast (se a latencia justificar) |

## Boas praticas
1. Teste pelo menos swe, gpt e opus na sua base e decida com dados.
2. Bake-off com 5 a 10 tarefas reais: sucesso, tempo e ACUs.
3. Admin Enterprise: allowlist de modelos e padrao em Team Settings do Devin CLI; grupos por time.
4. Pinned models (Alt+P, alternar com Alt+N); padrao em ~/.config/devin/config.json.
5. /model na sessao; ciclo de esforco com Alt+T.
6. Precos promocionais mudam em datas especificas; reavalie mensalmente.
