# Cruzamento 01 — Mapa de integrações (saída) a partir dos objetos de um Permission Set

> Primeiro cruzamento do caminho por objetos. Trata integrações de **saída** (Salesforce → sistema externo) e por evento.
> Integrações de **entrada** têm cruzamento próprio (a partir de `@RestResource`/`webservice` e Connected Apps/External Client Apps).

## Antes de começar
Leia o `config.json` na raiz da pasta de trabalho. Regras inegociáveis:
- **Somente leitura** em `<CAMINHO_ORG> [busque no arquivo config.json]`. Proibido usar `sf`/`sfdx` CLI ou conectar a qualquer org.
- Toda linha de saída tem evidência `caminho/relativo:linha`. Sem evidência, não afirme: registre como `[INFERIDO]` com o motivo.
- Nunca copie senhas, tokens, chaves ou conteúdo de certificado. Endpoints: só o nome do componente/registro e o **domínio**.
- Processamento por scripts reexecutáveis em `<DIR_TRABALHO> [busque no arquivo config.json]/<ORG>/tools/cruzamentos/01/`. Se existirem, **reaproveite como apoio** `fase0/inventory.csv`, `fase1/integration_points.csv` e `fase2/edges.csv`, mas confira cada ligação no código.

## Parâmetros
- ORG: `<ORG> [busque no arquivo config.json]`
- CAMINHO_ORG: `<CAMINHO_ORG> [busque no arquivo config.json]`
- DIR_TRABALHO: `<DIR_TRABALHO> [busque no arquivo config.json]`
- PERMISSION_SET_PARTIDA: `<PERMISSION_SET_PARTIDA> [busque no arquivo config.json]` (nome de API do Permission Set)

## Etapas

### 1. Objetos de partida
- Leia o Permission Set e use **somente** os blocos `objectPermissions` com alguma permissão verdadeira (`allowRead`, `allowCreate`, `allowEdit`, `allowDelete`, `viewAllRecords`, `modifyAllRecords`). **Não** use `fieldPermissions`, `classAccesses` nem outros blocos.
- **Sigla = prefixo do nome do objeto** (ex.: `FNN_Carrinhos__c` → `FNN`). Objeto padrão ou sem prefixo → `sigla = sem_prefixo` (não define sigla sozinho).
- Prefixo que não aparece em nenhuma linha da coluna `sigla` do `_entradas/assuntos.csv` (se existir) → listar em `prefixos_desconhecidos.csv`.

### 2. Gatilhos sobre esses objetos
- **Triggers** cujo objeto é um objeto de partida (com os eventos: before/after insert/update/delete/undelete).
- **Flows** record-triggered cujo objeto do `<start>` é um objeto de partida (tipo, antes/depois de salvar, condição de entrada), e Flows agendados que consultam esses objetos.

### 3. Classes
Inclua, registrando **como chegou** cada uma:
- `gatilho`: classes chamadas pelas triggers (handlers) e pelos Flows (`actionCalls` do tipo apex), seguindo as chamadas até 3 níveis;
- `prefixo`: classes cujo nome começa com a sigla de algum objeto de partida;
- `generica_ligada`: classes **sem prefixo** chamadas pelas anteriores ou que fazem SOQL/DML nos objetos de partida (ex.: classe genérica de HTTP, selector, utilitário de callout).
Para cada classe: anotações e interfaces (`@future`, `Queueable`, `Batchable`, `Schedulable`, `Database.AllowsCallouts`, `@InvocableMethod`, `@AuraEnabled`) e se faz **callout** (`HttpRequest`, `Http().send`, `WebServiceCallout.invoke`, `callout:`), publica **evento** (`EventBus.publish`) ou grava em objetos de partida.

