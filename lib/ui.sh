#!/bin/bash
# =============================================================================
# ui.sh — Interface Visual do Site Monitor
# Módulo de renderização TUI com cores ANSI, ASCII art, menus e formatação
# =============================================================================

# =============================================================================
# Definição de Cores (via tput para portabilidade)
# =============================================================================

# Cores de texto
if [[ -t 1 ]] && check_command "tput" 2>/dev/null; then
    RED=$(tput setaf 1)
    GREEN=$(tput setaf 2)
    YELLOW=$(tput setaf 3)
    BLUE=$(tput setaf 4)
    MAGENTA=$(tput setaf 5)
    CYAN=$(tput setaf 6)
    WHITE=$(tput setaf 7)
    BOLD=$(tput bold)
    DIM=$(tput dim)
    RESET=$(tput sgr0)
    UNDERLINE=$(tput smul)
    COLS=$(tput cols)
else
    # Fallback para escape codes ANSI se tput não disponível
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    BLUE='\033[0;34m'
    MAGENTA='\033[0;35m'
    CYAN='\033[0;36m'
    WHITE='\033[0;37m'
    BOLD='\033[1m'
    DIM='\033[2m'
    RESET='\033[0m'
    UNDERLINE='\033[4m'
    COLS=80
fi

# Cores semânticas
COLOR_ONLINE="${GREEN}"
COLOR_OFFLINE="${RED}"
COLOR_WARNING="${YELLOW}"
COLOR_INFO="${CYAN}"
COLOR_ACCENT="${BLUE}"
COLOR_TITLE="${BOLD}${CYAN}"
COLOR_SUBTITLE="${DIM}${WHITE}"
COLOR_MENU_NUM="${BOLD}${CYAN}"
COLOR_MENU_TEXT="${WHITE}"
COLOR_HEADER="${BOLD}${WHITE}"

# =============================================================================
# Banner e Header
# =============================================================================

# Exibe o banner principal do projeto com título e integrantes
show_banner() {
    clear_screen

    local width=${COLS:-80}
    if [[ $width -gt 80 ]]; then
        width=80
    fi

    echo ""
    center_text "${COLOR_ACCENT}${BOLD}╔═══════════════════════════════════════════════════════╗${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║                                                       ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ███╗   ██╗ ███████╗  ██████╗              ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ████╗  ██║ ██╔════╝ ██╔════╝              ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ██╔██╗ ██║ ███████╗ ██║  ███╗             ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ██║╚██╗██║ ╚════██║ ██║   ██║             ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ██║ ╚████║ ███████║ ╚██████╔╝             ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║             ╚═╝  ╚═══╝ ╚══════╝  ╚═════╝              ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}║                                                       ║${RESET}"
    center_text "${COLOR_ACCENT}${BOLD}╚═══════════════════════════════════════════════════════╝${RESET}"

    # Título do projeto
    echo ""
    center_text "${COLOR_TITLE}═══════════ Verificação de Sites ═══════════${RESET}"
    echo ""

    # Nomes dos integrantes
    center_text "${COLOR_SUBTITLE}Desenvolvido por:${RESET}"
    center_text "${WHITE}${BOLD}Nicolas Busa de Araujo${RESET}"
    center_text "${WHITE}${BOLD}Sofia Barros Lopes${RESET}"
    center_text "${WHITE}${BOLD}Gleyce Kelly${RESET}"
    echo ""
    show_separator
}

# =============================================================================
# Menu Principal
# =============================================================================

