# Mapa: campo da ficha → seção do documento → cruzamento que preenche

A ficha (`<ORG>/fichas/<SIGLA>/integracoes/<ID>.json`; dados da sigla em `<ORG>/fichas/<SIGLA>/_sigla.json`) é a **única fonte** dos documentos. O script `scripts/render_doc.py` monta os documentos a partir dela; ninguém edita o Markdown final à mão.

## Documento por integração (esqueleto 02)

| Campo da ficha | Seção | Tipo de conteúdo | Cruzamento |
|---|---|---|---|
| `meta.*` | Título, bloco de cabeçalho | dados | 01 / 01E |
| `cadeia` | (usado no inventário da sigla) | dados | 01 / 01E |
| `cartao` | 0. Cartão | dados + 1 frase de objetivo | 02 |
| `passos` | Visão geral por passo | tabela | 02 |
| `ciclo_vida` | 2. Ciclo de vida | tabela (fase, o que acontece, quem atua) | 02 |
| `caminho` | 3.1 Caminho da integração | diagrama + explicação | 02 |
| `objetos`, `objetos_workflow` | 1. Objetos do workflow (e 2. Modelo de dados da sigla) | tabela + texto interpretado | 03 |
| `componentes.apex` | 6.1 Triggers e Apex | tabela (papel por evidência) | 04 |
| `componentes.ui` / `ui_motivo_ausencia` | 6.2 LWC, Aura e páginas | tabela ou frase | 08 |
| `componentes.cmdt` / `cmdt_motivo_ausencia` | 6.3 Custom Metadata | tabela ou frase | 05 |
| `configuracoes` | 7. Configurações (e 3. da sigla) | 6 blocos SUCCESS/ABSTRACT/DANGER | 05 |
| `acessos` | 4. Acesso (sigla) | tabela | 06 |
| `flows` / `flows_motivo_ausencia` | 4.1… Flows | blocos + tabela | 07 |
| `sucesso_falha`, `retry` | 4.n Sucesso/falha · Retry | texto interpretado + tabela | 07 |
| `ordem_limites` | 5. Ordem, limites e reprocessamento | texto interpretado | 09 |
| `relacionadas` | 8. Integrações relacionadas | tabela (só links) | 10 |
| `pendencias_org`, `observacoes` | 6.1 / 6.2 (sigla) | lista | todos |
| `evidencias` | Anexo A | tabela | todos |

## Regras de preenchimento
- Campo **ausente** na ficha → a seção sai como "pendente". Lista **vazia** (`[]`) com o campo `*_motivo_ausencia` → a seção sai com a frase explicando por que não se aplica.
- Todo item tem evidência em `evidencias` (ref) ou na própria linha.
- `meta.status_secoes.<campo>`: `pendente` → `produzido` (cruzamento) → `validado` (skill validar-cruzamento) ou `a_corrigir`.
- Configurações: os 6 tipos, sempre — `Connected App / External ClientApp`, `Certificado`, `Remote Site Settings`, `Endpoints`, `Named Credential`, `External Credential` — cada um com `marcacao` (SUCCESS | ABSTRACT | DANGER), `titulo`, `linhas` e, se útil, `explicacao`.
