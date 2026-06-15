#!/bin/bash
# =============================================================================
# checker.sh — Módulo de Verificação de Sites
# Verifica status HTTP, latência e disponibilidade de sites
# =============================================================================

# Timeout padrão para requisições (em segundos)
CHECK_TIMEOUT=${CHECK_TIMEOUT:-10}

# Arrays globais para resultados (evita erro de unbound variable)
declare -a RESULTS_URLS=()
declare -a RESULTS_CODES=()
declare -a RESULTS_LATENCIES=()
declare -a RESULTS_STATUSES=()
declare -a RESULTS_TIMESTAMPS=()

# =============================================================================
# Verificação de Site Único
# =============================================================================

# Verifica um site e retorna código HTTP, latência e status
# Uso: check_site "https://google.com"
# Saída: Define variáveis globais LAST_HTTP_CODE, LAST_LATENCY, LAST_STATUS
check_site() {
    local url="$1"

    # Normaliza a URL
    url=$(normalize_url "$url")

    # Valida a URL
    if ! validate_url "$url"; then
        LAST_HTTP_CODE="000"
        LAST_LATENCY="0.000"
        LAST_STATUS="URL_INVALIDA"
        LAST_URL="$url"
        LAST_TIMESTAMP=$(format_date)
        return 1
    fi

    # Faz a requisição com curl
    # -o /dev/null    : descarta o body da resposta
    # -s              : modo silencioso (sem barra de progresso)
    # -w              : formato de saída customizado
    # --max-time      : timeout máximo
    # -L              : segue redirects
    # -k              : aceita certificados SSL inválidos
    local curl_output
    curl_output=$(curl -o /dev/null -s -w "%{http_code} %{time_total}" \
        --max-time "$CHECK_TIMEOUT" \
        -L -k \
        "$url" 2>/dev/null)

    # Separa código HTTP e latência
    LAST_HTTP_CODE=$(echo "$curl_output" | awk '{print $1}')
    LAST_LATENCY=$(echo "$curl_output" | awk '{print $2}')
    LAST_URL="$url"
    LAST_TIMESTAMP=$(format_date)

    # Interpreta o status baseado no código HTTP
    LAST_STATUS=$(interpret_http_code "$LAST_HTTP_CODE")

    return 0
}

# =============================================================================
# Interpretação de Código HTTP
# =============================================================================

# Traduz código HTTP em status legível
# Uso: status=$(interpret_http_code "200")
interpret_http_code() {
    local code="$1"

    case "$code" in
        200) echo "ONLINE" ;;
        201) echo "ONLINE" ;;
        204) echo "ONLINE" ;;
        301) echo "REDIRECT" ;;
        302) echo "REDIRECT" ;;
        303) echo "REDIRECT" ;;
        307) echo "REDIRECT" ;;
        308) echo "REDIRECT" ;;
        400) echo "ERRO_CLIENTE" ;;
        401) echo "NAO_AUTORIZADO" ;;
        403) echo "PROIBIDO" ;;
        404) echo "NAO_ENCONTRADO" ;;
        408) echo "TIMEOUT" ;;
        429) echo "MUITAS_REQUISICOES" ;;
        500) echo "ERRO_SERVIDOR" ;;
        502) echo "BAD_GATEWAY" ;;
        503) echo "INDISPONIVEL" ;;
        504) echo "GATEWAY_TIMEOUT" ;;
        000) echo "OFFLINE" ;;
        *)
            if [[ "$code" =~ ^2 ]]; then
                echo "ONLINE"
            elif [[ "$code" =~ ^3 ]]; then
                echo "REDIRECT"
            elif [[ "$code" =~ ^4 ]]; then
                echo "ERRO_CLIENTE"
            elif [[ "$code" =~ ^5 ]]; then
                echo "ERRO_SERVIDOR"
            else
                echo "DESCONHECIDO"
            fi
            ;;
    esac
}

# Retorna descrição detalhada do código HTTP
# Uso: desc=$(describe_http_code "404")
describe_http_code() {
    local code="$1"

    case "$code" in
        200) echo "OK — O site está respondendo normalmente" ;;
        201) echo "Created — Recurso criado com sucesso" ;;
        204) echo "No Content — Sem conteúdo na resposta" ;;
        301) echo "Moved Permanently — Redirecionamento permanente" ;;
        302) echo "Found — Redirecionamento temporário" ;;
        307) echo "Temporary Redirect — Redirecionamento temporário" ;;
        400) echo "Bad Request — Requisição inválida" ;;
        401) echo "Unauthorized — Autenticação necessária" ;;
        403) echo "Forbidden — Acesso proibido" ;;
        404) echo "Not Found — Página não encontrada" ;;
        408) echo "Request Timeout — Tempo de requisição esgotado" ;;
        429) echo "Too Many Requests — Muitas requisições" ;;
        500) echo "Internal Server Error — Erro interno do servidor" ;;
        502) echo "Bad Gateway — Gateway inválido" ;;
        503) echo "Service Unavailable — Serviço indisponível" ;;
        504) echo "Gateway Timeout — Tempo de resposta do gateway esgotado" ;;
        000) echo "Connection Failed — Não foi possível conectar ao site" ;;
        *)   echo "Código $code — Código HTTP não catalogado" ;;
    esac
}

# =============================================================================
# Verificação de Múltiplos Sites
# =============================================================================

