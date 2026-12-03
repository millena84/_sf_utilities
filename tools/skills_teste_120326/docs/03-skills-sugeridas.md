# 03 - Skills sugeridas para Claude Code e Devin (Salesforce)

## Anatomia
Uma skill e uma pasta com SKILL.md (frontmatter YAML + instrucoes), referencias e scripts. Formato aberto mantido pela Anthropic. O Claude Code carrega so a descricao na inicializacao e le o corpo sob demanda. Mantenha o SKILL.md abaixo de 500 linhas.

```
.claude/skills/apex-test-generator/
  SKILL.md
  references/test-patterns.md
  scripts/validate.sh
```

Campos uteis: name, description, allowed-tools, model, disable-model-invocation (efeitos colaterais), context: fork + agent (isolamento).

No Devin, o equivalente sao Skills/Playbooks e Knowledge do repositorio; reaproveite SKILL.md + scripts versionados no repo. Confirme no seu workspace o local exato.

## Catalogo

| # | Skill | O que faz | Modelo (Claude Code) | Modelo (Devin) |
|---|---|---|---|---|
| 1 | org-discovery | Retrieve de metadados e inventario JSON | Haiku 5.5 | SWE-2 Flash |
| 2 | apex-author | Apex com padroes, bulkificacao | Sonnet 5.5 | SWE-2.1 Medium |
| 3 | apex-test-generator | Testes com @TestSetup, data factory, asserts | Sonnet 5.5 | SWE-2.1 |
| 4 | lwc-author | LWC com Jest, acessibilidade, SLDS | Sonnet 5.5 | SWE-2.1 |
| 5 | omnistudio-docs | Documenta OmniScripts, IPs, DataRaptors | Sonnet 5.5 | SWE-2.1 |
| 6 | data-dictionary-doc | Dicionario de dados e ERD Mermaid | Sonnet 5.5 | SWE-2 Flash |
| 7 | adr-writer | Registros de decisao de arquitetura | Opus 5.5 | opus |
| 8 | security-review | FLS/CRUD, sharing, SOQL injection, segredos | Opus 5.5 (leitura) | opus/gpt |
| 9 | pr-reviewer | Revisao de PR contra guia de estilo | Sonnet 5.5 | swe-check + swe |
| 10 | deploy-validate | deploy validate --dry-run e testes | Sonnet 5.5 | SWE-2.1 |
| 11 | release-notes | Notas de versao | Haiku/Sonnet | SWE-2 Flash |
| 12 | legacy-migration | Workflow/Process Builder para Flow; Aura para LWC | Opus 5.5 | Fusion |
| 13 | sf-qa-test-cases | Casos de teste a partir de historia/bug | Sonnet 5.5 | SWE-2.1 |
| 14 | sf-investigator | Refinamento e suporte, somente leitura | Opus 5.5 | opus/gpt |
| 15 | sf-documenter | Documentacao Salesforce | Sonnet 5.5 | SWE-2.1 |

## Principios de design
- Muitas skills estreitas > uma gigante.
- Descricao especifica sobre quando usar; teste com 3 formulacoes.
- Restrinja ferramentas (allowed-tools); revisao nao reescreve arquivos.
- Fluxo em passos numerados com criterios de saida.
- Escreva so o que o agente nao descobre sozinho.
- Use hooks para imposicao mecanica (ex.: bloquear commit se PMD falhar).
- Comece com um SKILL.md e uma referencia; evolua depois.
