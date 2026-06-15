#!/bin/bash
# =============================================================================
# install.sh — Script de Instalação do Site Monitor
# Verifica dependências, configura permissões e prepara o ambiente
# Compatível com: Linux nativo, WSL (Windows Subsystem for Linux)
# =============================================================================
set -uo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# Diretório do script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# =============================================================================
# Funções de Output
# =============================================================================

log_info()    { echo -e "  ${CYAN}ℹ${NC}  $1"; }
log_success() { echo -e "  ${GREEN}✔${NC}  $1"; }
log_warning() { echo -e "  ${YELLOW}⚠${NC}  $1"; }
log_error()   { echo -e "  ${RED}✖${NC}  $1" >&2; }
log_step()    { echo -e "\n  ${BOLD}${CYAN}▸ $1${NC}"; }

# =============================================================================
# Banner de Instalação
# =============================================================================

show_install_banner() {
    echo ""
    echo -e "${BOLD}${CYAN}"
    echo "  ╔══════════════════════════════════════════════╗"
    echo "  ║        Site Monitor — Instalação             ║"
    echo "  ║    Verificação de Sites v1.0.0               ║"
    echo "  ╚══════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# =============================================================================
# Detecção de Sistema
# =============================================================================

detect_system() {
    log_step "Detectando sistema operacional..."

    OS_TYPE="unknown"
    PKG_MANAGER="unknown"
    IS_WSL=false

    # Detecta WSL
    if grep -qi microsoft /proc/version 2>/dev/null; then
        OS_TYPE="linux"
        IS_WSL=true
        log_info "Ambiente: ${BOLD}WSL (Windows Subsystem for Linux)${NC}"
    elif [[ "$(uname)" == "Linux" ]]; then
        OS_TYPE="linux"
        log_info "Ambiente: ${BOLD}Linux nativo${NC}"
    elif [[ "$(uname)" == "Darwin" ]]; then
        OS_TYPE="macos"
        log_info "Ambiente: ${BOLD}macOS${NC}"
    else
        log_warning "Sistema não reconhecido: $(uname)"
    fi

    # Detecta gerenciador de pacotes
    if command -v apt-get &>/dev/null; then
        PKG_MANAGER="apt"
        log_info "Gerenciador de pacotes: ${BOLD}apt (Debian/Ubuntu)${NC}"
    elif command -v dnf &>/dev/null; then
        PKG_MANAGER="dnf"
        log_info "Gerenciador de pacotes: ${BOLD}dnf (Fedora)${NC}"
    elif command -v yum &>/dev/null; then
        PKG_MANAGER="yum"
        log_info "Gerenciador de pacotes: ${BOLD}yum (CentOS/RHEL)${NC}"
    elif command -v pacman &>/dev/null; then
        PKG_MANAGER="pacman"
        log_info "Gerenciador de pacotes: ${BOLD}pacman (Arch)${NC}"
    elif command -v brew &>/dev/null; then
        PKG_MANAGER="brew"
        log_info "Gerenciador de pacotes: ${BOLD}Homebrew (macOS)${NC}"
    else
        log_warning "Gerenciador de pacotes não detectado"
    fi

    # Detecta versão do Bash
    local bash_version="${BASH_VERSION%%(*}"
    log_info "Bash versão: ${BOLD}${bash_version}${NC}"

    local bash_major="${BASH_VERSINFO[0]}"
    if [[ "$bash_major" -lt 4 ]]; then
        log_error "Bash 4+ é necessário! Versão atual: ${bash_version}"
        log_info "Atualize o Bash: sudo apt-get install bash (ou equivalente)"
        return 1
    fi
}

# =============================================================================
# Instalação de Dependências
# =============================================================================

install_package() {
    local package="$1"
    local display_name="${2:-$package}"

    log_info "Instalando ${display_name}..."

    case "$PKG_MANAGER" in
        apt)
            sudo apt-get update -qq 2>/dev/null
            sudo apt-get install -y -qq "$package" 2>/dev/null
            ;;
        dnf)
            sudo dnf install -y -q "$package" 2>/dev/null
            ;;
        yum)
            sudo yum install -y -q "$package" 2>/dev/null
            ;;
        pacman)
            sudo pacman -S --noconfirm --quiet "$package" 2>/dev/null
            ;;
        brew)
            brew install "$package" 2>/dev/null
            ;;
        *)
            log_error "Não foi possível instalar ${display_name} automaticamente."
            log_info "Instale manualmente: ${display_name}"
            return 1
            ;;
    esac

    if [[ $? -eq 0 ]]; then
        log_success "${display_name} instalado com sucesso!"
    else
        log_error "Falha ao instalar ${display_name}"
        return 1
    fi
}