### 4. Configurações usadas pelas classes
Para cada classe que faz callout, siga a trilha do endereço até o valor (para dentro e, se o endereço chegar por parâmetro, **para trás**, até 3 níveis):
- **Named Credential** (`callout:Nome`) → arquivo da NC → domínio (formato antigo `<endpoint>`; formato novo `<namedCredentialParameters>` com `parameterType` = `Url`) e External Credential associada;
- **Custom Metadata** (`Tipo__mdt.getInstance('X')`, `getAll()`, SOQL em `__mdt`) → registro em `customMetadata/Tipo.X.md-meta.xml` → campo usado (registros por ambiente: listar todos e indicar o de produção);
- **Custom Label** (`System.Label.X`) → valor em `labels/CustomLabels.labels-meta.xml`;
- **Literal** no código → domínio;
- **Remote Site / CSP** cujo domínio coincide;
- **Certificado** referenciado pela NC (nome e vencimento);
- **Custom Setting** → valor fora do repositório: registrar como `DANGER — verificar na org`.
Named Credentials e Custom Metadata **não** alcançados por nenhuma classe vão para `configuracoes_nao_associadas.csv` (não descarte).

### 5. Interface
LWC/Aura que importam métodos (`@salesforce/apex/Classe.metodo`) das classes da etapa 3, com onde aparecem (`targets`, FlexiPages, Quick Actions).

### 6. Integrações candidatas
Cada caminho **objeto → gatilho (ou tela) → classe(s) → configuração → domínio/sistema** é uma integração candidata. Agrupe caminhos com o mesmo objeto de origem, a mesma finalidade e o mesmo destino.
- Componente ligado a objetos de **siglas diferentes** → `componentes_compartilhados.csv`, marcado em todas as siglas.
- Classes com prefixo da sigla que **não** entraram em nenhum caminho → `sobras.csv`, com o motivo provável.

## Saídas (em `<DIR_TRABALHO>/<ORG>/cruzamentos/01_mapa_por_objetos/`)

| Arquivo | Colunas |
|---|---|
| `objetos_partida.csv` | `objeto,sigla,permissoes,evidencia` |
| `componentes.csv` | `componente_id,tipo,sigla,objeto_origem,etapa(2-5),como_chegou,atributos,evidencia` |
| `integracoes_candidatas.csv` | `id_candidata,sigla,objeto_origem,gatilho,classes_em_ordem,sincronismo,configuracao,fonte_endpoint,dominio,direcao(outbound\|evento),confianca,evidencias` |
| `configuracoes.csv` | `id_candidata,tipo_config,componente_ou_registro,ambiente,dominio,trilha,evidencia` |
| `configuracoes_nao_associadas.csv` | `componente_id,tipo,dominio,observacao` |
| `componentes_compartilhados.csv` | `componente_id,tipo,siglas,integracoes,motivo` |
| `prefixos_desconhecidos.csv` | `prefixo,objetos` |
| `sobras.csv` | `componente_id,tipo,sigla,motivo_provavel` |
| `resumo.md` | Por sigla: objetos, nº de integrações candidatas, sistemas/domínios, pendências (DANGER, sobras, compartilhados) e 3 integrações descritas em 2 frases cada |

## Autochecagem (antes de entregar)
Escreva e rode `tools/cruzamentos/01/validar.py`, que confere no mínimo:
1. Todo objeto com permissão no Permission Set está em `objetos_partida.csv`, e nenhum outro objeto entrou.
2. Todo `componente_id` existe no repositório e toda evidência `arquivo:linha` existe e contém o símbolo citado.
3. Toda classe com callout tem ao menos uma linha em `configuracoes.csv` (fonte resolvida ou DANGER com motivo).
4. Toda integração candidata tem gatilho (ou tela), ao menos uma classe e destino (domínio ou DANGER).
5. Nenhum segredo nos arquivos gerados; CSVs em UTF-8 com vírgula.
6. Rodar duas vezes gera arquivos idênticos.
Entregue `validacao.md` com cada item PASSOU/FALHOU e os números. Registre decisões e dúvidas em `<ORG>/decisions.md` e `<ORG>/questions.md`.
