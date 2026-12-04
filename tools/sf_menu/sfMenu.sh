#!/usr/bin/env bash
# ==============================================================================
# Nome:         sfMenu.sh
# Descrição:    Menu de atalhos para SF CLI e Flosum, guiado pelo settings.json.
#               Login, listagem de metadados, retrieve, deploy (somente DEV),
#               comandos do Flosum e logout. Cada comando gera um log.
# Autor:        millena84
# Versão:       2.0.0
# Requisitos:   Git Bash, node (para ler o JSON), sf CLI
# ==============================================================================

# na pasta do utilitário (git bash): ./sfMenu.sh   (ou: bash sfMenu.sh)

# ------------------------------------------------------------------------------
# COMANDOS DO FLOSUM — ajuste aqui com os comandos usados na sua empresa.
# Marcadores: {REPOSITORY} {BRANCH} {TARGETPATH} (do settings.json) e {ALIAS} (org do login).
# Comando vazio = opção desativada. Se o settings.json tiver flosum.comandoLogin,
# flosum.comandoCloneRepo ou flosum.comandoCloneBranch, eles têm prioridade.
# ------------------------------------------------------------------------------
FLOSUM_CMD_LOGIN=""
FLOSUM_CMD_CLONE_REPO=""
FLOSUM_CMD_CLONE_BRANCH=""

function info    { echo -e "\033[1;34m[INFO]\033[0m $1"; }
function success { echo -e "\033[1;32m[SUCCESS]\033[0m $1"; }
function error   { echo -e "\033[1;31m[ERROR]\033[0m $1"; }
function warn    { echo -e "\033[1;33m[ATENÇÃO]\033[0m $1"; }

BASE_PATH="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_PATH" || exit 1

ARQ_CONFIG="./settings.json"
if [ ! -f "$ARQ_CONFIG" ]; then
    error "Arquivo $ARQ_CONFIG não encontrado na pasta do utilitário ($BASE_PATH)."
    exit 1
fi
if ! command -v node >/dev/null 2>&1; then
    error "node não encontrado. Ele é usado para ler o $ARQ_CONFIG."
    exit 1
fi

# ------------------------------------------------------------------------------
# Leitura do JSON (via require, sem utilitários extras)
#   get_json_value "login.dev.aliasOrg"   -> valor (vazio se não existir)
#   get_json_keys  "login"                -> chaves, uma por linha (ignora as que começam com _)
# ------------------------------------------------------------------------------
NODE_GET='
const c = require(process.argv[1]);
const v = process.argv[3].split(".").filter(Boolean).reduce((o, k) => (o == null ? undefined : o[k]), c);
if (v === undefined || v === null) process.exit(0);
if (process.argv[2] === "keys") process.stdout.write(Object.keys(v).filter(k => !k.startsWith("_")).join("\n"));
else process.stdout.write(typeof v === "object" ? JSON.stringify(v) : String(v));
'
get_json_value() { node -e "$NODE_GET" "$ARQ_CONFIG" value "$1" | tr -d '\r'; }
get_json_keys()  { node -e "$NODE_GET" "$ARQ_CONFIG" keys  "$1" | tr -d '\r'; }

PROJ_DIR="$(get_json_value vsCodePosixDirProjSf)"
LOG_DIR="$BASE_PATH/logs_menuSf"
mkdir -p "$LOG_DIR"

SF_OK=1; command -v sf >/dev/null 2>&1 || SF_OK=0

