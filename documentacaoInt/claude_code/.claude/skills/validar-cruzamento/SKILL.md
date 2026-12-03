---
name: validar-cruzamento
description: Valida, contra o código da org, o resultado de um passo do pipeline (mapa de objetos, mapa de entradas ou cruzamento 02–10). Deve ser executada pelo subagente validador, sem acesso ao raciocínio de quem produziu. Use nos passos :validacao do pipeline ou quando a usuária pedir para conferir um cruzamento.
---

# Validar um cruzamento

Entrada: a pasta de saída do passo (ex.: `<ORG>/cruzamentos/03_objetos/`) e as fichas da sigla.

## 1. Conferência mecânica
`python3 scripts/check_evidencias.py <CAMINHO_ORG> <cada CSV do passo>`. Toda evidência diferente de `ok` vira item `incorreto` (ou `nao_verificavel`, se o arquivo estiver fora do repositório).

## 2. Conferência semântica (linha a linha)
Para cada linha da tabela do passo: abra a evidência e pergunte "a linha do código sustenta **exatamente** o que a linha da tabela afirma?". Exemplos de `incorreto`: a classe não faz callout; o objeto é lido, não gravado; a marcação é SUCCESS, mas o componente não é referenciado; o papel atribuído à classe não corresponde ao que ela faz.
Em tabelas grandes (mais de 60 linhas), confira **todas** as linhas de configurações, gatilhos e marcações, e uma amostra estratificada de 40 das demais, dizendo isso no relatório.

## 3. Busca do que faltou
Procure no código, **por conta própria**, o que o passo deveria ter encontrado. Exemplos:
- mapa de objetos: triggers/Flows sobre os objetos de partida que não aparecem; classes com callout ligadas a eles que ficaram de fora;
- configurações: Named Credentials/Custom Metadata usados pelas classes da integração e não citados;
- classes: classes do caminho sem papel;
- entradas: `@RestResource`/`webservice` não listados.

## 4. Fichas
Confira se os campos da ficha preenchidos pelo passo batem com a tabela e se o texto passa no teste anti-genérico.

## Relatório
`<pasta do passo>/validacao_<SIGLA ou geral>.md`:
- linha 1: `Resultado: SEM DIVERGÊNCIAS` ou `Resultado: COM DIVERGÊNCIAS (n incorretos, n faltando)`;
- tabela `| item | classificação (confirmado/incorreto/faltando/nao_verificavel) | evidência | motivo |`, com os confirmados resumidos em contagem e **todos** os demais listados;
- "Para a revisora": no máximo 5 pontos que só uma pessoa pode decidir.
Não altere fichas nem tabelas: quem corrige é o passo, no modo `corrigir`.
