---
name: cruzar
description: Executa um cruzamento do catálogo (02 a 10) para todas as integrações de uma sigla, lendo o código da org e preenchendo os campos correspondentes das fichas. Use nos passos NN-<cruzamento>:<SIGLA> do pipeline.
---

# Executar um cruzamento

Entrada: número do cruzamento e sigla (vêm da chave do passo, ex.: `03-objetos:FNN`).

1. Leia `CLAUDE.md`, `config.json`, `_projeto/kb_org/padroes_da_org.md`, `_projeto/ficha/mapa_ficha_secoes.md` e o cruzamento em [catalogo.md](catalogo.md).
2. Para **cada ficha** em `<ORG>/fichas/<SIGLA>/integracoes/`:
   - leia o que a ficha já tem (não refaça o que está `validado`);
   - **leia o código** dos componentes envolvidos e responda à pergunta do cruzamento;
   - preencha **só os campos** que o cruzamento indica, com evidência em cada item (no próprio item ou em `evidencias`, com `ref`);
   - marque `meta.status_secoes.<campo> = "produzido"`.
3. Salve também a tabela do cruzamento em `<ORG>/cruzamentos/NN_<nome>/<SIGLA>.csv` (é o que o validador confere linha a linha).
4. Rode `python3 scripts/check_evidencias.py <CAMINHO_ORG> <ORG>/cruzamentos/NN_<nome>/<SIGLA>.csv` e corrija o que der erro.
5. Registre padrões novos em `padroes_da_org.md`, decisões em `decisions.md`, dúvidas em `questions.md`.

Em modo **corrigir** (pipeline): leia o relatório de validação do passo e trate cada `incorreto` e `faltando` como correção obrigatória; diga no fim como cada um foi resolvido.

## Regras de escrita nos campos de texto
- Textos explicativos (ex.: `objetos_workflow`, `sucesso_falha`, `ordem_limites`) vêm da **leitura do código**: diga o que acontece, com nomes de componentes, objetos e sistema, em frases curtas.
- Teste anti-genérico: se o texto servir para outra integração, reescreva.
- Seção que não se aplica: lista vazia `[]` **e** o campo `*_motivo_ausencia` com uma frase técnica (ex.: "não usa Flows: o disparo é feito pela trigger X").
