# 05 - Boas praticas para projetos com "time de skills"

## Modelo mental
Orquestrador (planeja e delega), especialistas (skills/subagentes estreitos) e verificadores (revisao independente).

```
Humano (requisito)
  Orquestrador (Opus/Fable ou Fusion lead)
    org-discovery (Haiku) -> inventario JSON
    apex-author / lwc-author (Sonnet)
    apex-test-generator (Sonnet)
    docs (Sonnet)
    Verificadores: security-review (Opus, read-only), deploy-validate
```

## Estrutura de repositorio
```
projeto/
  CLAUDE.md          # convencoes da org, comandos, o que NAO fazer
  AGENTS.md          # equivalente para Devin (pode apontar para CLAUDE.md)
  .claude/skills/<skill>/SKILL.md
  .claude/agents/<subagente>.md
  docs/adr/
  scripts/
  force-app/
```
Mantenha o CLAUDE.md curto; procedimentos vao em skills.

## Boas praticas de concepcao
1. Comece pelo problema: 3-5 fluxos reais e meca o tempo atual.
2. Uma skill, uma responsabilidade, uma saida bem definida.
3. Passe artefatos (arquivos), nao conversa; subagentes nao veem o historico.
4. Minimo privilegio: tools explicitas; revisores so leitura; deploy so com humano.
5. Modelo certo por papel: raciocinio caro no orquestrador e revisor; volume em Haiku/Sonnet (Devin: Fusion ou SWE-2.1).
6. Paralelismo so para tarefas independentes; serialize as que compartilham arquivos (branches/worktrees).
7. Portoes de qualidade entre fases (descoberta, implementacao, testes, revisao, PR).
8. Claude Code: iteracao interativa e local. Devin: tarefas assincronas em lote que viram PR. Compartilhe skills e scripts do repositorio.
9. Versione skills como codigo: PR, revisao, changelog, evals no CI.
10. Observabilidade de custo: tokens/ACUs por skill; revise mensalmente.
11. Compliance (setor financeiro): sem dados reais, aprovacao de MCPs/ferramentas externas, allowlist de modelos, logs de auditoria.
12. Anti-padroes: skill faz-tudo, descricoes vagas, CLAUDE.md gigante, orquestrador que revisa o proprio trabalho, deploy automatico sem gate, nenhum eval.

## Roteiro de implantacao

| Semana | Entrega |
|---|---|
| 1 | CLAUDE.md/AGENTS.md, org-discovery, 1 skill de documentacao, script de validacao |
| 2 | apex-author + apex-test-generator com Code Analyzer e dry-run |
| 3 | security-review e pr-reviewer (read-only); evals iniciais |
| 4 | Mesmo conjunto no Devin; bake-off de modelos; metricas de custo |
| 5+ | Skills avancadas (migracao, OmniStudio), orquestracao paralela |