check_and_install_dependencies() {
    log_step "Verificando dependências..."

    local all_ok=true

    # Verifica curl
    if command -v curl &>/dev/null; then
        log_success "curl $(curl --version 2>/dev/null | head -n1 | awk '{print $2}') — encontrado"
    else
        log_warning "curl não encontrado"
        if confirm_install "curl"; then
            install_package "curl" "curl"
        else
            all_ok=false
        fi
    fi

    # Verifica tput (ncurses)
    if command -v tput &>/dev/null; then
        log_success "tput (ncurses) — encontrado"
    else
        log_warning "tput não encontrado"
        local ncurses_pkg="ncurses-bin"
        case "$PKG_MANAGER" in
            yum|dnf) ncurses_pkg="ncurses" ;;
            pacman)  ncurses_pkg="ncurses" ;;
            brew)    ncurses_pkg="ncurses" ;;
        esac
        if confirm_install "tput (ncurses)"; then
            install_package "$ncurses_pkg" "ncurses (tput)"
        else
            all_ok=false
        fi
    fi

    if [[ "$all_ok" == true ]]; then
        log_success "Todas as dependências estão instaladas!"
    else
        log_warning "Algumas dependências estão faltando. O programa pode não funcionar corretamente."
    fi
}

# Pergunta ao usuário se quer instalar
confirm_install() {
    local name="$1"
    local response
    read -r -p "  ${YELLOW}?${NC} Deseja instalar ${name}? [S/n]: " response
    case "$response" in
        [nN]|[nN][aãAÃ][oO]) return 1 ;;
        *) return 0 ;;
    esac
}

# =============================================================================
# Configuração de Permissões
# =============================================================================

