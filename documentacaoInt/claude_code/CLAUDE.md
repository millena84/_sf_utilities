# Documentação de integrações Salesforce — diretriz

Esta pasta é a **pasta de trabalho** (DIR_TRABALHO). O repositório da org (Flosum) fica em outra pasta e é **somente leitura**.

## Objetivo
Para cada sigla da org, produzir:
1. **um documento por integração** ("como funciona") — esqueleto `_projeto/templates/02_documento_por_integracao.md`;
2. **o inventário técnico da sigla** ("o que existe") — esqueleto `_projeto/templates/01_inventario_tecnico_sigla.md`.

## Como trabalhar
- Para saber o que fazer, use a skill **`pipeline`** (ou peça "continue a documentação"). Ela lê `estado/pipeline.json` e chama a skill do próximo passo.
- Cada passo produz dados → é **validado por outro agente** (subagente `validador`, skill `validar-cruzamento` ou `validar-documento`) → o estado é atualizado.
- A revisora só decide o que o validador marcar como divergente.

## Regras inegociáveis
1. **Evidência sempre.** Todo fato tem `caminho/relativo/arquivo:linha` (relativo a CAMINHO_ORG). Sem evidência: `[INFERIDO]` + motivo, ou não afirme.
2. **Somente leitura na org.** CAMINHO_ORG é um export local do repositório Flosum. Nunca edite nada ali. **Proibido** `sf`, `sfdx` (inclusive retrieve) ou conectar a qualquer org.
3. **A ficha é a fonte única.** Dados vão para `<ORG>/fichas/<SIGLA>/integracoes/<ID>.json` (e `<ORG>/fichas/<SIGLA>/_sigla.json`) (formato em `_projeto/ficha/`). Os documentos são gerados por `scripts/render_doc.py`. **Nunca edite o Markdown final à mão.**
4. **Marcações das configurações** (sempre os 6 tipos: Connected App/External Client App, Certificado, Remote Site, Endpoints, Named Credential, External Credential):
   - `SUCCESS` — usado, com evidência; diga por que é usado;
   - `ABSTRACT` — não usado; explique tecnicamente por que não é necessário (use a variante da base de conhecimento);
   - `DANGER` — o repositório não permite confirmar; diga o que achou, por que não dá para confirmar e o que verificar na org.
5. **Nada genérico.** Se o texto servir para qualquer integração, reescreva com fatos: sistema externo pelo nome, objeto, gatilho, o que é enviado/recebido, resultado.
6. **Segurança.** Nunca copie senhas, tokens, chaves, client secrets ou conteúdo de certificado. Endpoints: só o nome do componente/registro e o domínio.
7. **Scripts reexecutáveis** em `<ORG>/tools/`, só com Python padrão. Nada de resultado "à mão" quando um script puder gerar.
8. **Registro.** Decisões não triviais em `<ORG>/decisions.md`; dúvidas para o time em `<ORG>/questions.md`; padrões novos da org em `_projeto/kb_org/padroes_da_org.md` (com evidência).

## Onde está cada coisa
| O quê | Onde |
|---|---|
| Parâmetros (ORG, CAMINHO_ORG, PERMISSION_SET_PARTIDA, ALIAS_REPO, DATA_REFERENCIA…) | `config.json` |
| Base geral de integração (desenhos, regras L01–L47, evidências, limites, anti-padrões) | `_projeto/base_de_conhecimento/` |
| Base da org (padrões descobertos) | `_projeto/kb_org/padroes_da_org.md` |
| Esqueletos dos documentos | `_projeto/templates/` |
| Ficha: exemplos e mapa campo → seção | `_projeto/ficha/` |
| Estado do pipeline | `estado/pipeline.json` (`python3 scripts/estado.py mostrar`) |
| Resultados | `<ORG>/cruzamentos/`, `<ORG>/fichas/`, `<ORG>/docs/` |
| Base técnica já gerada (se existir) | `<ORG>/fase0/inventory.csv`, `<ORG>/fase1/integration_points.csv`, `<ORG>/fase2/edges.csv` — usar como apoio **só se tiver sido gerada a partir do snapshot atual** (mesma `DATA_REFERENCIA`); na dúvida, ignore e leia direto do código |
