#!/bin/bash
# =============================================================================
# utils.sh — Funções utilitárias do Site Monitor
# Módulo de validação, formatação e verificação de dependências
# =============================================================================

# Cores para mensagens internas (fallback se ui.sh não carregado)
_UTILS_RED='\033[0;31m'
_UTILS_GREEN='\033[0;32m'
_UTILS_YELLOW='\033[0;33m'
_UTILS_NC='\033[0m'

# =============================================================================
# Validação de URL
# =============================================================================

# Valida se a string é uma URL válida (http ou https)
# Uso: validate_url "https://google.com"
# Retorno: 0 = válida, 1 = inválida
validate_url() {
    local url="$1"

    if [[ -z "$url" ]]; then
        return 1
    fi

    # Aceita localhost (com porta opcional e path)
    if [[ "$url" =~ ^https?://localhost(:[0-9]{1,5})?(/.*)?$ ]]; then
        return 0
    fi

    # Aceita endereços IP (ex: http://192.168.0.1:8080/path)
    if [[ "$url" =~ ^https?://[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(:[0-9]{1,5})?(/.*)?$ ]]; then
        return 0
    fi

    # Regex para validar URL com http:// ou https://
    if [[ "$url" =~ ^https?://[a-zA-Z0-9]([a-zA-Z0-9\-]*[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]*[a-zA-Z0-9])?)*(\.([a-zA-Z]{2,}|local))(:[0-9]{1,5})?(/.*)?$ ]]; then
        return 0
    fi

    return 1
}

# Normaliza URL adicionando https:// se não tiver protocolo
# Uso: url=$(normalize_url "google.com")
normalize_url() {
    local url="$1"

    # Se não começa com http:// ou https://, adiciona https://
    if [[ ! "$url" =~ ^https?:// ]]; then
        url="https://${url}"
    fi

    # Remove barra final
    url="${url%/}"

    echo "$url"
}

# =============================================================================
# Formatação de tempo e data
# =============================================================================

# Formata segundos em formato legível (ex: "1.234s", "0.045s")
# Uso: format_time "1.234567"
format_time() {
    local seconds="$1"
    printf "%.3fs" "$seconds"
}

# Formata timestamp para relatórios
# Uso: format_date → "2026-06-13 17:30:45"
format_date() {
    date +"%Y-%m-%d %H:%M:%S"
}

# Formata timestamp para nomes de arquivo
# Uso: format_date_filename → "20260613_173045"
format_date_filename() {
    date +"%Y%m%d_%H%M%S"
}

# =============================================================================
# Verificação de dependências
# =============================================================================

# Verifica se um comando está disponível no sistema
# Uso: check_command "curl"
# Retorno: 0 = existe, 1 = não existe
check_command() {
    local cmd="$1"
    command -v "$cmd" &>/dev/null
}

# Verifica todas as dependências necessárias para o projeto
# Uso: check_dependencies
# Retorno: 0 = todas OK, 1 = faltando alguma
check_dependencies() {
    local missing=()

    if ! check_command "curl"; then
        missing+=("curl")
    fi

    if ! check_command "tput"; then
        missing+=("tput (pacote ncurses)")
    fi

    if ! check_command "bash"; then
        missing+=("bash")
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${_UTILS_RED}[ERRO]${_UTILS_NC} Dependências faltando:"
        for dep in "${missing[@]}"; do
            echo -e "  ${_UTILS_RED}✗${_UTILS_NC} $dep"
        done
        echo ""
        echo -e "${_UTILS_YELLOW}Execute: bash install.sh${_UTILS_NC}"
        return 1
    fi

    return 0
}

# =============================================================================
# Sanitização de entrada
# =============================================================================

# Remove caracteres perigosos da entrada do usuário
# Uso: clean=$(sanitize_input "$user_input")
sanitize_input() {
    local input="$1"

    # Remove caracteres de controle exceto newline e tab
    input=$(echo "$input" | tr -d '\000-\010\013\014\016-\037')

    # Remove espaços extras no início e fim
    input="${input#"${input%%[![:space:]]*}"}"
    input="${input%"${input##*[![:space:]]}"}"

    echo "$input"
}

# =============================================================================
# Utilitários de arquivo
# =============================================================================

# Garante que um diretório existe, criando se necessário
# Uso: ensure_dir "reports"
ensure_dir() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir"
    fi
}

# Retorna o diretório raiz do projeto (onde monitor.sh está)
# Uso: project_dir=$(get_project_dir)
get_project_dir() {
    local script_path="${BASH_SOURCE[0]}"
    local lib_dir
    lib_dir="$(cd "$(dirname "$script_path")" && pwd)"
    echo "$(dirname "$lib_dir")"
}

# =============================================================================
# Utilitários numéricos
# =============================================================================

# Compara dois números decimais (Bash não suporta float nativamente)
# Uso: is_greater "1.5" "1.0" → retorna 0 (true)
is_greater() {
    local a="$1"
    local b="$2"
    awk "BEGIN { exit !($a > $b) }"
}

# Calcula a média de uma lista de valores
# Uso: average "1.2 3.4 5.6"
average() {
    local values="$1"
    echo "$values" | awk '{ 
        sum = 0
        for (i = 1; i <= NF; i++) sum += $i
        if (NF > 0) printf "%.3f", sum / NF
        else print "0.000"
    }'
}
