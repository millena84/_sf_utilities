# Estrutura para Claude Code — documentação de integrações

Esta pasta é um **molde da pasta de trabalho** (`docs_v2`). Copie o conteúdo para dentro de `docs_v2`, ao lado do que já existe lá (`_projeto/base_de_conhecimento/`, `_projeto/templates/`, `_entradas/`, `config.json`).

## O que copiar e para onde

| Arquivo (nesta pasta) | Destino em `docs_v2/` |
|---|---|
| `CLAUDE.md` | `docs_v2/CLAUDE.md` |
| `.claude/settings.json` | `docs_v2/.claude/settings.json` (troque `TROQUE_PELO_CAMINHO_ORG` pelo caminho da org, nas 3 linhas) |
| `.claude/agents/validador.md` | `docs_v2/.claude/agents/validador.md` |
| `.claude/skills/<nome>/SKILL.md` (7 skills) e `.claude/skills/cruzar/catalogo.md` | `docs_v2/.claude/skills/<nome>/` |
| `scripts/render_doc.py`, `check_evidencias.py`, `estado.py` | `docs_v2/scripts/` |
| `estado/pipeline.exemplo.json` | `docs_v2/estado/` |
| `_projeto/ficha/*` | `docs_v2/_projeto/ficha/` |
| `_projeto/kb_org/padroes_da_org.md` | `docs_v2/_projeto/kb_org/` |

No `config.json`, confira as chaves `ORG`, `CAMINHO_ORG`, `ALIAS_REPO`, `DATA_REFERENCIA` e acrescente `PERMISSION_SET_PARTIDA`.

## Como usar
1. Abra o terminal **em `docs_v2`** e rode `claude`.
2. Peça: **"continue a documentação"** (ou `/pipeline`). A skill `pipeline` mostra o próximo passo, executa, manda o subagente `validador` conferir e atualiza o estado.
3. Você só decide o que o validador marcar como divergente.

Comandos úteis (no terminal, dentro de `docs_v2`):
- `python3 scripts/estado.py mostrar` — onde está cada passo;
- `python3 scripts/estado.py proximo` — o que vem agora.

## Peças

| Peça | Arquivo | Papel |
|---|---|---|
| Diretriz | `CLAUDE.md` | Regras de uma página que o Claude Code lê sempre |
| Permissões | `.claude/settings.json` | Dá acesso de leitura à org, bloqueia `sf`/`sfdx` e qualquer escrita na org |
| Pipeline | skill `pipeline` + `scripts/estado.py` | Sabe qual é o próximo passo e o ciclo produzir → validar → corrigir |
| Produção | skills `mapear-objetos`, `mapear-entradas`, `cruzar` (+ `catalogo.md`) | Leem o código e preenchem as fichas |
| Ficha | `_projeto/ficha/` | Fonte única dos documentos; o mapa diz qual cruzamento preenche cada seção |
| Documento | skill `montar-documento` + `scripts/render_doc.py` | Gera os documentos a partir das fichas; seção sem dado sai "pendente" |
| Validação | subagente `validador` + skills `validar-cruzamento`, `validar-documento` + `scripts/check_evidencias.py` | Outro agente confere no código, aponta incorretos e o que faltou |
| Base geral | `_projeto/base_de_conhecimento/` (já existe) | Desenhos, regras de ligação, limites |
| Base da org | `_projeto/kb_org/padroes_da_org.md` | Padrões descobertos, cresce a cada passo |

## Ordem do pipeline
`00-preparacao` → `01-mapa-objetos` (saída) → `01E-mapa-entradas` (entrada) → para cada sigla: `02-gatilhos` → `03-objetos` → `04-classes` → `05-configuracoes` → `06-acesso` → `07-flows-erros` → `08-ui` → `09-ordem-limites` → `10-relacionadas` → `doc`. Cada passo tem sua validação; o documento é atualizado depois de cada passo validado.
