# sfMenu — menu de atalhos para SF CLI e Flosum

Menu no terminal (Git Bash) para as tarefas do dia a dia. Toda configuração fica no `_configMenuSf.json`, lido com `node` (sem instalar utilitários extras).

## Instalação
1. Coloque `sfMenu.sh` e `_configMenuSf.exemplo.json` na mesma pasta.
2. Copie `_configMenuSf.exemplo.json` para `_configMenuSf.json` e preencha:
   - `vscodeInfo.vscodePosixDir` e, em cada ambiente, `aliasOrg`, `urlLogin`, `dirPosixProjSf`, `manifestPath`;
   - `flosumInfo.commandTemplates` com os comandos do Flosum usados na empresa.
3. No Git Bash, na pasta do utilitário: `bash sfMenu.sh` (ou `chmod +x sfMenu.sh` uma vez e depois `./sfMenu.sh`).

Se aparecer erro com `$'\r'`, o arquivo foi salvo com quebra de linha do Windows: no VS Code, troque `CRLF` por `LF` (canto inferior direito) e salve.

## Opções
| # | Opção | Comando |
|---|---|---|
| 1 | Login em sandbox | `sf org login web --alias <alias> --instance-url <urlLogin>` (pede confirmação se for produção) |
| 2 | Ver orgs conectadas | `sf org list` |
| 3 | Abrir org no navegador | `sf org open --target-org <alias>` |
| 4 | Listar metadados | todos os tipos (`sf org list metadata-types`) ou os componentes de um tipo (`sf org list metadata --metadata-type <tipo>`) |
| 5 | Retrieve | `sf project retrieve start --manifest <manifestPath>` na pasta do projeto |
| 6 | Validar deploy em DEV | `sf project deploy start ... --dry-run` (nada é gravado) |
| 7 | Deploy em DEV | `sf project deploy start --manifest <manifestPath> --test-level <testLevel>` |
| 8 | Logout | `sf org logout --target-org <alias> --no-prompt` |
| 9–11 | Login Flosum, clonar repositório, clonar branch | o comando que você configurar em `flosumInfo.commandTemplates` |
| 12 | Ver configuração | ambientes, regra de deploy, pasta de logs, se `sf` e `git` foram encontrados |

## Travas do deploy (opções 6 e 7)
O deploy só roda se **todas** forem verdadeiras:
1. `deployInfo.onlyEnvKey` é `env_dev`;
2. `orgSfInfo.env_dev.allowDeploy` é `true`;
3. o `urlLogin` do ambiente não é `login.salesforce.com`;
4. a org conectada, consultada com `sf org display`, tem domínio de **sandbox** (`.sandbox.` ou `--`);
5. você digita o alias da org para confirmar.

## Comandos do Flosum
Os comandos de linha de comando do Flosum variam conforme a instalação, então o menu não traz nenhum fixo. Em `flosumInfo.commandTemplates`, escreva o comando de cada opção usando os marcadores:
`{REPO}` (repositório), `{BRANCH}`, `{DESTINO}` (pasta), `{ORG}` (`flosumOrgAlias`).
O menu pergunta os valores, mostrando os padrões do JSON, e exibe o comando completo antes de executar. Comando vazio = opção desativada.

## Logs
Cada comando gera um arquivo em `logs_menuSf/` (data, hora e ação), com o comando executado e toda a saída.
