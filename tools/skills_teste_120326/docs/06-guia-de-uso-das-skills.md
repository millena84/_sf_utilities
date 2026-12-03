# 06 - Guia de uso das skills (Claude Code e Devin)

## 1. Como invocar

| Plataforma | Automatico | Manual |
|---|---|---|
| Claude Code | Descreva a tarefa; a skill dispara pela description | /nome-da-skill <contexto> |
| Devin | Mencione a skill/playbook na tarefa ou configure no workspace | Peca explicitamente (confirme o local de skills no workspace) |

Skills com efeito colateral (ex.: deploy-validate) devem ter disable-model-invocation: true e rodar so manualmente.

## 2. Skills novas

### sf-investigator
- Quando: antes de refinar historia, analisar impacto, triar chamado ou bug.
- Exemplo: /sf-investigator Modo refinamento: historia ABC-123, incluir campo X em Account. Quais componentes impactam?
- Entrada: demanda/chamado, objeto, erro, perfil, ambiente.
- Saida: resumo, evidencias, hipoteses, impacto, perguntas em aberto, recomendacao.
- Cuidados: somente leitura; confira o nivel de confianca.

### sf-qa-test-cases
- Quando: historia refinada pronta para teste, ou bug corrigido que precisa de reteste e regressao.
- Exemplo: /sf-qa-test-cases Gere casos para ABC-123 usando o relatorio em out/investigacao.md
- Entrada: historia/bug com criterios de aceite, componentes, dados de teste.
- Saida: casos no formato padrao, matriz de rastreabilidade, automacao sugerida.
- Cuidados: revisar lacunas e premissas; sem dados reais.

### sf-documenter
- Quando: apos entregar funcionalidade, handover, dicionario de dados, ADR ou runbook.
- Exemplo: /sf-documenter README do componente OrderService e ERD de Order/OrderItem
- Entrada: caminho dos componentes e tipo de documento.
- Saida: arquivos em docs/ com Mermaid e secao A confirmar.
- Cuidados: valide nomes de API contra os metadados; escrita restrita a docs/.

## 3. Skills do catalogo base

| Skill | Use quando | Entrada | Saida |
|---|---|---|---|
| org-discovery | Inicio de projeto ou analise de org | Alias da org | Inventario JSON |
| apex-author | Criar/alterar Apex | Requisito e inventario | Codigo com padroes |
| apex-test-generator | Falta teste ou cobertura | Classe/trigger | Classe de teste |
| lwc-author | Criar/alterar LWC | Requisito, mockup | Componente + Jest |
| omnistudio-docs | Documentar OmniStudio | Pasta de metadados | Documento por artefato |
| data-dictionary-doc | Dicionario e ERD | Objetos | Tabelas + Mermaid |
| adr-writer | Decisao arquitetural | Contexto e alternativas | ADR |
| security-review | Antes do PR | Diff/pasta | Achados (somente leitura) |
| pr-reviewer | PR aberto | Diff | Comentarios contra guia de estilo |
| deploy-validate | Validar sem implantar | Pacote/branch | Relatorio do dry-run |
| release-notes | Fechamento de release | Commits/diff | Notas de versao |
| legacy-migration | Workflow/Process Builder/Aura | Componente legado | Plano e implementacao |

## 4. Fluxos recomendados

Historia nova: sf-investigator -> apex-author/lwc-author -> apex-test-generator -> sf-qa-test-cases -> security-review e pr-reviewer -> deploy-validate -> sf-documenter e release-notes.

Bug em producao: sf-investigator (suporte) -> correcao -> sf-qa-test-cases (reproducao, reteste, regressao) -> revisao e deploy-validate -> sf-documenter atualiza o runbook.

Documentacao legada em lote (bom para Devin): org-discovery -> data-dictionary-doc + omnistudio-docs + sf-documenter em paralelo por dominio, um PR por dominio.

## 5. Boas praticas de uso
- Passe artefatos por arquivo (out/*.json|md).
- Uma tarefa por invocacao.
- Valide com camada objetiva (Code Analyzer, testes, dry-run); ver guia 04.
- Sandbox/scratch org; producao so por pipeline com aprovacao.
- Maximo de 3 tentativas de correcao automatica; depois, escalar.
- Reavalie modelos a cada release com evals (guias 01, 02, 05).

## 6. Divisao entre ferramentas

| Cenario | Ferramenta |
|---|---|
| Iteracao interativa, exploracao, refinamento | Claude Code |
| Lotes assincronos que viram PR | Devin |
| Revisao independente | Alterne: quem implementou nao revisa |

## 7. Checklist de adocao
- [ ] Skills no repositorio (.claude/skills/) e referenciadas em CLAUDE.md/AGENTS.md
- [ ] allowed-tools revisadas por skill
- [ ] Scripts de validacao instalados
- [ ] 10-20 evals por skill critica
- [ ] Allowlist de modelos (Devin Enterprise)
- [ ] Metricas de custo e sucesso por mes
