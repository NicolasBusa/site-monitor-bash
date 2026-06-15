#!/bin/bash
# =============================================================================
# notifier.sh — Módulo de Notificação via Discord Webhook
# Envia alertas formatados com embeds para um canal Discord
# =============================================================================

# Caminho do arquivo de configuração do webhook
_NOTIFIER_CONFIG_FILE=""

# =============================================================================
# Configuração do Webhook
# =============================================================================

# Retorna o caminho do arquivo de configuração
_get_config_path() {
    local project_dir
    project_dir=$(get_project_dir)
    echo "${project_dir}/config/discord.conf"
}

# Carrega a URL do webhook do arquivo de configuração
# Uso: load_webhook_config
# Define: WEBHOOK_URL
load_webhook_config() {
    local config_file
    config_file=$(_get_config_path)

    WEBHOOK_URL=""

    if [[ -f "$config_file" ]]; then
        # Source o arquivo de config para carregar variáveis
        source "$config_file" 2>/dev/null

        if [[ -n "$WEBHOOK_URL" && "$WEBHOOK_URL" != *"SEU_WEBHOOK_AQUI"* ]]; then
            return 0
        fi
    fi

    WEBHOOK_URL=""
    return 1
}

# Modo interativo para configurar a URL do webhook
# Uso: configure_webhook
configure_webhook() {
    local config_file
    config_file=$(_get_config_path)
    local config_dir
    config_dir=$(dirname "$config_file")

    echo ""
    show_info "Configuração do Discord Webhook"
    show_separator
    echo ""
    echo -e "  ${DIM}Para obter um Webhook URL:${RESET}"
    echo -e "  ${DIM}1. Abra o Discord e vá até o servidor desejado${RESET}"
    echo -e "  ${DIM}2. Clique com botão direito no canal → Editar Canal${RESET}"
    echo -e "  ${DIM}3. Vá em Integrações → Webhooks → Novo Webhook${RESET}"
    echo -e "  ${DIM}4. Copie a URL do Webhook${RESET}"
    echo ""

    local webhook_url
    webhook_url=$(prompt_input "Cole a URL do Webhook do Discord")
    webhook_url=$(sanitize_input "$webhook_url")

    # Valida formato básico do webhook
    if [[ ! "$webhook_url" =~ ^https://discord\.com/api/webhooks/ && \
          ! "$webhook_url" =~ ^https://discordapp\.com/api/webhooks/ ]]; then
        show_error "URL de webhook inválida. Deve começar com https://discord.com/api/webhooks/"
        return 1
    fi

    # Cria diretório de config se não existir
    ensure_dir "$config_dir"

    # Salva no arquivo de configuração
    cat > "$config_file" << EOF
# Discord Webhook Configuration
# Gerado automaticamente pelo Site Monitor em $(format_date)
# NÃO compartilhe este arquivo — contém URL secreta do webhook
WEBHOOK_URL="$webhook_url"
EOF

    WEBHOOK_URL="$webhook_url"
    show_success "Webhook configurado com sucesso!"
    show_info "Configuração salva em: config/discord.conf"

    # Pergunta se quer testar
    if confirm "Deseja enviar uma mensagem de teste?"; then
        test_webhook
    fi
}

# =============================================================================
# Envio de Notificações
# =============================================================================

# Envia notificação para Discord quando um site cai
# Uso: send_discord_notification "https://google.com" "OFFLINE" "000" "0.000"
send_discord_notification() {
    local url="$1"
    local status="$2"
    local http_code="${3:-000}"
    local latency="${4:-0.000}"
    local timestamp
    timestamp=$(format_date)

    # Carrega webhook se não estiver carregado
    if [[ -z "$WEBHOOK_URL" ]]; then
        if ! load_webhook_config; then
            show_warning "Discord Webhook não configurado. Use a opção 5 do menu."
            return 1
        fi
    fi

    # Define cor do embed baseada no status
    local embed_color
    case "$status" in
        ONLINE)             embed_color=3066993  ;; # Verde (#2ECC71)
        OFFLINE)            embed_color=15158332 ;; # Vermelho (#E74C3C)
        REDIRECT)           embed_color=15844367 ;; # Amarelo (#F1C40F)
        ERRO_SERVIDOR)      embed_color=15158332 ;; # Vermelho
        INDISPONIVEL)       embed_color=15158332 ;; # Vermelho
        *)                  embed_color=10070709 ;; # Laranja (#9B59B6→ corrigido)
    esac

    # Define título e ícone baseado no status
    local title icon
    if [[ "$status" == "ONLINE" ]]; then
        title="✅ Site Recuperado!"
        icon="🟢"
    else
        title="🚨 Site Fora do Ar!"
        icon="🔴"
    fi

    # Monta o JSON do embed do Discord
    local json_payload
    json_payload=$(cat << ENDJSON
{
    "username": "Site Monitor",
    "avatar_url": "https://cdn-icons-png.flaticon.com/512/2920/2920349.png",
    "embeds": [{
        "title": "${title}",
        "description": "${icon} O site **${url}** está **${status}**",
        "color": ${embed_color},
        "fields": [
            {
                "name": "🌐 URL",
                "value": "\`${url}\`",
                "inline": false
            },
            {
                "name": "📊 Status HTTP",
                "value": "\`${http_code}\`",
                "inline": true
            },
            {
                "name": "⏱️ Latência",
                "value": "\`$(format_time "$latency")\`",
                "inline": true
            },
            {
                "name": "🕐 Hora",
                "value": "\`${timestamp}\`",
                "inline": false
            }
        ],
        "footer": {
            "text": "Site Monitor — Verificação de Sites"
        },
        "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || echo "$timestamp")"
    }]
}
ENDJSON
)

    # Envia para o Discord via curl
    local response
    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Content-Type: application/json" \
        -d "$json_payload" \
        "$WEBHOOK_URL" 2>/dev/null)

    if [[ "$response" == "204" || "$response" == "200" ]]; then
        show_success "Notificação enviada para o Discord!"
        return 0
    else
        show_error "Falha ao enviar notificação (HTTP: ${response})"
        return 1
    fi
}

