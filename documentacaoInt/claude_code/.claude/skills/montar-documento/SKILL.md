---
name: montar-documento
description: Gera ou atualiza os documentos finais (por integração e inventário da sigla) a partir das fichas, com o script render_doc.py. Use depois de cada passo validado ou quando a usuária pedir para ver o documento de uma sigla.
---

# Montar documentos a partir das fichas

**Nunca escreva o Markdown final à mão.** Ele é sempre gerado a partir das fichas.

1. Para cada ficha em `<ORG>/fichas/<SIGLA>/integracoes/`:
   `python3 scripts/render_doc.py integracao <ficha> <ORG>/docs/<SIGLA>/<meta.arquivo_doc>`
2. Se não existir `<ORG>/fichas/<SIGLA>/_sigla.json`, crie a partir de `_projeto/ficha/ficha_sigla.exemplo.json` (sigla, alias_repo, data_revisao de `config.json`; `mermaid_sigla` com as integrações na ordem da jornada e os sistemas pelo nome; `observacoes`).
3. Gere o inventário da sigla:
   `python3 scripts/render_doc.py sigla <ORG>/fichas/<SIGLA>/_sigla.json <ORG>/fichas/<SIGLA>/integracoes <ORG>/docs/<SIGLA>/<SIGLA>_inventario_tecnico.md`
4. Informe quantas seções de cada documento estão `pendente`, `produzido` e `validado` (lidas de `meta.status_secoes`).

Se faltar um dado no documento, a correção é na **ficha** (pelo cruzamento correspondente), nunca no Markdown.
