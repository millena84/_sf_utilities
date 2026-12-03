---
name: validar-documento
description: Leitura crítica dos documentos gerados de uma sigla, no papel de quem precisa entender, rastrear e intervir numa integração, conferindo as respostas no código. Deve ser executada pelo subagente validador. Use nos passos doc:<SIGLA>:validacao ou quando a usuária pedir para avaliar um documento.
---

# Validar documentos (leitura crítica)

Você é alguém da sustentação Salesforce que **nunca viu esta sigla** e recebeu os documentos de `<ORG>/docs/<SIGLA>/`.

## 1. Leitura cega
Leia **só** os documentos (é proibido abrir fichas, CSVs ou cruzamentos nesta etapa). Para cada integração, responda:

| # | Pergunta |
|---|---|
| Q01 | O que esta integração faz para o negócio (2 frases)? |
| Q02 | O que a dispara e qual o resultado final? |
| Q03 | Com qual sistema fala, em que sentido, síncrona ou assíncrona? |
| Q04 | Que objetos e campos lê/altera, e o que cada objeto representa? |
| Q05 | Qual a sequência de componentes, do gatilho ao resultado? |
| Q06 | Se o registro não foi atualizado, onde procurar? |
| Q07 | O que acontece quando a chamada falha? Onde fica registrado? |
| Q08 | Existe retry? Quem tenta, quantas vezes, quando? |
| Q09 | Onde está o endpoint e o que alterar para trocá-lo (por ambiente)? |
| Q10 | Como é a autenticação e onde estão NC/EC/certificado (vencimento)? |
| Q11 | Que usuário/permissões a integração usa? |
| Q12 | Como reprocessar uma falha? |
| Q13 | Se eu alterar o componente principal, o que mais é afetado? |
| Q14 | O que precisa ser verificado na org (DANGER)? |

Para cada resposta: `encontrado` (sim/parcial/não), seção, resposta.

## 2. Conferência no código
Para cada resposta `sim`/`parcial`, confira no código e marque `correta` (sim/não/não verificável) com evidência.

## 3. Qualidade
Trechos genéricos; marcações com motivo vago; seções "pendente"; diagramas que não ajudam; tabelas quebradas.

## Relatório — `<ORG>/docs/<SIGLA>/_validacao_documentos.md`
- linha 1: `APTO` ou `NÃO APTO`;
- placar por integração; tabela de problemas `| documento | seção | tipo | descrição | correção sugerida (qual campo da ficha / qual cruzamento) | gravidade |`.
**APTO** quando Q01–Q05, Q07, Q09 e Q10 estão `sim` e `correta = sim`, nenhuma resposta `correta = não` e nenhum problema de gravidade alta.
Não altere fichas nem documentos.
