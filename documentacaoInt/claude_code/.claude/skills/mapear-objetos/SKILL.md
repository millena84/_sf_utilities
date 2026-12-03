---
name: mapear-objetos
description: Primeiro passo da documentação. Mapeia integrações de saída (Salesforce → externo) e por evento a partir dos objetos de um Permission Set, agrupa por sigla (prefixo do objeto) e cria as fichas iniciais das integrações candidatas. Use no passo 01-mapa-objetos do pipeline.
---

# Mapa de integrações a partir dos objetos do Permission Set

Leia antes: `CLAUDE.md`, `config.json` (ORG, CAMINHO_ORG, PERMISSION_SET_PARTIDA), `_projeto/kb_org/padroes_da_org.md`, e na base `_projeto/base_de_conhecimento/regras_ligacao.md` e `diagnostico.md`. Se existirem, use como apoio `<ORG>/fase0/inventory.csv`, `<ORG>/fase1/integration_points.csv` e `<ORG>/fase2/edges.csv` (sempre conferindo no código).

Scripts em `<ORG>/tools/cruzamentos/01/`. Saídas em `<ORG>/cruzamentos/01_mapa_objetos/`.

## 1. Objetos de partida
- Do Permission Set, use **só** `objectPermissions` com alguma permissão verdadeira. **Não** use `fieldPermissions`, `classAccesses` nem outros blocos.
- Sigla = **prefixo do objeto** (`FNN_Carrinhos__c` → `FNN`). Objeto padrão/sem prefixo → `sem_prefixo` (não define sigla sozinho). Prefixo fora da coluna `sigla` de `_entradas/assuntos.csv` (se existir) → `prefixos_desconhecidos.csv`.

## 2. Gatilhos sobre os objetos
Triggers (com eventos) e Flows record-triggered (tipo, antes/depois de salvar, condição) cujo objeto é de partida; Flows agendados que consultam esses objetos.

## 3. Classes — registre "como chegou"
- `gatilho`: chamadas por triggers/handlers e Flows (`actionCalls` apex), até 3 níveis;
- `prefixo`: começam com a sigla de um objeto de partida;
- `generica_ligada`: sem prefixo, chamadas pelas anteriores ou com SOQL/DML nos objetos (ex.: classe genérica de HTTP).
Para cada uma: anotações/interfaces e se faz callout, publica evento ou grava nos objetos.

## 4. Configurações (trilha do endereço)
Para cada callout, siga o valor do endereço para dentro e, se vier por parâmetro, **para trás** (até 3 níveis): Named Credential (`<endpoint>` ou `namedCredentialParameters` com `parameterType = Url`) e External Credential; Custom Metadata (`getInstance`, `getAll`, SOQL em `__mdt` → registro em `customMetadata/`, todos os ambientes); Custom Label; literal; Remote Site/CSP pelo domínio; certificado da NC (nome, vencimento); Custom Setting → DANGER. Configurações não alcançadas → `configuracoes_nao_associadas.csv`.

## 5. Interface
LWC/Aura que importam métodos das classes da etapa 3 (`@salesforce/apex/...`), com `targets`/FlexiPages.

## 6. Integrações candidatas
Caminho **objeto → gatilho (ou tela) → classes → configuração → domínio**. Agrupe mesmo objeto, finalidade e destino. Componente ligado a siglas diferentes → `componentes_compartilhados.csv`. Classes com prefixo fora de qualquer caminho → `sobras.csv`.

## Saídas
| Arquivo | Colunas |
|---|---|
| `objetos_partida.csv` | `objeto,sigla,permissoes,evidencia` |
| `componentes.csv` | `componente_id,tipo,sigla,objeto_origem,etapa,como_chegou,atributos,evidencia` |
| `integracoes_candidatas.csv` | `id_candidata,sigla,objeto_origem,gatilho,classes_em_ordem,sincronismo,fonte_endpoint,dominio,direcao,confianca,evidencias` |
| `configuracoes.csv` | `id_candidata,tipo_config,componente_ou_registro,ambiente,dominio,trilha,evidencia` |
| `configuracoes_nao_associadas.csv`, `componentes_compartilhados.csv`, `prefixos_desconhecidos.csv`, `sobras.csv` | ver nomes |
| `resumo.md` | por sigla: objetos, nº de candidatas, domínios, pendências e 3 integrações em 2 frases cada |

**Fichas iniciais:** para cada candidata, crie `<ORG>/fichas/<SIGLA>/integracoes/<SIGLA>-INTnn.json` seguindo `_projeto/ficha/ficha_integracao.exemplo.json`, preenchendo só `meta` (id, sigla, acao, alias_curto, arquivo_doc, alias_repo, data_revisao de `config.json`, `status_secoes` todas `pendente`), `cadeia` e as `evidencias` usadas. As demais seções ficam para os cruzamentos.

## Autochecagem (antes de marcar `produzido`)
Rode `python3 scripts/check_evidencias.py <CAMINHO_ORG> <cada CSV>` e confira também:
todo objeto com permissão está em `objetos_partida.csv` (e nenhum outro); toda classe com callout tem linha em `configuracoes.csv` (fonte ou DANGER); toda candidata tem gatilho, classe e destino; nenhum segredo; rodar duas vezes gera os mesmos arquivos. Escreva `validacao_propria.md`.
Acrescente em `_projeto/kb_org/padroes_da_org.md` os padrões recorrentes descobertos (com evidência).