# ------------------------------------------------------------------------------
# Utilidades de tela
# ------------------------------------------------------------------------------
limpar_tela() { clear 2>/dev/null || printf '\033c'; }
pausar()      { echo; read -rp "  Enter para voltar ao menu... " _; }
linha()       { echo -e "\033[1;36m  ──────────────────────────────────────────────────────────\033[0m"; }
confirmar()   { local r; read -rp "  $1 (s/N): " r; [[ "$r" == "s" || "$r" == "S" ]]; }
exige_sf()    { [ "$SF_OK" -eq 1 ] || { error "sf CLI não encontrado neste terminal."; return 1; }; }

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
# Ambientes (seção "login" do settings.json)
#   carregar_ambiente <chave>  -> define AMB, ORG_ALIAS, ORG_URL
#   escolher_ambiente          -> pergunta (escolhe sozinho se houver só um)
# ------------------------------------------------------------------------------
carregar_ambiente() {
    AMB="$1"
    ORG_ALIAS="$(get_json_value "login.$AMB.aliasOrg")"
    ORG_URL="$(get_json_value "login.$AMB.urlLogin")"
    if [ -z "$ORG_ALIAS" ] || [ -z "$ORG_URL" ]; then
        error "Ambiente '$AMB' sem aliasOrg ou urlLogin em login.$AMB no $ARQ_CONFIG."
        return 1
    fi
}

escolher_ambiente() {
    local envs=() i=1 e escolha
    mapfile -t envs < <(get_json_keys login)
    if [ "${#envs[@]}" -eq 0 ]; then error "Nenhum ambiente na seção login do $ARQ_CONFIG."; return 1; fi
    if [ "${#envs[@]}" -eq 1 ]; then
        carregar_ambiente "${envs[0]}" || return 1
        info "Ambiente: $AMB | alias: $ORG_ALIAS"
        return 0
    fi
    echo; echo "  Ambientes (seção login):"
    for e in "${envs[@]}"; do
        printf "   \033[1;33m%2d)\033[0m %-8s %-20s %s\n" "$i" "$e" "$(get_json_value "login.$e.aliasOrg")" "$(get_json_value "login.$e.urlLogin")"
        i=$((i + 1))
    done
    echo; read -rp "  Número do ambiente (Enter cancela): " escolha
    [[ "$escolha" =~ ^[0-9]+$ ]] && [ "$escolha" -ge 1 ] && [ "$escolha" -le "${#envs[@]}" ] || { warn "Cancelado."; return 1; }
    carregar_ambiente "${envs[$((escolha - 1))]}" || return 1
    info "Ambiente: $AMB | alias: $ORG_ALIAS"
}

url_eh_sandbox()  { [[ "$1" == *".sandbox."* || "$1" == *"--"* ]]; }   # domínios de sandbox têm ".sandbox." ou "--"
url_eh_producao() { [[ "$1" == *"login.salesforce.com"* ]] || ! url_eh_sandbox "$1"; }

# Monta o caminho do manifest a partir de <secao>.dirManifest + <secao>.arquivoManifest
manifest_de() {
    local dir arq
    dir="$(get_json_value "$1.dirManifest")"; arq="$(get_json_value "$1.arquivoManifest")"
    dir="${dir%/}"; arq="${arq#/}"
    echo "${dir:-./manifest}/${arq:-package.xml}"
}

validar_projeto() {   # validar_projeto <manifest>
    if [ -z "$PROJ_DIR" ] || [ ! -f "$PROJ_DIR/sfdx-project.json" ]; then
        error "Projeto SFDX não encontrado em: '$PROJ_DIR' (falta sfdx-project.json). Confira vsCodePosixDirProjSf."
        return 1
    fi
    if [ ! -f "$PROJ_DIR/$1" ]; then
        error "package.xml não encontrado: $PROJ_DIR/$1 (confira dirManifest e arquivoManifest)."
        return 1
    fi
}

# ------------------------------------------------------------------------------
# Opções
# ------------------------------------------------------------------------------
op_login() {
    exige_sf || return
    escolher_ambiente || return
    if url_eh_producao "$ORG_URL"; then
        warn "A URL de login de '$AMB' não é de sandbox: $ORG_URL"
        confirmar "Fazer login mesmo assim?" || return
    fi
    executar "login_${AMB}" sf org login web --alias "$ORG_ALIAS" --instance-url "$ORG_URL"
}