# Exibe o menu principal com opções numeradas e cores
show_menu() {
    echo ""
    echo -e "  ${COLOR_TITLE}╔═══════════════════════════════════════╗${RESET}"
    echo -e "  ${COLOR_TITLE}║          MENU PRINCIPAL               ║${RESET}"
    echo -e "  ${COLOR_TITLE}╠═══════════════════════════════════════╣${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}                                       ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[1]${RESET} ${COLOR_MENU_TEXT}🔍 Verificar site único${RESET}         ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[2]${RESET} ${COLOR_MENU_TEXT}🔍 Verificar múltiplos sites${RESET}    ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[3]${RESET} ${COLOR_MENU_TEXT}📡 Monitorar site${RESET}               ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[4]${RESET} ${COLOR_MENU_TEXT}📡 Monitorar múltiplos sites${RESET}    ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[5]${RESET} ${COLOR_MENU_TEXT}⚙️  Configurar Discord Webhook${RESET}  ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[6]${RESET} ${COLOR_MENU_TEXT}🧪 Testar notificação Discord${RESET}   ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[7]${RESET} ${COLOR_MENU_TEXT}📊 Exportar relatório${RESET}           ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[8]${RESET} ${COLOR_MENU_TEXT}📁 Ver relatórios anteriores${RESET}    ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}  ${COLOR_MENU_NUM}[9]${RESET} ${COLOR_MENU_TEXT}❌ Sair${RESET}                         ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}║${RESET}                                       ${COLOR_TITLE}║${RESET}"
    echo -e "  ${COLOR_TITLE}╚═══════════════════════════════════════╝${RESET}"
    echo ""
}

# =============================================================================
# Separadores e Formatação
# =============================================================================

# Linha divisória estilizada
show_separator() {
    local char="${1:-─}"
    local width=${COLS:-80}
    if [[ $width -gt 80 ]]; then
        width=80
    fi
    echo -e "  ${DIM}${COLOR_ACCENT}$(printf '%*s' "$width" '' | tr ' ' "$char")${RESET}"
}

