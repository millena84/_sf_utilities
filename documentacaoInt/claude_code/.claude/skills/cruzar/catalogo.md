# Catálogo de cruzamentos

Cada cruzamento: pergunta → o que ler no código → campos da ficha → colunas da tabela do cruzamento (sempre com `id_integracao` e `evidencia`).

## 02 — Gatilhos e ciclo de vida
- **Pergunta:** o que dispara a integração, em que ordem os componentes atuam e quem atua em cada fase?
- **Ler:** trigger (eventos), handler, Flow (tipo/condição), LWC/botão, Schedulable/Batch, `enqueueJob`, `@future`, `EventBus.publish`.
- **Ficha:** `cartao` (objetivo, tipo, sincronismo, dependências), `passos`, `ciclo_vida`, `caminho` (participantes na ordem; mensagens com o evento/ação como rótulo).
- **Tabela:** `ordem,passo,gatilho,componente,acao,quem_atua,sync_async,evidencia`.

## 03 — Objetos e dados
- **Pergunta:** que objetos e campos a integração lê e grava, e qual o papel de cada objeto?
- **Ler:** SOQL/DML, `recordLookups/Updates/Creates` dos Flows, mapeamentos de JSON ↔ campos, External IDs, campos de controle (status, data, id externo).
- **Ficha:** `objetos` (objeto, papel), `objetos_workflow` (texto: como ler a dinâmica — quem cria, quem atualiza, que status muda).
- **Tabela:** `objeto,campo,operacao(leitura\|gravacao),componente,finalidade,evidencia`.

## 04 — Classes e papéis
- **Pergunta:** qual o papel de cada classe e trigger **nesta** integração?
- **Ler:** anotações e interfaces; o que cada método faz. Papéis: endpoint REST/SOAP, cliente de callout, processamento assíncrono, trigger handler, consulta, mapeamento de dados, ação invocável, controller de UI, log/erro.
- **Ficha:** `componentes.apex` (camada, componente, papel — uma frase específica).
- **Tabela:** `componente,camada,papel,evidencia`.

## 05 — Configurações e marcações
- **Pergunta:** para os 6 tipos de configuração, a integração usa ou não, e por quê?
- **Ler:** trilha do endereço; Named/External Credential; certificado; Remote Site/CSP; Connected App/External Client App (só entrada); Custom Metadata e Labels; a variante da base (`desenhos.json`, `diagnostico.md`) que descreve a integração.
- **Ficha:** `configuracoes` (os 6 tipos, `marcacao` SUCCESS/ABSTRACT/DANGER, `titulo`, `linhas`, `explicacao`), `componentes.cmdt` (ou `cmdt_motivo_ausencia`), `pendencias_org` para cada DANGER.
- **Tabela:** `tipo_config,marcacao,componente,motivo,id_base,evidencia`.

## 06 — Acesso
- **Pergunta:** que Permission Sets/Profiles dão acesso aos componentes da integração e quem é o usuário de integração?
- **Ler:** `classAccesses`, `objectPermissions`, `externalCredentialPrincipalAccesses`, `customMetadataTypeAccesses` que citam componentes da ficha.
- **Ficha:** `acessos` (tipo, nome, acesso).
- **Tabela:** `tipo,nome,acesso_concedido,componente,evidencia`.

## 07 — Flows, sucesso, falha e retry
- **Pergunta:** que Flows participam, o que acontece em sucesso e em falha, e há retry?
- **Ler:** Flows do caminho; try/catch; objeto/classe de log; Schedulable/Batch de reprocessamento; status de erro gravados.
- **Ficha:** `flows` (ou `flows_motivo_ausencia`), `sucesso_falha` (texto), `retry` (explicação + regras).
- **Tabela:** `componente,situacao(sucesso\|falha\|retry),o_que_acontece,evidencia`.

## 08 — Interface
- **Pergunta:** a integração tem tela? Onde aparece e o que chama?
- **Ler:** LWC/Aura (`@salesforce/apex`), FlexiPages, Quick Actions, Flows de tela.
- **Ficha:** `componentes.ui` (ou `ui_motivo_ausencia`).
- **Tabela:** `componente,onde_aparece,apex_chamado,evidencia`.

## 09 — Ordem, limites e reprocessamento
- **Pergunta:** em que ordem as coisas acontecem, que limites da plataforma afetam e como reprocessar?
- **Ler:** sincronismo, volume (Batch scope), limites de callout/CPU (`limites_plataforma.md`), idempotência (chaves, upsert por External ID).
- **Ficha:** `ordem_limites` (texto).
- **Tabela:** `aspecto,descricao,evidencia`.

## 10 — Integrações relacionadas e compartilhados
- **Pergunta:** esta integração aciona ou é acionada por outra? Que componentes ela divide com outras?
- **Ler:** fichas da sigla e de outras siglas; componentes em comum.
- **Ficha:** `relacionadas` (só links), `observacoes`.
- **Tabela:** `integracao,relacao,componente_em_comum,evidencia`.