# Verifica múltiplos sites e armazena resultados em arrays
# Uso: check_multiple_sites "https://google.com" "https://github.com" "https://exemplo.xyz"
# Resultados ficam em: RESULTS_URLS, RESULTS_CODES, RESULTS_LATENCIES, RESULTS_STATUSES
check_multiple_sites() {
    local sites=("$@")
    local total=${#sites[@]}

    # Limpa arrays de resultados
    RESULTS_URLS=()
    RESULTS_CODES=()
    RESULTS_LATENCIES=()
    RESULTS_STATUSES=()
    RESULTS_TIMESTAMPS=()

    local i=0
    for site in "${sites[@]}"; do
        i=$((i + 1))
        show_progress_bar "$i" "$total" "Verificando sites"

        check_site "$site"

        RESULTS_URLS+=("$LAST_URL")
        RESULTS_CODES+=("$LAST_HTTP_CODE")
        RESULTS_LATENCIES+=("$LAST_LATENCY")
        RESULTS_STATUSES+=("$LAST_STATUS")
        RESULTS_TIMESTAMPS+=("$LAST_TIMESTAMP")
    done

    echo "" # Nova linha após barra de progresso
}

# =============================================================================
# Exibição de Resultados
# =============================================================================

# Exibe resultado de verificação de um único site
display_result() {
    local url="${1:-$LAST_URL}"
    local status="${2:-$LAST_STATUS}"
    local http_code="${3:-$LAST_HTTP_CODE}"
    local latency="${4:-$LAST_LATENCY}"
    local timestamp="${5:-$LAST_TIMESTAMP}"

    echo ""
    show_separator
    echo ""

    # Ícone baseado no status
    local icon color
    case "$status" in
        ONLINE)
            icon="🟢"
            color="${COLOR_ONLINE}"
            ;;
        REDIRECT)
            icon="🟡"
            color="${COLOR_WARNING}"
            ;;
        OFFLINE)
            icon="🔴"
            color="${COLOR_OFFLINE}"
            ;;
        *)
            icon="🟠"
            color="${COLOR_WARNING}"
            ;;
    esac

    echo -e "  ${icon} ${BOLD}${color}${status}${RESET}"
    echo ""
    echo -e "  ${COLOR_INFO}URL:${RESET}        $url"
    echo -e "  ${COLOR_INFO}HTTP:${RESET}       ${http_code} — $(describe_http_code "$http_code")"
    echo -e "  ${COLOR_INFO}Latência:${RESET}   $(format_time "$latency")"
    echo -e "  ${COLOR_INFO}Verificado:${RESET} $timestamp"
    echo ""
    show_separator
}

# Exibe tabela com resultados de múltiplos sites
display_results_table() {
    show_table_header "URL" "STATUS" "HTTP" "LATÊNCIA"

    local i
    for i in "${!RESULTS_URLS[@]}"; do
        show_table_row \
            "${RESULTS_URLS[$i]}" \
            "${RESULTS_STATUSES[$i]}" \
            "${RESULTS_CODES[$i]}" \
            "$(format_time "${RESULTS_LATENCIES[$i]}")"
    done

    echo ""

    # Resumo
    local total=${#RESULTS_URLS[@]}
    local online=0
    local offline=0
    for status in "${RESULTS_STATUSES[@]}"; do
        case "$status" in
            ONLINE)  online=$((online + 1)) ;;
            OFFLINE) offline=$((offline + 1)) ;;
        esac
    done

    echo -e "  ${COLOR_INFO}Resumo:${RESET} ${COLOR_ONLINE}${online} online${RESET} | ${COLOR_OFFLINE}${offline} offline${RESET} | ${DIM}${total} total${RESET}"
}

# =============================================================================
# Interação com o Usuário
# =============================================================================

# Modo interativo: verificar site único
interactive_check_single() {
    local url
    url=$(prompt_input "Digite a URL do site (ex: google.com)")
    url=$(sanitize_input "$url")

    if [[ -z "$url" ]]; then
        show_error "URL não pode ser vazia."
        return 1
    fi

    echo ""
    show_loading "Verificando ${url}..." &
    local spinner_pid=$!

    check_site "$url"

    stop_loading "$spinner_pid"
    display_result

    # Armazena resultado nos arrays para exportação de relatório (opção 7)
    RESULTS_URLS+=("$LAST_URL")
    RESULTS_CODES+=("$LAST_HTTP_CODE")
    RESULTS_LATENCIES+=("$LAST_LATENCY")
    RESULTS_STATUSES+=("$LAST_STATUS")
    RESULTS_TIMESTAMPS+=("$LAST_TIMESTAMP")
}

# Modo interativo: verificar múltiplos sites
interactive_check_multiple() {
    local sites=()

    show_info "Digite as URLs (uma por linha). Linha vazia para finalizar:"
    echo ""

    while true; do
        local url
        read -r -p "  ${COLOR_ACCENT}+${RESET} URL: " url
        url=$(sanitize_input "$url")

        if [[ -z "$url" ]]; then
            break
        fi

        sites+=("$url")
    done

    if [[ ${#sites[@]} -eq 0 ]]; then
        show_error "Nenhuma URL informada."
        return 1
    fi

    echo ""
    show_info "Verificando ${#sites[@]} site(s)..."
    echo ""

    check_multiple_sites "${sites[@]}"
    display_results_table
}
