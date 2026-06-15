#!/bin/bash
# =============================================================================
# watcher.sh — Módulo de Monitoramento Contínuo
# Monitora sites em loop com detecção de mudanças de status e notificação
# =============================================================================

# Configurações padrão
DEFAULT_INTERVAL=30
MONITORING_ACTIVE=false

# Arrays associativos para rastrear status anterior de cada site
declare -A _PREVIOUS_STATUS
declare -A _SITE_CHECKS_COUNT
declare -A _SITE_DOWNS_COUNT

# =============================================================================
# Monitoramento de Site Único
# =============================================================================

# Inicia monitoramento contínuo de um único site
# Uso: start_monitoring "https://google.com" 30
start_monitoring() {
    local url="$1"
    local interval="${2:-$DEFAULT_INTERVAL}"

    url=$(normalize_url "$url")

    if ! validate_url "$url"; then
        show_error "URL inválida: $url"
        return 1
    fi

    MONITORING_ACTIVE=true
    _PREVIOUS_STATUS["$url"]=""
    _SITE_CHECKS_COUNT["$url"]=0
    _SITE_DOWNS_COUNT["$url"]=0

    # Configura trap para parar graciosamente
    trap 'stop_monitoring' SIGINT SIGTERM

    clear_screen
    show_info "Monitorando: ${BOLD}${url}${RESET}"
    show_info "Intervalo: ${interval}s | Pressione ${BOLD}Ctrl+C${RESET} para parar"
    show_separator

    while [[ "$MONITORING_ACTIVE" == true ]]; do
        check_site "$url"

        _SITE_CHECKS_COUNT["$url"]=$(( ${_SITE_CHECKS_COUNT["$url"]} + 1 ))

        # Detecta mudança de status
        local prev="${_PREVIOUS_STATUS["$url"]}"
        local curr="$LAST_STATUS"

        if [[ -n "$prev" && "$prev" != "$curr" ]]; then
            _handle_status_change "$url" "$prev" "$curr" "$LAST_HTTP_CODE" "$LAST_LATENCY"
        fi

        case "$curr" in
            ONLINE|REDIRECT) ;;
            *) _SITE_DOWNS_COUNT["$url"]=$(( ${_SITE_DOWNS_COUNT["$url"]} + 1 )) ;;
        esac

        _PREVIOUS_STATUS["$url"]="$curr"

        # Exibe dashboard atualizado
        _show_single_dashboard "$url"

        # Aguarda o intervalo (interrompível)
        local waited=0
        while [[ "$MONITORING_ACTIVE" == true && $waited -lt $interval ]]; do
            sleep 1
            waited=$((waited + 1))
        done
    done

    _show_monitoring_summary
}

# =============================================================================
# Monitoramento de Múltiplos Sites
# =============================================================================