op_listar_orgs() { exige_sf || return; executar "listar_orgs" sf org list; }

op_abrir_org() {
    exige_sf || return
    escolher_ambiente || return
    executar "abrir_${AMB}" sf org open --target-org "$ORG_ALIAS"
}

op_listar_metadados() {
    exige_sf || return
    escolher_ambiente || return
    local opc tipo
    echo
    echo "   a) Todos os tipos de metadata da org"
    echo "   b) Componentes de um tipo (ex.: ApexClass, Flow, CustomObject, NamedCredential)"
    read -rp "  Escolha (a/b): " opc
    case "$opc" in
        a|A) executar "tipos_${AMB}" sf org list metadata-types --target-org "$ORG_ALIAS" ;;
        b|B)
            read -rp "  Nome do tipo: " tipo
            [ -n "$tipo" ] || { warn "Cancelado."; return; }
            executar "metadata_${tipo}_${AMB}" sf org list metadata --metadata-type "$tipo" --target-org "$ORG_ALIAS" ;;
        *) warn "Cancelado." ;;
    esac
}

op_retrieve() {
    exige_sf || return
    local amb manifest
    amb="$(get_json_value retrieve.ambiente)"
    [ -n "$amb" ] || { error "retrieve.ambiente não definido no $ARQ_CONFIG."; return; }
    carregar_ambiente "$amb" || return
    manifest="$(manifest_de retrieve)"
    validar_projeto "$manifest" || return
    echo; linha
    echo "  RETRIEVE"
    echo "  Org:       $ORG_ALIAS ($AMB)"
    echo "  Projeto:   $PROJ_DIR"
    echo "  Manifest:  $manifest"
    linha
    confirmar "Executar o retrieve?" || return
    ( cd "$PROJ_DIR" && executar "retrieve_${AMB}" sf project retrieve start --manifest "$manifest" --target-org "$ORG_ALIAS" )
}

op_deploy() {   # op_deploy [dry]
    exige_sf || return
    local modo="$1" amb manifest url_org digitado extra=()
    amb="$(get_json_value deploy.ambiente)"
    if [ "$amb" != "dev" ]; then
        error "deploy.ambiente precisa ser 'dev' (está: '${amb:-vazio}'). Deploy bloqueado."; return
    fi
    carregar_ambiente "$amb" || return
    if url_eh_producao "$ORG_URL"; then
        error "login.dev.urlLogin não é de sandbox ($ORG_URL). Deploy bloqueado."; return
    fi
    manifest="$(manifest_de deploy)"
    validar_projeto "$manifest" || return

    info "Conferindo na org se $ORG_ALIAS é sandbox..."
    url_org="$(sf org display --target-org "$ORG_ALIAS" --json 2>/dev/null \
        | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(JSON.parse(s).result.instanceUrl||"")}catch(e){}})')"
    if [ -z "$url_org" ]; then
        error "Não consegui ler a org $ORG_ALIAS. Faça login primeiro (opção 1)."; return
    fi
    if ! url_eh_sandbox "$url_org"; then
        error "A org $ORG_ALIAS ($url_org) não parece ser sandbox. Deploy bloqueado."; return
    fi

    echo; linha
    if [ "$modo" = "dry" ]; then echo "  VALIDAÇÃO em DEV (dry-run: nada é gravado)"; else echo "  DEPLOY em DEV"; fi
    echo "  Org:       $ORG_ALIAS  ($url_org)"
    echo "  Projeto:   $PROJ_DIR"
    echo "  Manifest:  $manifest"
    echo "  Testes:    NoTestRun"
    linha
    read -rp "  Para confirmar, digite o alias da org ($ORG_ALIAS): " digitado
    [ "$digitado" = "$ORG_ALIAS" ] || { warn "Alias não confere. Cancelado."; return; }

    [ "$modo" = "dry" ] && extra=(--dry-run)
    ( cd "$PROJ_DIR" && executar "deploy${modo:+_$modo}_${AMB}" sf project deploy start --manifest "$manifest" \
        --target-org "$ORG_ALIAS" --test-level NoTestRun --wait 30 "${extra[@]}" )
}