# Centraliza texto no terminal
center_text() {
    local text="$1"
    # Remove códigos ANSI para calcular comprimento real
    local clean_text
    clean_text=$(echo -e "$text" | sed 's/\x1b\[[0-9;]*m//g' | tr -d '[:cntrl:]')
    local text_len=${#clean_text}
    local width=${COLS:-80}
    if [[ $width -gt 80 ]]; then
        width=80
    fi
    local padding=$(( (width - text_len) / 2 ))
    if [[ $padding -lt 0 ]]; then
        padding=0
    fi
    printf "%${padding}s" ""
    echo -e "$text"
}

# =============================================================================
# Mensagens de Status
# =============================================================================

# Mensagem de sucesso (verde)
show_success() {
    local msg="$1"
    echo -e "  ${COLOR_ONLINE}✔ ${msg}${RESET}"
}

# Mensagem de erro (vermelho)
show_error() {
    local msg="$1"
    echo -e "  ${COLOR_OFFLINE}✖ ${msg}${RESET}" >&2
}

# Mensagem de aviso (amarelo)
show_warning() {
    local msg="$1"
    echo -e "  ${COLOR_WARNING}⚠ ${msg}${RESET}"
}

# Mensagem informativa (cyan)
show_info() {
    local msg="$1"
    echo -e "  ${COLOR_INFO}ℹ ${msg}${RESET}"
}

# =============================================================================
# Animações
# =============================================================================

# Exibe spinner de loading (roda em background)
# Uso: show_loading "Verificando..." & SPINNER_PID=$!
#      ... operação ...
#      stop_loading $SPINNER_PID
show_loading() {
    local msg="${1:-Carregando...}"
    local spinner_chars=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0

    # Esconde cursor
    tput civis 2>/dev/null

    while true; do
        printf "\r  ${COLOR_INFO}${spinner_chars[$i]} ${msg}${RESET}  "
        i=$(( (i + 1) % ${#spinner_chars[@]} ))
        sleep 0.1
    done
}

# Para o spinner de loading
stop_loading() {
    local pid="$1"
    if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
        kill "$pid" 2>/dev/null
        wait "$pid" 2>/dev/null
    fi
    # Mostra cursor novamente
    tput cnorm 2>/dev/null
    printf "\r%80s\r" ""
}

# Barra de progresso visual
# Uso: show_progress_bar 3 10 "Verificando sites"
show_progress_bar() {
    local current="$1"
    local total="$2"
    local label="${3:-Progresso}"
    local bar_width=40
    local filled=$(( current * bar_width / total ))
    local empty=$(( bar_width - filled ))
    local percentage=$(( current * 100 / total ))

    printf "\r  ${COLOR_INFO}${label}: ${RESET}["
    printf "${COLOR_ONLINE}%${filled}s${RESET}" '' | tr ' ' '█'
    printf "${DIM}%${empty}s${RESET}" '' | tr ' ' '░'
    printf "] ${BOLD}${percentage}%%${RESET} (${current}/${total})  "
}

# =============================================================================
# Tabelas
# =============================================================================

# Exibe cabeçalho de tabela formatado
# Uso: show_table_header "URL" "STATUS" "HTTP" "LATÊNCIA"
show_table_header() {
    echo ""
    printf "  ${COLOR_HEADER}%-40s %-12s %-8s %-12s${RESET}\n" "$1" "$2" "$3" "$4"
    echo -e "  ${DIM}$(printf '%-40s %-12s %-8s %-12s' '────────────────────────────────────────' '────────────' '────────' '────────────')${RESET}"
}

# Exibe linha de tabela com cores baseadas no status
# Uso: show_table_row "https://google.com" "ONLINE" "200" "0.234s"
show_table_row() {
    local url="$1"
    local status="$2"
    local http_code="$3"
    local latency="$4"

    # Trunca URL se muito longa
    if [[ ${#url} -gt 38 ]]; then
        url="${url:0:35}..."
    fi

    # Cor baseada no status
    local status_color
    case "$status" in
        ONLINE)     status_color="${COLOR_ONLINE}" ;;
        OFFLINE)    status_color="${COLOR_OFFLINE}" ;;
        REDIRECT)   status_color="${COLOR_WARNING}" ;;
        *)          status_color="${COLOR_WARNING}" ;;
    esac

    printf "  %-40s ${status_color}%-12s${RESET} %-8s %-12s\n" "$url" "$status" "$http_code" "$latency"
}

# =============================================================================
# Input do Usuário
# =============================================================================

# Solicita entrada do usuário com prompt estilizado
# Uso: user_input=$(prompt_input "Digite a URL")
prompt_input() {
    local msg="$1"
    local input
    echo ""
    read -r -p "  ${COLOR_INFO}▸${RESET} ${msg}: " input
    echo "$input"
}

# Solicita confirmação (S/n)
# Uso: if confirm "Deseja continuar?"; then ...
confirm() {
    local msg="$1"
    local response
    echo ""
    read -r -p "  ${COLOR_WARNING}?${RESET} ${msg} [S/n]: " response
    case "$response" in
        [nN]|[nN][aãAÃ][oO]) return 1 ;;
        *) return 0 ;;
    esac
}

# Solicita escolha numérica
# Uso: choice=$(prompt_choice "Escolha uma opção" 1 9)
prompt_choice() {
    local msg="$1"
    local min="$2"
    local max="$3"
    local choice

    while true; do
        read -r -p "  ${COLOR_ACCENT}▸${RESET} ${msg} [${min}-${max}]: " choice
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge "$min" ]] && [[ "$choice" -le "$max" ]]; then
            echo "$choice"
            return 0
        fi
        show_error "Opção inválida. Digite um número entre ${min} e ${max}."
    done
}

# Aguarda o usuário pressionar Enter para continuar
press_enter() {
    echo ""
    read -r -p "  ${DIM}Pressione Enter para continuar...${RESET}" _
}

# =============================================================================
# Utilitários de Tela
# =============================================================================

# Limpa a tela
clear_screen() {
    if check_command "tput" 2>/dev/null; then
        tput clear
    else
        clear 2>/dev/null || printf '\033[2J\033[H'
    fi
}

# Exibe mensagem de saída estilizada
show_goodbye() {
    echo ""
    show_separator "═"
    echo ""
    center_text "${COLOR_ACCENT}${BOLD}Obrigado por usar o Site Monitor!${RESET}"
    center_text "${COLOR_SUBTITLE}Desenvolvido para Paradigmas de Linguagens de Programação${RESET}"
    echo ""
    show_separator "═"
    echo ""
}
