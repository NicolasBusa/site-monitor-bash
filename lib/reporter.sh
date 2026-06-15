#!/bin/bash
# =============================================================================
# reporter.sh — Módulo de Exportação de Relatórios
# Gera relatórios em formato CSV e TXT com dados de verificação de sites
# =============================================================================

# Diretório padrão para relatórios
REPORTS_DIR=""

# =============================================================================
# Inicialização
# =============================================================================

# Retorna e garante o diretório de relatórios
_get_reports_dir() {
    local project_dir
    project_dir=$(get_project_dir)
    REPORTS_DIR="${project_dir}/reports"
    ensure_dir "$REPORTS_DIR"
    echo "$REPORTS_DIR"
}

# =============================================================================
# Exportação CSV
# =============================================================================

# Exporta resultados para arquivo CSV
# Uso: export_csv
# Usa os dados de RESULTS_* arrays do checker.sh
export_csv() {
    local reports_dir
    reports_dir=$(_get_reports_dir)
    local filename="${reports_dir}/report_$(format_date_filename).csv"

    # Escreve cabeçalho
    echo "URL,Codigo_HTTP,Latencia_s,Status,Data_Hora" > "$filename"

    # Escreve dados
    local i
    for i in "${!RESULTS_URLS[@]}"; do
        echo "${RESULTS_URLS[$i]},${RESULTS_CODES[$i]},${RESULTS_LATENCIES[$i]},${RESULTS_STATUSES[$i]},${RESULTS_TIMESTAMPS[$i]}" >> "$filename"
    done

    show_success "Relatório CSV salvo: ${filename}"
    echo -e "  ${DIM}Total de registros: ${#RESULTS_URLS[@]}${RESET}"

    return 0
}

# =============================================================================
# Exportação TXT
# =============================================================================

# Exporta resultados para arquivo TXT formatado
# Uso: export_txt
# Usa os dados de RESULTS_* arrays do checker.sh
export_txt() {
    local reports_dir
    reports_dir=$(_get_reports_dir)
    local filename="${reports_dir}/report_$(format_date_filename).txt"
    local timestamp
    timestamp=$(format_date)

    # Escreve relatório formatado
    {
        echo "╔══════════════════════════════════════════════════════════════════════════╗"
        echo "║                    RELATÓRIO DE VERIFICAÇÃO DE SITES                    ║"
        echo "║                          Site Monitor v1.0                              ║"
        echo "╠══════════════════════════════════════════════════════════════════════════╣"
        echo "║ Data: ${timestamp}                                               ║"
        echo "║ Total de sites verificados: ${#RESULTS_URLS[@]}                                        ║"
        echo "╚══════════════════════════════════════════════════════════════════════════╝"
        echo ""
        printf "%-40s %-12s %-8s %-12s %-20s\n" "URL" "STATUS" "HTTP" "LATÊNCIA" "DATA/HORA"
        printf "%-40s %-12s %-8s %-12s %-20s\n" \
            "────────────────────────────────────────" \
            "────────────" \
            "────────" \
            "────────────" \
            "────────────────────"

        local i
        for i in "${!RESULTS_URLS[@]}"; do
            printf "%-40s %-12s %-8s %-12s %-20s\n" \
                "${RESULTS_URLS[$i]}" \
                "${RESULTS_STATUSES[$i]}" \
                "${RESULTS_CODES[$i]}" \
                "$(format_time "${RESULTS_LATENCIES[$i]}")" \
                "${RESULTS_TIMESTAMPS[$i]}"
        done

        echo ""
        echo "──────────────────────────────────────────────────────────────────────────"

        # Calcula estatísticas
        local total=${#RESULTS_URLS[@]}
        local online=0
        local offline=0
        for status in "${RESULTS_STATUSES[@]}"; do
            case "$status" in
                ONLINE)  online=$((online + 1)) ;;
                OFFLINE) offline=$((offline + 1)) ;;
            esac
        done

        echo ""
        echo "RESUMO:"
        echo "  Total:   ${total}"
        echo "  Online:  ${online}"
        echo "  Offline: ${offline}"
        if [[ $total -gt 0 ]]; then
            echo "  Uptime:  $(( online * 100 / total ))%"
        fi

        # Calcula latência média
        if [[ $total -gt 0 ]]; then
            local all_latencies=""
            for lat in "${RESULTS_LATENCIES[@]}"; do
                all_latencies+="$lat "
            done
            local avg
            avg=$(average "$all_latencies")
            echo "  Latência média: $(format_time "$avg")"
        fi

        echo ""
        echo "──────────────────────────────────────────────────────────────────────────"
        echo "Gerado por Site Monitor — Verificação de Sites"
        echo "Integrantes: Nicolas Busa de Araujo, Sofia Barros Lopes, Gleyce Kelly"
        echo "──────────────────────────────────────────────────────────────────────────"

    } > "$filename"

    show_success "Relatório TXT salvo: ${filename}"
    echo -e "  ${DIM}Total de registros: ${#RESULTS_URLS[@]}${RESET}"

    return 0
}

