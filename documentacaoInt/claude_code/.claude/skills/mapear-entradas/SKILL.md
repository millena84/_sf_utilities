---
name: mapear-entradas
description: Mapeia integrações de entrada (sistema externo → Salesforce) a partir das classes expostas e das aplicações conectadas, e cria as fichas iniciais. Use no passo 01E-mapa-entradas do pipeline.
---

# Mapa de integrações de entrada

Leia antes: `CLAUDE.md`, `config.json`, `_projeto/kb_org/padroes_da_org.md`, e na base `_projeto/base_de_conhecimento/in-sync.md`, `in-async.md`, `diagnostico.md`, `limites_da_fonte.md`.

Scripts em `<ORG>/tools/cruzamentos/01E/`. Saídas em `<ORG>/cruzamentos/01E_mapa_entradas/`.

## Pontos de entrada
- Classes `@RestResource` (com `urlMapping` e métodos `@HttpGet/Post/Put/Patch/Delete`), métodos `webservice`, `Messaging.InboundEmailHandler` (e `EmailServicesFunction`), Sites/Experience com classe exposta a perfil guest.
- Platform Events assinados por triggers/Flows que são publicados de fora (sem `EventBus.publish` na org) — indício de entrada por evento.
- `INBOUND_PRESUMIDO`: campos External ID em objetos com prefixo de sigla, sem classe exposta (entrada pela API padrão) — registrar como indício, não como fato.

## Para cada ponto
1. **Sigla:** prefixo da classe; se não houver, prefixo dos objetos que ela grava.
2. **O que faz:** objetos e campos lidos/gravados, classes chamadas (até 3 níveis), eventos publicados.
3. **Quem entra:** Connected App / External Client App (OAuth, escopos, política — o que estiver no XML), Permission Sets/Profiles que dão acesso à classe (`classAccesses`) e usuário de integração, se identificável. O que o repositório não mostra (usuário atribuído, política efetiva) → DANGER com o que verificar na org (`limites_da_fonte.md`).

## Saídas
| Arquivo | Colunas |
|---|---|
| `pontos_entrada.csv` | `id_candidata,sigla,componente_id,tipo(rest\|soap\|email\|evento\|presumido),recurso,metodos,objetos_gravados,evidencia` |
| `acesso_entrada.csv` | `id_candidata,tipo(connected_app\|external_client_app\|permission_set\|profile),nome,detalhe,evidencia` |
| `resumo.md` | por sigla: pontos de entrada, quem entra, pendências |

Fichas iniciais em `<ORG>/fichas/<SIGLA>/integracoes/<SIGLA>-INTnn.json` (numeração continua a do mapa de saída), só com `meta`, `cadeia` (`entrada` = recurso/método exposto) e `evidencias`.

## Autochecagem
`python3 scripts/check_evidencias.py <CAMINHO_ORG> <cada CSV>`; toda classe `@RestResource`/`webservice` não-teste da org está em `pontos_entrada.csv`; nenhum segredo. Escreva `validacao_propria.md` e registre padrões em `padroes_da_org.md`.
