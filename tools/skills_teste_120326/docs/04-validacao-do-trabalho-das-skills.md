# 04 - Boas praticas de validacao do trabalho das skills

Principio: nunca confie na autoavaliacao do modelo; use verificacao objetiva (testes, linters, saidas esperadas).

## Camadas

| Camada | O que verifica | Ferramenta (Salesforce) |
|---|---|---|
| 1. Estatica | Sintaxe, estilo, vulnerabilidades | sf code-analyzer run (PMD, ESLint), Prettier |
| 2. Compilacao/deploy | Compila e passa regras da org | sf project deploy validate --dry-run em scratch/sandbox |
| 3. Testes | Logica correta | sf apex run test, Jest para LWC |
| 4. Contrato | Saida no formato esperado | Scripts (schema JSON, Mermaid valido, secoes obrigatorias) |
| 5. Revisao por IA independente | Seguranca, padroes | Subagente revisor, de preferencia outro modelo |
| 6. Humana | Decisoes de negocio e arquitetura | Aprovacao de PR obrigatoria |

## Praticas
1. Defina "pronto" na skill com criterios verificaveis (testes verdes, cobertura minima, zero violacoes severas).
2. Scripts deterministicos > instrucoes; use hooks para bloquear conclusao se falhar.
3. Separe quem faz de quem revisa (subagente/context: fork, ferramentas so de leitura).
4. Cobertura sem assert e falsa seguranca: valide asserts, bulk (200), negativos e perfis.
5. Evals das skills: 10-20 casos, rode a cada mudanca de skill ou modelo; teste tambem o acionamento.
6. Regressao ao trocar de modelo: compare nos mesmos evals.
7. Documentacao gerada: valide contra a org, links, diagramas e amostre manualmente.
8. Ambiente seguro: scratch/sandbox; producao so por pipeline com aprovacao.
9. Rastreabilidade: registrar comandos e resultados no PR.
10. Segredos e dados: sem dados reais; mascare PII.
11. Limite de iteracoes: apos N falhas (ex.: 3), parar e escalar.

## Checklist de PR gerado por agente
- [ ] Code Analyzer sem violacoes criticas
- [ ] Testes Apex/Jest passam; asserts revisados
- [ ] Validate (dry-run) OK na sandbox
- [ ] Revisao de seguranca (FLS/sharing)
- [ ] Docs atualizadas e conferidas contra metadados
- [ ] Aprovacao humana
