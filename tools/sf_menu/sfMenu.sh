#!/usr/bin/env bash
# ==============================================================================
# Nome:         sfMenu.sh
# Descrição:    Menu de atalhos para SF CLI e Flosum, guiado pelo _configMenuSf.json.
#               Login, listagem de metadados, retrieve, deploy (somente DEV),
#               comandos do Flosum e logout. Cada comando gera um log.
# Autor:        millena84
# Versão:       1.0.0
# Requisitos:   Git Bash, node (para ler o JSON), sf CLI, git (opcional)
# ==============================================================================

# na pasta do utilitário (git bash): ./sfMenu.sh   (ou: bash sfMenu.sh)

function info    { echo -e "\033[1;34m[INFO]\033[0m $1"; }
function success { echo -e "\033[1;32m[SUCCESS]\033[0m $1"; }
function error   { echo -e "\033[1;31m[ERROR]\033[0m $1"; }
function warn    { echo -e "\033[1;33m[ATENÇÃO]\033[0m $1"; }

BASE_PATH="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_PATH" || exit 1

ARQ_CONFIG="./_configMenuSf.json"
if [ ! -f "$ARQ_CONFIG" ]; then
    error "Arquivo $ARQ_CONFIG não encontrado! Copie _configMenuSf.exemplo.json para _configMenuSf.json e preencha."
    exit 1
fi

if ! command -v node >/dev/null 2>&1; then
    error "node não encontrado. Ele é usado para ler o $ARQ_CONFIG."
    exit 1
fi

# ------------------------------------------------------------------------------
# Leitura do JSON (via require, sem utilitários extras)
#   get_json_value "orgSfInfo.env_dev.aliasOrg"     -> valor (vazio se não existir)
#   get_json_keys  "orgSfInfo"                      -> chaves, uma por linha (sem as que começam com _)
#   get_json_list  "metadataInfo.favoriteTypes"     -> itens da lista, um por linha
# ------------------------------------------------------------------------------
NODE_GET='
const c = require(process.argv[1]);
const v = process.argv[3].replace(/\[(\d+)\]/g, ".$1").split(".").filter(Boolean)
          .reduce((o, k) => (o == null ? undefined : o[k]), c);
const modo = process.argv[2];
if (v === undefined || v === null) process.exit(0);
if (modo === "keys")      process.stdout.write(Object.keys(v).filter(k => !k.startsWith("_")).join("\n"));
else if (modo === "list") process.stdout.write([].concat(v).join("\n"));
else                      process.stdout.write(typeof v === "object" ? JSON.stringify(v) : String(v));
'
get_json_value() { node -e "$NODE_GET" "$ARQ_CONFIG" value "$1" | tr -d '\r'; }
get_json_keys()  { node -e "$NODE_GET" "$ARQ_CONFIG" keys  "$1" | tr -d '\r'; }
get_json_list()  { node -e "$NODE_GET" "$ARQ_CONFIG" list  "$1" | tr -d '\r'; }

