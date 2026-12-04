# sfMenu — menu de atalhos para SF CLI e Flosum

Menu no terminal (Git Bash) para as tarefas do dia a dia. A configuração fica no `settings.json`, na mesma pasta do script, lido com `node` (sem instalar utilitários extras).

## Instalação
1. Coloque `sfMenu.sh` e o seu `settings.json` na mesma pasta (modelo: `settings.exemplo.json`).
2. No Git Bash, nessa pasta: `bash sfMenu.sh` (ou `chmod +x sfMenu.sh` uma vez e depois `./sfMenu.sh`).
3. Para usar as opções do Flosum, preencha `FLOSUM_CMD_LOGIN`, `FLOSUM_CMD_CLONE_REPO` e `FLOSUM_CMD_CLONE_BRANCH` no topo do `sfMenu.sh`.

Se aparecer erro com `$'\r'`, o arquivo foi salvo com quebra de linha do Windows: no VS Code, troque `CRLF` por `LF` (canto inferior direito) e salve.

## settings.json
| Chave | Uso |
|---|---|
| `vsCodePosixDirProjSf` | Pasta do projeto SFDX (onde está o `sfdx-project.json`), no formato do Git Bash (`/c/Users/...`) |
| `login.<ambiente>.aliasOrg` / `urlLogin` | Um bloco por ambiente (ex.: `dev`). A URL pode ser o My Domain da sandbox |
| `retrieve.ambiente`, `dirManifest`, `arquivoManifest` | Ambiente (chave do `login`) e caminho do `package.xml`, relativo ao projeto |
| `deploy.ambiente`, `dirManifest`, `arquivoManifest` | Igual ao retrieve. `ambiente` **precisa** ser `dev` |
| `flosum.REPOSITORY`, `BRANCH`, `TARGETPATH` | Valores padrão das opções do Flosum (o menu pergunta e mostra esses valores) |
| Chaves começando com `_` | Comentários, ignorados pelo script |

## Opções
| # | Opção | Comando |
|---|---|---|
| 1 | Login em sandbox | `sf org login web --alias <aliasOrg> --instance-url <urlLogin>` (pede confirmação se a URL não for de sandbox) |
| 2 | Ver orgs conectadas | `sf org list` |
| 3 | Abrir org no navegador | `sf org open --target-org <alias>` |
| 4 | Listar metadados | todos os tipos (`sf org list metadata-types`) ou os componentes de um tipo (`sf org list metadata --metadata-type <tipo>`) |
| 5 | Retrieve | `sf project retrieve start --manifest <manifest>` na pasta do projeto |
| 6 | Validar deploy em DEV | `sf project deploy start ... --dry-run` (nada é gravado) |
| 7 | Deploy em DEV | `sf project deploy start --manifest <manifest> --test-level NoTestRun` |
| 8 | Logout | `sf org logout --target-org <alias> --no-prompt` |
| 9–11 | Login Flosum, clonar repositório, clonar branch | os comandos de `FLOSUM_CMD_*` (topo do script) |
| 12 | Ver configuração | projeto, ambientes, manifests, Flosum, pasta de logs, se o `sf` foi encontrado |

Com um único ambiente em `login`, o menu escolhe esse ambiente sozinho.

## Travas do deploy (opções 6 e 7)
O deploy só roda se **todas** forem verdadeiras:
1. `deploy.ambiente` é `dev`;
2. o `urlLogin` de `login.dev` é de sandbox (`.sandbox.` ou `--` no domínio);
3. a org conectada, consultada com `sf org display`, também tem domínio de sandbox;
4. você digita o alias da org para confirmar.

## Comandos do Flosum
Os comandos de linha de comando do Flosum variam conforme a instalação, então o script não traz nenhum fixo. No topo do `sfMenu.sh`, escreva cada comando usando os marcadores:
`{REPOSITORY}`, `{BRANCH}`, `{TARGETPATH}` (do `settings.json`) e `{ALIAS}` (`login.dev.aliasOrg`).
O menu pergunta os valores, mostra o comando completo e só executa depois da confirmação. Comando vazio = opção desativada. (Opcional: `flosum.comandoLogin`, `flosum.comandoCloneRepo` e `flosum.comandoCloneBranch` no `settings.json` têm prioridade sobre o topo do script.)

## Logs
Cada comando gera um arquivo em `logs_menuSf/` (na pasta do script), com data, hora, o comando e toda a saída.