# Inicia monitoramento contínuo de múltiplos sites
# Uso: start_monitoring_multiple 30 "https://google.com" "https://github.com"
start_monitoring_multiple() {
    local interval="${1:-$DEFAULT_INTERVAL}"
    shift
    local sites=("$@")

    if [[ ${#sites[@]} -eq 0 ]]; then
        show_error "Nenhum site para monitorar."
        return 1
    fi

    MONITORING_ACTIVE=true

    # Inicializa status de todos os sites
    for site in "${sites[@]}"; do
        site=$(normalize_url "$site")
        _PREVIOUS_STATUS["$site"]=""
        _SITE_CHECKS_COUNT["$site"]=0
        _SITE_DOWNS_COUNT["$site"]=0
    done

    # Configura trap para parar graciosamente
    trap 'stop_monitoring' SIGINT SIGTERM

    clear_screen
    show_info "Monitorando ${#sites[@]} site(s)"
    show_info "Intervalo: ${interval}s | Pressione ${BOLD}Ctrl+C${RESET} para parar"
    show_separator

    while [[ "$MONITORING_ACTIVE" == true ]]; do
        # Verifica todos os sites
        for site in "${sites[@]}"; do
            site=$(normalize_url "$site")

            if [[ "$MONITORING_ACTIVE" != true ]]; then
                break
            fi

            check_site "$site"

            _SITE_CHECKS_COUNT["$site"]=$(( ${_SITE_CHECKS_COUNT["$site"]} + 1 ))

            # Detecta mudança de status
            local prev="${_PREVIOUS_STATUS["$site"]}"
            local curr="$LAST_STATUS"

            if [[ -n "$prev" && "$prev" != "$curr" ]]; then
                _handle_status_change "$site" "$prev" "$curr" "$LAST_HTTP_CODE" "$LAST_LATENCY"
            fi

            case "$curr" in
                ONLINE|REDIRECT) ;;
                *) _SITE_DOWNS_COUNT["$site"]=$(( ${_SITE_DOWNS_COUNT["$site"]} + 1 )) ;;
            esac

            _PREVIOUS_STATUS["$site"]="$curr"
        done

        # Exibe dashboard multi-site
        _show_multi_dashboard "${sites[@]}"

        # Aguarda o intervalo (interrompível)
        local waited=0
        while [[ "$MONITORING_ACTIVE" == true && $waited -lt $interval ]]; do
            sleep 1
            waited=$((waited + 1))
        done
    done

    _show_monitoring_summary
}

# =============================================================================
# Controle de Monitoramento
# =============================================================================

# Para o monitoramento graciosamente
stop_monitoring() {
    MONITORING_ACTIVE=false
    echo ""
    show_warning "Monitoramento interrompido pelo usuário."
    # Restaura o trap padrão
    trap - SIGINT SIGTERM
}

# =============================================================================
# Dashboard de Monitoramento
# =============================================================================

# Dashboard para site único (atualiza in-place)
_show_single_dashboard() {
    local url="$1"
    local checks=${_SITE_CHECKS_COUNT["$url"]}
    local downs=${_SITE_DOWNS_COUNT["$url"]}

    # Ícone de status
    local icon color status_text
    case "$LAST_STATUS" in
        ONLINE)
            icon="🟢" color="${COLOR_ONLINE}" status_text="ONLINE"
            ;;
        OFFLINE)
            icon="🔴" color="${COLOR_OFFLINE}" status_text="OFFLINE"
            ;;
        REDIRECT)
            icon="🟡" color="${COLOR_WARNING}" status_text="REDIRECT"
            ;;
        *)
            icon="🟠" color="${COLOR_WARNING}" status_text="$LAST_STATUS"
            ;;
    esac

    echo ""
    echo -e "  ${COLOR_TITLE}╔════════════════════════════════════════════╗${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${BOLD}DASHBOARD DE MONITORAMENTO${RESET}                ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}╠════════════════════════════════════════════╣${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}                                            ${COLOR_TITLE}║${RESET}"
    printf   "  ${COLOR_TITLE}║${RESET}  ${COLOR_INFO}Site:${RESET}     %-33s${COLOR_TITLE}║${RESET}\n" "$url"
    printf   "  ${COLOR_TITLE}║${RESET}  ${COLOR_INFO}Status:${RESET}   ${color}%-33s${RESET}${COLOR_TITLE}║${RESET}\n" "${icon} ${status_text}"
    printf   "  ${COLOR_TITLE}║${RESET}  ${COLOR_INFO}HTTP:${RESET}     %-33s${COLOR_TITLE}║${RESET}\n" "$LAST_HTTP_CODE"
    printf   "  ${COLOR_TITLE}║${RESET}  ${COLOR_INFO}Latência:${RESET} %-33s${COLOR_TITLE}║${RESET}\n" "$(format_time "$LAST_LATENCY")"
    printf   "  ${COLOR_TITLE}║${RESET}  ${COLOR_INFO}Hora:${RESET}     %-33s${COLOR_TITLE}║${RESET}\n" "$LAST_TIMESTAMP"
    echo -e "  ${COLOR_TITLE}║${RESET}                                            ${COLOR_TITLE}║${RESET}"
    printf   "  ${COLOR_TITLE}║${RESET}  ${DIM}Checks: %-5s  Quedas: %-5s${RESET}             ${COLOR_TITLE}║${RESET}\n" "$checks" "$downs"
    echo -e "  ${COLOR_TITLE}║${RESET}                                            ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}╚════════════════════════════════════════════╝${RESET}"
}

# Dashboard para múltiplos sites
_show_multi_dashboard() {
    local sites=("$@")
    local timestamp
    timestamp=$(format_date)

    echo ""
    echo -e "  ${COLOR_TITLE}╔════════════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${BOLD}DASHBOARD DE MONITORAMENTO — Múltiplos Sites${RESET}                     ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${DIM}Atualizado: ${timestamp}${RESET}                                  ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}╠════════════════════════════════════════════════════════════════════╣${RESET}"

    show_table_header "URL" "STATUS" "HTTP" "LATÊNCIA"

    local total_online=0
    local total_offline=0

    for site in "${sites[@]}"; do
        site=$(normalize_url "$site")
        local status="${_PREVIOUS_STATUS["$site"]}"
        local checks=${_SITE_CHECKS_COUNT["$site"]}

        # Busca último resultado para este site
        check_site "$site" 2>/dev/null

        show_table_row "$site" "$LAST_STATUS" "$LAST_HTTP_CODE" "$(format_time "$LAST_LATENCY")"

        case "$LAST_STATUS" in
            ONLINE)  total_online=$((total_online + 1)) ;;
            OFFLINE) total_offline=$((total_offline + 1)) ;;
        esac
    done

    echo ""
    echo -e "  ${COLOR_INFO}Resumo:${RESET} ${COLOR_ONLINE}${total_online} online${RESET} | ${COLOR_OFFLINE}${total_offline} offline${RESET} | ${DIM}${#sites[@]} total${RESET}"
    echo -e "  ${COLOR_TITLE}╚════════════════════════════════════════════════════════════════════╝${RESET}"
}