LOG_DIR="$(get_json_value logInfo.logPosixDir)"
LOG_DIR="${LOG_DIR:-./logs_menuSf}"
[[ "$LOG_DIR" = /* ]] || LOG_DIR="$BASE_PATH/${LOG_DIR#./}"   # sempre absoluto (retrieve/deploy rodam na pasta do projeto)
mkdir -p "$LOG_DIR"

SF_OK=1;  command -v sf  >/dev/null 2>&1 || SF_OK=0
GIT_OK=1; command -v git >/dev/null 2>&1 || GIT_OK=0

# ------------------------------------------------------------------------------
# Utilidades de tela
# ------------------------------------------------------------------------------
limpar_tela() { clear 2>/dev/null || printf '\033c'; }

pausar() { echo; read -rp "  Enter para voltar ao menu... " _; }

linha() { echo -e "\033[1;36m  ──────────────────────────────────────────────────────────\033[0m"; }

confirmar() {   # confirmar "pergunta" -> 0 se s/S
    local r; read -rp "  $1 (s/N): " r
    [[ "$r" == "s" || "$r" == "S" ]]
}

exige_sf() {
    if [ "$SF_OK" -eq 0 ]; then error "sf CLI não encontrado neste terminal."; return 1; fi
}

# Executa um comando mostrando-o antes e gravando a saída em log.
#   executar "acao_curta" comando arg1 arg2 ...
executar() {
    local acao="$1"; shift
    local log="$LOG_DIR/$(date +%Y-%m-%d_%H%M%S)_${acao}.log"
    echo; info "Comando: $*"; linha
    { echo "# $(date '+%Y-%m-%d %H:%M:%S')"; echo "# $*"; echo; } > "$log"
    "$@" 2>&1 | tee -a "$log"
    local rc=${PIPESTATUS[0]}
    linha
    if [ "$rc" -eq 0 ]; then success "Concluído. Log: $log"; else error "Terminou com erro (código $rc). Log: $log"; fi
    return "$rc"
}

# ------------------------------------------------------------------------------
# Escolha de ambiente
#   escolher_ambiente [filtro]   filtro: "deploy" -> só o ambiente de deploy
#   Define: ENV_KEY, ORG_ALIAS, ORG_URL, ORG_USER, PROJ_DIR, MANIFEST
# ------------------------------------------------------------------------------
carregar_ambiente() {
    ENV_KEY="$1"
    ORG_ALIAS="$(get_json_value "orgSfInfo.$ENV_KEY.aliasOrg")"
    ORG_URL="$(get_json_value "orgSfInfo.$ENV_KEY.urlLogin")"
    ORG_USER="$(get_json_value "orgSfInfo.$ENV_KEY.username")"
    PROJ_DIR="$(get_json_value vscodeInfo.vscodePosixDir)$(get_json_value "orgSfInfo.$ENV_KEY.dirPosixProjSf")"
    MANIFEST="$(get_json_value "orgSfInfo.$ENV_KEY.manifestPath")"
}

escolher_ambiente() {
    local envs=() i=1 e escolha
    mapfile -t envs < <(get_json_keys orgSfInfo)
    if [ "${#envs[@]}" -eq 0 ]; then error "Nenhum ambiente em orgSfInfo no $ARQ_CONFIG."; return 1; fi
    echo; echo "  Ambientes do $ARQ_CONFIG:"
    for e in "${envs[@]}"; do
        printf "   \033[1;33m%2d)\033[0m %-10s %s  %s\n" "$i" "$e" "$(get_json_value "orgSfInfo.$e.aliasOrg")" "$(get_json_value "orgSfInfo.$e.urlLogin")"
        i=$((i + 1))
    done
    echo; read -rp "  Número do ambiente (Enter cancela): " escolha
    [[ "$escolha" =~ ^[0-9]+$ ]] && [ "$escolha" -ge 1 ] && [ "$escolha" -le "${#envs[@]}" ] || { warn "Cancelado."; return 1; }
    carregar_ambiente "${envs[$((escolha - 1))]}"
    info "Ambiente: $ENV_KEY | alias: $ORG_ALIAS"
}

eh_producao_pelo_json() { [[ "$ORG_URL" == *"login.salesforce.com"* ]]; }

# ------------------------------------------------------------------------------
# Opções
# ------------------------------------------------------------------------------
op_login() {
    exige_sf || return
    escolher_ambiente || return
    if eh_producao_pelo_json; then
        warn "$ENV_KEY aponta para PRODUÇÃO ($ORG_URL)."
        confirmar "Fazer login mesmo assim (somente leitura)?" || return
    fi
    executar "login_${ENV_KEY}" sf org login web --alias "$ORG_ALIAS" --instance-url "$ORG_URL"
}

op_listar_orgs() {
    exige_sf || return
    executar "listar_orgs" sf org list
}

op_abrir_org() {
    exige_sf || return
    escolher_ambiente || return
    executar "abrir_${ENV_KEY}" sf org open --target-org "$ORG_ALIAS"
}

op_listar_metadados() {
    exige_sf || return
    escolher_ambiente || return
    echo
    echo "   a) Todos os tipos de metadata da org"
    echo "   b) Componentes de um tipo"
    local opc tipo tipos=() i=1 t n
    read -rp "  Escolha (a/b): " opc
    case "$opc" in
        a|A) executar "tipos_${ENV_KEY}" sf org list metadata-types --target-org "$ORG_ALIAS" ;;
        b|B)
            mapfile -t tipos < <(get_json_list metadataInfo.favoriteTypes)
            echo; echo "  Tipos favoritos (ou digite o nome de outro tipo):"
            for t in "${tipos[@]}"; do printf "   \033[1;33m%2d)\033[0m %s\n" "$i" "$t"; i=$((i + 1)); done
            read -rp "  Número ou nome do tipo: " n
            if [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le "${#tipos[@]}" ]; then tipo="${tipos[$((n - 1))]}"; else tipo="$n"; fi
            [ -n "$tipo" ] || { warn "Cancelado."; return; }
            executar "metadata_${tipo}_${ENV_KEY}" sf org list metadata --metadata-type "$tipo" --target-org "$ORG_ALIAS" ;;
        *) warn "Cancelado." ;;
    esac
}

validar_projeto() {   # confere pasta do projeto e manifest
    if [ ! -f "$PROJ_DIR/sfdx-project.json" ]; then
        error "Projeto SFDX não encontrado em: $PROJ_DIR (falta sfdx-project.json). Confira vscodePosixDir e dirPosixProjSf."
        return 1
    fi
    if [ -z "$MANIFEST" ] || [ ! -f "$PROJ_DIR/$MANIFEST" ]; then
        error "package.xml não encontrado: $PROJ_DIR/$MANIFEST (confira manifestPath no JSON)."
        return 1
    fi
}

op_retrieve() {
    exige_sf || return
    escolher_ambiente || return
    validar_projeto || return
    info "Projeto: $PROJ_DIR"; info "Manifest: $MANIFEST"
    confirmar "Executar retrieve de $ORG_ALIAS para a pasta do projeto?" || return
    ( cd "$PROJ_DIR" && executar "retrieve_${ENV_KEY}" sf project retrieve start --manifest "$MANIFEST" --target-org "$ORG_ALIAS" )
}

op_deploy() {   # op_deploy [dry]
    exige_sf || return
    local modo="$1" env_deploy test_level espera url_org digitado
    env_deploy="$(get_json_value deployInfo.onlyEnvKey)"; env_deploy="${env_deploy:-env_dev}"
    if [ "$env_deploy" != "env_dev" ]; then
        error "deployInfo.onlyEnvKey precisa ser env_dev (está: $env_deploy). Deploy bloqueado."; return
    fi
    carregar_ambiente "$env_deploy"
    if [ "$(get_json_value "orgSfInfo.$ENV_KEY.allowDeploy")" != "true" ]; then
        error "orgSfInfo.$ENV_KEY.allowDeploy não está true. Deploy bloqueado."; return
    fi
    if eh_producao_pelo_json; then
        error "$ENV_KEY aponta para login.salesforce.com. Deploy bloqueado."; return
    fi
    validar_projeto || return

    info "Conferindo na org se $ORG_ALIAS é sandbox..."
    url_org="$(sf org display --target-org "$ORG_ALIAS" --json 2>/dev/null \
        | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(JSON.parse(s).result.instanceUrl||"")}catch(e){}})')"
    if [ -z "$url_org" ]; then
        error "Não consegui ler a org $ORG_ALIAS (faça login primeiro: opção 1)."; return
    fi
    if [[ "$url_org" != *".sandbox."* && "$url_org" != *"--"* ]]; then   # domínios de sandbox têm ".sandbox." ou "--"
        error "A org $ORG_ALIAS ($url_org) não parece ser sandbox. Deploy bloqueado."; return
    fi

    test_level="$(get_json_value deployInfo.testLevel)"; test_level="${test_level:-NoTestRun}"
    espera="$(get_json_value deployInfo.waitMinutes)"; espera="${espera:-30}"
    echo; linha
    echo "  $( [ "$modo" = "dry" ] && echo 'VALIDAÇÃO (dry-run, nada é gravado)' || echo 'DEPLOY' ) em DEV"
    echo "  Org:       $ORG_ALIAS  ($url_org)"
    echo "  Projeto:   $PROJ_DIR"
    echo "  Manifest:  $MANIFEST"
    echo "  Testes:    $test_level"
    linha
    read -rp "  Para confirmar, digite o alias da org ($ORG_ALIAS): " digitado
    [ "$digitado" = "$ORG_ALIAS" ] || { warn "Alias não confere. Cancelado."; return; }

    local extra=()
    [ "$modo" = "dry" ] && extra=(--dry-run)
    ( cd "$PROJ_DIR" && executar "deploy${modo:+_$modo}_${ENV_KEY}" sf project deploy start --manifest "$MANIFEST" \
        --target-org "$ORG_ALIAS" --test-level "$test_level" --wait "$espera" "${extra[@]}" )
}

# Comandos do Flosum: modelo do JSON com marcadores {REPO} {BRANCH} {DESTINO} {ORG}
executar_flosum() {   # executar_flosum <chave_template> <acao>
    local chave="$1" acao="$2" modelo repo branch destino org cmd
    modelo="$(get_json_value "flosumInfo.commandTemplates.$chave")"
    if [ -z "$modelo" ]; then
        warn "Comando do Flosum não configurado: flosumInfo.commandTemplates.$chave no $ARQ_CONFIG."
        info "Preencha com o comando usado na sua empresa (veja a documentação do Flosum)."
        return
    fi
    org="$(get_json_value flosumInfo.flosumOrgAlias)"
    repo="$(get_json_value flosumInfo.defaultRepository)"
    branch="$(get_json_value flosumInfo.defaultBranch)"
    destino="$(get_json_value flosumInfo.destinationPosixDir)"
    [[ "$modelo" == *"{REPO}"* ]]    && { read -rp "  Repositório [$repo]: " r;    repo="${r:-$repo}"; }
    [[ "$modelo" == *"{BRANCH}"* ]]  && { read -rp "  Branch [$branch]: " b;       branch="${b:-$branch}"; }
    [[ "$modelo" == *"{DESTINO}"* ]] && { read -rp "  Pasta destino [$destino]: " d; destino="${d:-$destino}"; mkdir -p "$destino"; }
    cmd="${modelo//\{REPO\}/$repo}"; cmd="${cmd//\{BRANCH\}/$branch}"
    cmd="${cmd//\{DESTINO\}/$destino}"; cmd="${cmd//\{ORG\}/$org}"
    confirmar "Executar: $cmd ?" || return
    executar "$acao" bash -c "$cmd"
}

op_flosum_login()        { executar_flosum login           flosum_login; }
op_flosum_clone_repo()   { executar_flosum cloneRepository flosum_clone_repo; }
op_flosum_clone_branch() { executar_flosum cloneBranch     flosum_clone_branch; }

op_logout() {
    exige_sf || return
    escolher_ambiente || return
    confirmar "Fazer logout de $ORG_ALIAS?" || return
    executar "logout_${ENV_KEY}" sf org logout --target-org "$ORG_ALIAS" --no-prompt
}

op_ver_config() {
    echo; info "Arquivo: $BASE_PATH/${ARQ_CONFIG#./}"
    local e
    for e in $(get_json_keys orgSfInfo); do
        printf "   %-10s alias=%-22s deploy=%s\n" "$e" "$(get_json_value "orgSfInfo.$e.aliasOrg")" "$(get_json_value "orgSfInfo.$e.allowDeploy")"
    done
    echo "   Deploy só em: $(get_json_value deployInfo.onlyEnvKey) | testes: $(get_json_value deployInfo.testLevel)"
    echo "   Logs em: $LOG_DIR"
    echo "   sf CLI: $([ $SF_OK -eq 1 ] && echo ok || echo 'NÃO encontrado') | git: $([ $GIT_OK -eq 1 ] && echo ok || echo 'NÃO encontrado')"
}

# ------------------------------------------------------------------------------
# Menu
# ------------------------------------------------------------------------------
mostrar_menu() {
    limpar_tela
    echo -e "\033[1;36m  ╔══════════════════════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;36m  ║\033[0m        \033[1mMENU SALESFORCE · SF CLI + FLOSUM\033[0m                  \033[1;36m║\033[0m"
    echo -e "\033[1;36m  ╚══════════════════════════════════════════════════════════╝\033[0m"
    echo -e "   \033[1mSalesforce\033[0m"
    echo -e "    \033[1;33m 1)\033[0m Login em sandbox"
    echo -e "    \033[1;33m 2)\033[0m Ver orgs conectadas"
    echo -e "    \033[1;33m 3)\033[0m Abrir org no navegador"
    echo -e "    \033[1;33m 4)\033[0m Listar metadados"
    echo -e "    \033[1;33m 5)\033[0m Retrieve (package.xml do JSON)"
    echo -e "    \033[1;33m 6)\033[0m Validar deploy em DEV (dry-run)"
    echo -e "    \033[1;33m 7)\033[0m Deploy em DEV"
    echo -e "    \033[1;33m 8)\033[0m Logout de uma org"
    echo -e "   \033[1mFlosum\033[0m"
    echo -e "    \033[1;33m 9)\033[0m Login Flosum"
    echo -e "    \033[1;33m10)\033[0m Clonar repositório Flosum"
    echo -e "    \033[1;33m11)\033[0m Clonar branch Flosum"
    echo -e "   \033[1mUtilitário\033[0m"
    echo -e "    \033[1;33m12)\033[0m Ver configuração e pré-requisitos"
    echo -e "    \033[1;33m 0)\033[0m Sair"
    linha
}

while true; do
    mostrar_menu
    read -rp "  Opção: " OPCAO || break
    case "$OPCAO" in
        1)  op_login ;;
        2)  op_listar_orgs ;;
        3)  op_abrir_org ;;
        4)  op_listar_metadados ;;
        5)  op_retrieve ;;
        6)  op_deploy dry ;;
        7)  op_deploy ;;
        8)  op_logout ;;
        9)  op_flosum_login ;;
        10) op_flosum_clone_repo ;;
        11) op_flosum_clone_branch ;;
        12) op_ver_config ;;
        0|q|Q) echo; info "Até mais!"; exit 0 ;;
        *)  warn "Opção inválida." ;;
    esac
    pausar
done