# Flosum: comando do topo do script (ou do settings.json), com os marcadores substituídos
executar_flosum() {   # executar_flosum <chave_json> <comando_padrao> <acao>
    local modelo repo branch target alias cmd r
    modelo="$(get_json_value "flosum.$1")"; modelo="${modelo:-$2}"
    if [ -z "$modelo" ]; then
        warn "Comando do Flosum não configurado."
        info "Preencha FLOSUM_CMD_* no topo do sfMenu.sh (ou flosum.$1 no $ARQ_CONFIG) com o comando usado na sua empresa."
        return
    fi
    repo="$(get_json_value flosum.REPOSITORY)"
    branch="$(get_json_value flosum.BRANCH)"
    target="$(get_json_value flosum.TARGETPATH)"
    alias="$(get_json_value login.dev.aliasOrg)"
    [[ "$modelo" == *"{REPOSITORY}"* ]] && { read -rp "  Repositório [$repo]: " r; repo="${r:-$repo}"; }
    [[ "$modelo" == *"{BRANCH}"* ]]     && { read -rp "  Branch [$branch]: " r;    branch="${r:-$branch}"; }
    [[ "$modelo" == *"{TARGETPATH}"* ]] && { read -rp "  Pasta destino [$target]: " r; target="${r:-$target}"; mkdir -p "$target"; }
    cmd="${modelo//\{REPOSITORY\}/$repo}"; cmd="${cmd//\{BRANCH\}/$branch}"
    cmd="${cmd//\{TARGETPATH\}/$target}";  cmd="${cmd//\{ALIAS\}/$alias}"
    confirmar "Executar: $cmd ?" || return
    executar "$3" bash -c "$cmd"
}

op_flosum_login()        { executar_flosum comandoLogin       "$FLOSUM_CMD_LOGIN"        flosum_login; }
op_flosum_clone_repo()   { executar_flosum comandoCloneRepo   "$FLOSUM_CMD_CLONE_REPO"   flosum_clone_repo; }
op_flosum_clone_branch() { executar_flosum comandoCloneBranch "$FLOSUM_CMD_CLONE_BRANCH" flosum_clone_branch; }

op_logout() {
    exige_sf || return
    escolher_ambiente || return
    confirmar "Fazer logout de $ORG_ALIAS?" || return
    executar "logout_${AMB}" sf org logout --target-org "$ORG_ALIAS" --no-prompt
}

op_ver_config() {
    local e
    echo; info "Arquivo: $BASE_PATH/${ARQ_CONFIG#./}"
    echo "   Projeto:  $PROJ_DIR $([ -f "$PROJ_DIR/sfdx-project.json" ] && echo '(ok)' || echo '(sfdx-project.json NÃO encontrado)')"
    for e in $(get_json_keys login); do
        printf "   Login %-6s alias=%-18s %s\n" "$e" "$(get_json_value "login.$e.aliasOrg")" "$(get_json_value "login.$e.urlLogin")"
    done
    echo "   Retrieve: ambiente=$(get_json_value retrieve.ambiente) manifest=$(manifest_de retrieve)"
    echo "   Deploy:   ambiente=$(get_json_value deploy.ambiente) manifest=$(manifest_de deploy) (só dev)"
    echo "   Flosum:   repo=$(get_json_value flosum.REPOSITORY) branch=$(get_json_value flosum.BRANCH) destino=$(get_json_value flosum.TARGETPATH)"
    echo "   Logs em:  $LOG_DIR"
    echo "   sf CLI:   $([ $SF_OK -eq 1 ] && echo ok || echo 'NÃO encontrado')"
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
    echo -e "    \033[1;33m 5)\033[0m Retrieve (package.xml do settings.json)"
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