# =============================================================================
# Handlers de Mudança de Status
# =============================================================================

# Trata mudanças de status (ONLINE → qualquer erro e vice-versa)
_handle_status_change() {
    local url="$1"
    local prev_status="$2"
    local curr_status="$3"
    local http_code="$4"
    local latency="$5"

    # Verifica se o status atual indica problema (qualquer coisa que não seja ONLINE ou REDIRECT)
    local is_down=false
    case "$curr_status" in
        ONLINE|REDIRECT) is_down=false ;;
        *)               is_down=true  ;;
    esac

    # Verifica se o status anterior era problemático
    local was_down=false
    case "$prev_status" in
        ONLINE|REDIRECT) was_down=false ;;
        *)               was_down=true  ;;
    esac

    if [[ "$is_down" == true ]]; then
        # Site caiu ou apresentou erro
        show_error "ALERTA: ${url} mudou de ${prev_status} → ${curr_status}!"

        # Notifica via Discord
        send_discord_notification "$url" "$curr_status" "$http_code" "$latency"

        # Beep sonoro (se terminal suportar)
        printf '\a' 2>/dev/null

    elif [[ "$curr_status" == "ONLINE" && "$was_down" == true ]]; then
        # Site voltou ao normal
        show_success "RECUPERADO: ${url} está online novamente!"

        # Notifica recuperação via Discord
        send_recovery_notification "$url" "$http_code" "$latency"
    fi
}

# =============================================================================
# Resumo do Monitoramento
# =============================================================================

# Exibe resumo após parar o monitoramento
_show_monitoring_summary() {
    echo ""
    show_separator "═"
    echo -e "  ${BOLD}📊 Resumo do Monitoramento${RESET}"
    show_separator

    for url in "${!_SITE_CHECKS_COUNT[@]}"; do
        local checks=${_SITE_CHECKS_COUNT["$url"]}
        local downs=${_SITE_DOWNS_COUNT["$url"]}
        local uptime=100

        if [[ $checks -gt 0 ]]; then
            uptime=$(( (checks - downs) * 100 / checks ))
        fi

        echo -e "  ${COLOR_INFO}${url}${RESET}"
        echo -e "    Verificações: ${checks} | Quedas: ${downs} | Uptime: ${BOLD}${uptime}%${RESET}"
    done

    echo ""
    show_separator "═"
}

# =============================================================================
# Interação com o Usuário
# =============================================================================

# Modo interativo: monitorar site único
interactive_monitor_single() {
    local url
    url=$(prompt_input "Digite a URL do site para monitorar")
    url=$(sanitize_input "$url")

    if [[ -z "$url" ]]; then
        show_error "URL não pode ser vazia."
        return 1
    fi

    local interval
    interval=$(prompt_input "Intervalo entre verificações em segundos (padrão: 30)")
    interval=$(sanitize_input "$interval")
    interval="${interval:-$DEFAULT_INTERVAL}"

    # Valida que intervalo é um número
    if ! [[ "$interval" =~ ^[0-9]+$ ]]; then
        show_warning "Intervalo inválido, usando padrão: ${DEFAULT_INTERVAL}s"
        interval=$DEFAULT_INTERVAL
    fi

    start_monitoring "$url" "$interval"
}

# Modo interativo: monitorar múltiplos sites
interactive_monitor_multiple() {
    local sites=()

    show_info "Digite as URLs para monitorar (uma por linha). Linha vazia para finalizar:"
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

    local interval
    interval=$(prompt_input "Intervalo entre verificações em segundos (padrão: 30)")
    interval=$(sanitize_input "$interval")
    interval="${interval:-$DEFAULT_INTERVAL}"

    if ! [[ "$interval" =~ ^[0-9]+$ ]]; then
        show_warning "Intervalo inválido, usando padrão: ${DEFAULT_INTERVAL}s"
        interval=$DEFAULT_INTERVAL
    fi

    start_monitoring_multiple "$interval" "${sites[@]}"
}
