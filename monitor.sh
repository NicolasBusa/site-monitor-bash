#!/bin/bash
# =============================================================================
#
#   ███████╗██╗████████╗███████╗    ███╗   ███╗ ██████╗ ███╗   ██╗
#   ██╔════╝██║╚══██╔══╝██╔════╝    ████╗ ████║██╔═══██╗████╗  ██║
#   ███████╗██║   ██║   █████╗      ██╔████╔██║██║   ██║██╔██╗ ██║
#   ╚════██║██║   ██║   ██╔══╝      ██║╚██╔╝██║██║   ██║██║╚██╗██║
#   ███████║██║   ██║   ███████╗    ██║ ╚═╝ ██║╚██████╔╝██║ ╚████║
#   ╚══════╝╚═╝   ╚═╝   ╚══════╝    ╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝
#
#   Verificação de Sites
#   Desenvolvido por: Nicolas Busa de Araujo, Sofia Barros Lopes, Gleyce Kelly
#   Paradigmas de Linguagens de Programação — 2026
#
# =============================================================================
set -uo pipefail

# Diretório raiz do script (para source relativo)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# =============================================================================
# Source dos Módulos
# =============================================================================

source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/ui.sh"
source "$SCRIPT_DIR/lib/checker.sh"
source "$SCRIPT_DIR/lib/watcher.sh"
source "$SCRIPT_DIR/lib/notifier.sh"
source "$SCRIPT_DIR/lib/reporter.sh"

# =============================================================================
# Versão
# =============================================================================
VERSION="1.0.0"

# =============================================================================
# Funções de Ajuda (CLI)
# =============================================================================

# Exibe ajuda para uso via linha de comando
show_help() {
    echo ""
    echo -e "${BOLD}Site Monitor v${VERSION}${RESET} — Verificação de Sites"
    echo ""
    echo -e "${UNDERLINE}Uso:${RESET}"
    echo "  bash monitor.sh                         Modo interativo (menu)"
    echo "  bash monitor.sh --check <url>           Verificação rápida"
    echo "  bash monitor.sh --watch <url> [-i N]    Monitoramento contínuo"
    echo "  bash monitor.sh --help                  Exibe esta ajuda"
    echo "  bash monitor.sh --version               Exibe versão"
    echo ""
    echo -e "${UNDERLINE}Opções:${RESET}"
    echo "  -c, --check <url>     Verifica se o site está online"
    echo "  -w, --watch <url>     Inicia monitoramento contínuo do site"
    echo "  -i, --interval <N>    Intervalo em segundos (padrão: 30)"
    echo "  -h, --help            Exibe esta mensagem de ajuda"
    echo "  -v, --version         Exibe versão do programa"
    echo ""
    echo -e "${UNDERLINE}Exemplos:${RESET}"
    echo "  bash monitor.sh --check google.com"
    echo "  bash monitor.sh --watch github.com --interval 60"
    echo "  bash monitor.sh -c https://example.com"
    echo "  bash monitor.sh -w google.com -i 15"
    echo ""
}

# =============================================================================
# Parsing de Argumentos CLI
# =============================================================================

parse_cli_args() {
    local mode=""
    local url=""
    local interval=$DEFAULT_INTERVAL

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -c|--check)
                mode="check"
                url="${2:-}"
                shift 2
                ;;
            -w|--watch)
                mode="watch"
                url="${2:-}"
                shift 2
                ;;
            -i|--interval)
                interval="${2:-$DEFAULT_INTERVAL}"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--version)
                echo "Site Monitor v${VERSION}"
                exit 0
                ;;
            *)
                show_error "Argumento desconhecido: $1"
                show_help
                exit 1
                ;;
        esac
    done

    # Executa modo CLI
    case "$mode" in
        check)
            if [[ -z "$url" ]]; then
                show_error "URL não informada. Uso: bash monitor.sh --check <url>"
                exit 1
            fi
            check_site "$url"
            display_result
            exit 0
            ;;
        watch)
            if [[ -z "$url" ]]; then
                show_error "URL não informada. Uso: bash monitor.sh --watch <url>"
                exit 1
            fi
            start_monitoring "$url" "$interval"
            exit 0
            ;;
    esac
}

# =============================================================================
# Loop Principal do Menu
# =============================================================================

main_menu_loop() {
    while true; do
        show_banner
        show_menu

        local choice
        choice=$(prompt_choice "Escolha uma opção" 1 9)

        case "$choice" in
            1)
                # Verificar site único
                interactive_check_single
                press_enter
                ;;
            2)
                # Verificar múltiplos sites
                interactive_check_multiple
                press_enter
                ;;
            3)
                # Monitorar site único
                interactive_monitor_single
                press_enter
                ;;
            4)
                # Monitorar múltiplos sites
                interactive_monitor_multiple
                press_enter
                ;;
            5)
                # Configurar Discord Webhook
                configure_webhook
                press_enter
                ;;
            6)
                # Testar notificação Discord
                test_webhook
                press_enter
                ;;
            7)
                # Exportar relatório
                generate_report
                press_enter
                ;;
            8)
                # Ver relatórios anteriores
                list_reports
                press_enter
                ;;
            9)
                # Sair
                show_goodbye
                exit 0
                ;;
        esac
    done
}

# =============================================================================
# Tratamento de Sinais
# =============================================================================

# Saída limpa com Ctrl+C
cleanup() {
    echo ""
    show_goodbye
    exit 0
}

# Registra trap para saída limpa
trap cleanup SIGINT SIGTERM

# =============================================================================
# Ponto de Entrada
# =============================================================================

main() {
    # Verifica dependências
    if ! check_dependencies; then
        exit 1
    fi

    # Se há argumentos CLI, parse e executa
    if [[ $# -gt 0 ]]; then
        parse_cli_args "$@"
    fi

    # Modo interativo (menu)
    main_menu_loop
}

# Executa
main "$@"