setup_permissions() {
    log_step "Configurando permissões de execução..."

    # Script principal
    chmod +x "$SCRIPT_DIR/monitor.sh" 2>/dev/null && \
        log_success "monitor.sh — permissão de execução definida" || \
        log_warning "monitor.sh — falha ao definir permissão"

    # Scripts de biblioteca
    if [[ -d "$SCRIPT_DIR/lib" ]]; then
        for script in "$SCRIPT_DIR"/lib/*.sh; do
            if [[ -f "$script" ]]; then
                chmod +x "$script" 2>/dev/null
            fi
        done
        log_success "lib/*.sh — permissões de execução definidas"
    fi

    # Script de instalação
    chmod +x "$SCRIPT_DIR/install.sh" 2>/dev/null
}

# =============================================================================
# Criação de Diretórios e Configuração
# =============================================================================

setup_directories() {
    log_step "Criando diretórios necessários..."

    # Diretório de relatórios
    mkdir -p "$SCRIPT_DIR/reports" 2>/dev/null
    log_success "reports/ — diretório criado"

    # Diretório de config
    mkdir -p "$SCRIPT_DIR/config" 2>/dev/null
    log_success "config/ — diretório criado"

    # Copia config de exemplo se não existe
    if [[ ! -f "$SCRIPT_DIR/config/discord.conf" ]]; then
        if [[ -f "$SCRIPT_DIR/config/discord.conf.example" ]]; then
            cp "$SCRIPT_DIR/config/discord.conf.example" "$SCRIPT_DIR/config/discord.conf"
            log_success "discord.conf — criado a partir do template"
            log_info "Configure o webhook: edite config/discord.conf"
        fi
    else
        log_info "discord.conf — já existe (mantido)"
    fi
}

# =============================================================================
# Correção de Line Endings (WSL)
# =============================================================================

fix_line_endings() {
    if [[ "$IS_WSL" == true ]]; then
        log_step "Corrigindo line endings para Unix (LF)..."

        # Verifica se dos2unix está disponível
        if command -v dos2unix &>/dev/null; then
            find "$SCRIPT_DIR" -name "*.sh" -exec dos2unix {} \; 2>/dev/null
            log_success "Line endings corrigidos com dos2unix"
        else
            # Fallback com sed
            for file in "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/lib/*.sh; do
                if [[ -f "$file" ]]; then
                    sed -i 's/\r$//' "$file" 2>/dev/null
                fi
            done
            log_success "Line endings corrigidos com sed"
        fi
    fi
}

# =============================================================================
# Verificação Final
# =============================================================================

verify_installation() {
    log_step "Verificando instalação..."

    local all_ok=true

    # Verifica arquivos essenciais
    local essential_files=(
        "monitor.sh"
        "lib/utils.sh"
        "lib/ui.sh"
        "lib/checker.sh"
        "lib/watcher.sh"
        "lib/notifier.sh"
        "lib/reporter.sh"
    )

    for file in "${essential_files[@]}"; do
        if [[ -f "$SCRIPT_DIR/$file" ]]; then
            log_success "$file — ✓"
        else
            log_error "$file — NÃO ENCONTRADO"
            all_ok=false
        fi
    done

    echo ""

    if [[ "$all_ok" == true ]]; then
        return 0
    else
        return 1
    fi
}

# =============================================================================
# Mensagem de Conclusão
# =============================================================================

show_completion() {
    echo ""
    echo -e "  ${GREEN}${BOLD}╔══════════════════════════════════════════════╗${NC}"
    echo -e "  ${GREEN}${BOLD}║     ✅ Instalação concluída com sucesso!     ║${NC}"
    echo -e "  ${GREEN}${BOLD}╚══════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  ${BOLD}Como usar:${NC}"
    echo ""
    echo -e "  ${CYAN}Modo interativo (menu):${NC}"
    echo -e "    ${DIM}\$ ${NC}bash monitor.sh"
    echo ""
    echo -e "  ${CYAN}Verificação rápida:${NC}"
    echo -e "    ${DIM}\$ ${NC}bash monitor.sh --check google.com"
    echo ""
    echo -e "  ${CYAN}Monitoramento contínuo:${NC}"
    echo -e "    ${DIM}\$ ${NC}bash monitor.sh --watch google.com --interval 30"
    echo ""
    echo -e "  ${CYAN}Configurar Discord:${NC}"
    echo -e "    ${DIM}\$ ${NC}Execute o menu e selecione a opção 5"
    echo ""
    echo -e "  ${DIM}Para mais informações: bash monitor.sh --help${NC}"
    echo ""
}

show_failure() {
    echo ""
    echo -e "  ${RED}${BOLD}╔══════════════════════════════════════════════╗${NC}"
    echo -e "  ${RED}${BOLD}║     ❌ Instalação com problemas               ║${NC}"
    echo -e "  ${RED}${BOLD}╚══════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  ${YELLOW}Verifique os erros acima e tente:${NC}"
    echo -e "  1. Instalar dependências manualmente"
    echo -e "  2. Verificar se todos os arquivos foram copiados"
    echo -e "  3. Consultar o arquivo INSTALACAO.md"
    echo ""
}

# =============================================================================
# Ponto de Entrada
# =============================================================================

main() {
    show_install_banner

    detect_system || exit 1
    check_and_install_dependencies
    setup_permissions
    setup_directories
    fix_line_endings

    if verify_installation; then
        show_completion
    else
        show_failure
        exit 1
    fi
}

main "$@"