# =============================================================================
# Geração de Relatório (Interativo)
# =============================================================================

# Modo interativo: gera relatório perguntando formato ao usuário
generate_report() {
    # Verifica se há dados para exportar
    if [[ ${#RESULTS_URLS[@]} -eq 0 ]]; then
        show_warning "Nenhum dado de verificação disponível."
        echo ""
        show_info "Primeiro, verifique alguns sites (opções 1 ou 2 do menu)."
        show_info "Depois, volte aqui para exportar o relatório."
        return 1
    fi

    echo ""
    show_info "Dados disponíveis: ${#RESULTS_URLS[@]} site(s) verificado(s)"
    echo ""
    echo -e "  ${COLOR_MENU_NUM}[1]${RESET} 📄 Exportar como CSV"
    echo -e "  ${COLOR_MENU_NUM}[2]${RESET} 📝 Exportar como TXT"
    echo -e "  ${COLOR_MENU_NUM}[3]${RESET} 📦 Exportar ambos (CSV + TXT)"
    echo ""

    local choice
    choice=$(prompt_choice "Escolha o formato" 1 3)

    case "$choice" in
        1) export_csv ;;
        2) export_txt ;;
        3)
            export_csv
            export_txt
            ;;
    esac
}

# =============================================================================
# Listagem de Relatórios
# =============================================================================

# Lista relatórios existentes no diretório de reports
list_reports() {
    local reports_dir
    reports_dir=$(_get_reports_dir)

    echo ""
    show_info "Relatórios em: ${reports_dir}"
    show_separator

    # Conta arquivos no diretório
    local count=0
    local files=()

    if [[ -d "$reports_dir" ]]; then
        while IFS= read -r -d '' file; do
            files+=("$file")
            count=$((count + 1))
        done < <(find "$reports_dir" -maxdepth 1 -type f \( -name "*.csv" -o -name "*.txt" \) -print0 2>/dev/null | sort -z)
    fi

    if [[ $count -eq 0 ]]; then
        show_warning "Nenhum relatório encontrado."
        echo -e "  ${DIM}Exporte um relatório usando a opção 7 do menu.${RESET}"
        return 0
    fi

    echo ""
    printf "  ${COLOR_HEADER}%-5s %-40s %-10s %-15s${RESET}\n" "#" "ARQUIVO" "FORMATO" "TAMANHO"
    echo -e "  ${DIM}$(printf '%-5s %-40s %-10s %-15s' '─────' '────────────────────────────────────────' '──────────' '───────────────')${RESET}"

    local idx=1
    for file in "${files[@]}"; do
        local basename
        basename=$(basename "$file")
        local ext="${basename##*.}"
        local size
        size=$(du -h "$file" 2>/dev/null | awk '{print $1}')
        local format_label

        case "$ext" in
            csv) format_label="CSV" ;;
            txt) format_label="TXT" ;;
            *)   format_label="$ext" ;;
        esac

        printf "  %-5s %-40s %-10s %-15s\n" "[$idx]" "$basename" "$format_label" "$size"
        idx=$((idx + 1))
    done

    echo ""
    echo -e "  ${DIM}Total: ${count} relatório(s)${RESET}"

    # Opção para visualizar um relatório
    if confirm "Deseja visualizar algum relatório?"; then
        local file_choice
        file_choice=$(prompt_choice "Número do relatório" 1 "$count")
        local selected_file="${files[$((file_choice - 1))]}"

        echo ""
        show_separator
        echo -e "  ${BOLD}Conteúdo de: $(basename "$selected_file")${RESET}"
        show_separator
        echo ""
        cat "$selected_file"
        echo ""
        show_separator
    fi
}