# Envia notificação de site recuperado (voltou online)
# Uso: send_recovery_notification "https://google.com" "200" "0.456"
send_recovery_notification() {
    local url="$1"
    local http_code="${2:-200}"
    local latency="${3:-0.000}"

    send_discord_notification "$url" "ONLINE" "$http_code" "$latency"
}

# =============================================================================
# Teste de Webhook
# =============================================================================

# Envia mensagem de teste para validar configuração do webhook
test_webhook() {
    echo ""

    # Carrega webhook
    if [[ -z "$WEBHOOK_URL" ]]; then
        if ! load_webhook_config; then
            show_error "Webhook não configurado. Use a opção 5 do menu primeiro."
            return 1
        fi
    fi

    show_info "Enviando mensagem de teste para o Discord..."

    local json_payload
    json_payload=$(cat << 'ENDJSON'
{
    "username": "Site Monitor",
    "avatar_url": "https://cdn-icons-png.flaticon.com/512/2920/2920349.png",
    "embeds": [{
        "title": "🧪 Teste de Conexão",
        "description": "Se você está vendo esta mensagem, o **Site Monitor** está conectado com sucesso ao Discord!",
        "color": 3066993,
        "fields": [
            {
                "name": "✅ Status",
                "value": "Webhook funcionando corretamente",
                "inline": false
            }
        ],
        "footer": {
            "text": "Site Monitor — Verificação de Sites"
        }
    }]
}
ENDJSON
)

    local response
    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Content-Type: application/json" \
        -d "$json_payload" \
        "$WEBHOOK_URL" 2>/dev/null)

    if [[ "$response" == "204" || "$response" == "200" ]]; then
        show_success "Teste enviado com sucesso! Verifique seu canal no Discord."
    else
        show_error "Falha no teste (HTTP: ${response}). Verifique a URL do webhook."
        return 1
    fi
}
