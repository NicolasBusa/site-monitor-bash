# 📖 Comandos Bash — Referência Completa

> Documentação de **todos os comandos e conceitos Bash** utilizados no projeto Site Monitor.
> Organizado por categoria para facilitar o estudo.

---

## Índice

1. [Shebang e Configurações Iniciais](#1-shebang-e-configurações-iniciais)
2. [Variáveis](#2-variáveis)
3. [Expansão de Variáveis](#3-expansão-de-variáveis)
4. [Condicionais](#4-condicionais)
5. [Loops](#5-loops)
6. [Funções](#6-funções)
7. [Arrays](#7-arrays)
8. [Arrays Associativos](#8-arrays-associativos)
9. [Entrada e Saída (I/O)](#9-entrada-e-saída-io)
10. [Redirecionamento](#10-redirecionamento)
11. [Command Substitution](#11-command-substitution)
12. [Testes e Comparações](#12-testes-e-comparações)
13. [Expressões Regulares](#13-expressões-regulares)
14. [Processamento de Texto](#14-processamento-de-texto)
15. [Rede e HTTP](#15-rede-e-http)
16. [Controle de Terminal](#16-controle-de-terminal)
17. [Processos e Sinais](#17-processos-e-sinais)
18. [Manipulação de Arquivos](#18-manipulação-de-arquivos)
19. [Aritmética](#19-aritmética)
20. [Argumentos de Linha de Comando](#20-argumentos-de-linha-de-comando)
21. [Source e Modularização](#21-source-e-modularização)
22. [Here Documents](#22-here-documents)
23. [Códigos de Saída](#23-códigos-de-saída)
24. [Boas Práticas](#24-boas-práticas)

---

## 1. Shebang e Configurações Iniciais

### `#!/bin/bash` — Shebang

```bash
#!/bin/bash
```

**O que faz:** A primeira linha de todo script Bash. Indica ao sistema operacional qual interpretador usar para executar o script. Sem ele, o sistema pode tentar executar com `sh` (que não suporta todos os recursos do Bash).

**Onde usamos:** Primeira linha de todos os arquivos `.sh` do projeto.

---

### `set -uo pipefail` — Configurações de Segurança

```bash
set -uo pipefail
```

| Flag | Significado | Exemplo |
|------|-------------|---------|
| `-u` | Erro se variável não definida | `echo $VARIAVEL_INEXISTENTE` → erro |
| `-o pipefail` | Erro se qualquer comando do pipe falhar | `cmd1 \| cmd2` → falha se cmd1 falhar |

**Nota:** Não usamos `-e` (exit on error) no `monitor.sh` porque queremos tratar erros manualmente para exibir mensagens amigáveis.

**Onde usamos:** `monitor.sh`, `install.sh`

---

## 2. Variáveis

### Variáveis Locais vs Globais

```bash
# Variável global (acessível em todo o script)
WEBHOOK_URL="https://discord.com/api/webhooks/..."

# Variável local (só existe dentro da função)
minha_funcao() {
    local resultado="valor"
    echo "$resultado"
}
```

**`local`** — Limita a variável ao escopo da função. Sem `local`, a variável seria global e poderia causar conflitos.

**Onde usamos:** Todas as funções do projeto usam `local` para variáveis internas.

---

### Variáveis de Ambiente

```bash
# Definir variável de ambiente
export LANG="en_US.UTF-8"

# Ler variável de ambiente
echo "$HOME"    # /home/usuario
echo "$PATH"    # /usr/bin:/usr/local/bin:...
echo "$USER"    # nome_do_usuario
```

**Onde usamos:** `install.sh` verifica variáveis de sistema.

---

## 3. Expansão de Variáveis

### Expansões Básicas

```bash
nome="Site Monitor"

# Básica
echo "$nome"          # Site Monitor

# Com chaves (para concatenar)
echo "${nome}_v2"     # Site Monitor_v2

# Valor padrão (se variável vazia/não definida)
echo "${intervalo:-30}"   # Usa 30 se $intervalo não existir

# Comprimento da string
echo "${#nome}"       # 12
```

**Onde usamos:**
- `${interval:-$DEFAULT_INTERVAL}` em `watcher.sh` — usa intervalo padrão se não informado
- `${#url}` em `ui.sh` — calcula comprimento da URL para truncar

---

### Manipulação de Strings

```bash
arquivo="reports/report_20260613.csv"

# Remover do início (menor match)
echo "${arquivo#*/}"      # report_20260613.csv

# Remover do início (maior match)
echo "${arquivo##*/}"     # report_20260613.csv (basename)

# Remover do final (menor match)
echo "${arquivo%.*}"      # reports/report_20260613

# Remover do final (maior match)
echo "${arquivo%%/*}"     # reports

# Substituição
echo "${arquivo/csv/txt}" # reports/report_20260613.txt

# Substring
echo "${arquivo:0:7}"     # reports
```

**Onde usamos:**
- `${url%/}` em `utils.sh` — remove barra final da URL
- `${basename##*.}` em `reporter.sh` — extrai extensão do arquivo
- `${BASH_VERSION%%(*}` em `install.sh` — extrai versão do Bash

---

## 4. Condicionais

### `if / elif / else / fi`

```bash
if [[ "$status" == "ONLINE" ]]; then
    echo "Site está online"
elif [[ "$status" == "OFFLINE" ]]; then
    echo "Site está offline"
else
    echo "Status desconhecido"
fi
```

**Onde usamos:** Praticamente todos os arquivos — lógica de decisão.

---

### `case / esac` — Switch/Case

```bash
case "$http_code" in
    200)     echo "OK" ;;
    301|302) echo "Redirecionamento" ;;
    404)     echo "Não encontrado" ;;
    5*)      echo "Erro do servidor" ;;
    *)       echo "Código desconhecido" ;;
esac
```

**`;;`** — Finaliza cada opção (equivale ao `break` em outras linguagens).
**`*)`** — Caso padrão (default), executa se nenhum outro casar.
**`|`** — Separa múltiplos padrões na mesma opção.
**`5*`** — Wildcard: qualquer código que comece com 5.

**Onde usamos:** `checker.sh` (interpretar HTTP), `monitor.sh` (menu), `install.sh` (gerenciador de pacotes).

---

## 5. Loops

### `while` — Enquanto

```bash
# Loop contínuo (monitoramento)
while [[ "$MONITORING_ACTIVE" == true ]]; do
    check_site "$url"
    sleep 30
done
```

**Onde usamos:** `watcher.sh` — loop de monitoramento contínuo.

---

### `for` — Para cada

```bash
# Iterar sobre argumentos
for site in "${sites[@]}"; do
    check_site "$site"
done

# Iterar sobre arquivos
for script in lib/*.sh; do
    chmod +x "$script"
done

# Iterar sobre índices de array
for i in "${!RESULTS_URLS[@]}"; do
    echo "${RESULTS_URLS[$i]} - ${RESULTS_STATUSES[$i]}"
done
```

**`"${sites[@]}"`** — Expande todos os elementos do array, cada um como argumento separado.
**`"${!RESULTS_URLS[@]}"`** — Expande os ÍNDICES (não os valores) do array.

**Onde usamos:** `checker.sh` (múltiplos sites), `install.sh` (verificar arquivos), `reporter.sh` (dados).

---

## 6. Funções

### Declaração e Argumentos

```bash
# Declaração de função
check_site() {
    local url="$1"      # Primeiro argumento
    local timeout="$2"  # Segundo argumento

    # $# = número de argumentos
    # $@ = todos os argumentos
    # $1, $2, ... = argumentos individuais

    echo "Verificando: $url"
    return 0  # Código de saída (0 = sucesso)
}

# Chamada
check_site "https://google.com" 10
```

**`$1`, `$2`, etc.** — Acessam argumentos posicionais passados à função.
**`return`** — Define o código de saída da função (0-255). Diferente de `echo` que retorna texto.

**Onde usamos:** Todos os módulos do projeto são organizados em funções.

---

### Retornando Valores

```bash
# Via echo (capturado com $(...))
get_project_dir() {
    echo "/home/user/projeto"
}
dir=$(get_project_dir)

# Via código de retorno (para verdadeiro/falso)
validate_url() {
    if [[ "$1" =~ ^https?:// ]]; then
        return 0  # Verdadeiro (sucesso)
    fi
    return 1      # Falso (falha)
}

if validate_url "https://google.com"; then
    echo "URL válida"
fi
```

**Onde usamos:** `utils.sh` usa ambos os padrões.

---

## 7. Arrays

### Arrays Indexados

```bash
# Declaração
sites=()

# Adicionar elementos
sites+=("https://google.com")
sites+=("https://github.com")

# Acessar elemento
echo "${sites[0]}"     # https://google.com

# Todos os elementos
echo "${sites[@]}"     # https://google.com https://github.com

# Número de elementos
echo "${#sites[@]}"    # 2

# Iterar
for site in "${sites[@]}"; do
    echo "$site"
done
```

**Onde usamos:** `checker.sh` — armazenar lista de sites e resultados.

---

## 8. Arrays Associativos

### `declare -A` — Dicionários/Maps

```bash
# Declaração (Bash 4+ necessário)
declare -A site_status

# Atribuir valores (chave=URL, valor=status)
site_status["https://google.com"]="ONLINE"
site_status["https://exemplo.xyz"]="OFFLINE"

# Acessar valor por chave
echo "${site_status["https://google.com"]}"  # ONLINE

# Listar todas as chaves
for url in "${!site_status[@]}"; do
    echo "$url → ${site_status[$url]}"
done
```

**Onde usamos:** `watcher.sh` — rastrear status anterior de cada site monitorado (`_PREVIOUS_STATUS`, `_SITE_CHECKS_COUNT`, `_SITE_DOWNS_COUNT`).

---

## 9. Entrada e Saída (I/O)

### `echo` vs `printf`

```bash
# echo — simples, adiciona newline automaticamente
echo "Texto simples"
echo -e "${RED}Texto colorido${NC}"   # -e interpreta escapes

# printf — mais controle, NÃO adiciona newline
printf "%-40s %-12s\n" "URL" "STATUS"
printf "%.3f" "1.234567"              # 1.235 (3 casas decimais)
printf "%${padding}s" ""              # Espaçamento dinâmico
```

**`%-40s`** — String alinhada à esquerda com 40 caracteres de largura.
**`%.3f`** — Float com 3 casas decimais.
**`%*s`** — Largura dinâmica (passa como argumento).

**Onde usamos:** `ui.sh` usa `printf` para tabelas formatadas, `echo -e` para mensagens coloridas.

---

### `read` — Ler Input do Usuário

```bash
# Leitura simples
read -r -p "Digite a URL: " url

# -r = não interpreta backslashes
# -p = prompt (mensagem exibida antes do input)
```

**Onde usamos:** `ui.sh` (prompt_input, confirm, prompt_choice), `monitor.sh` (menu).

---

## 10. Redirecionamento

### Redirecionar Saída

```bash
# Sobrescrever arquivo
echo "dados" > arquivo.txt

# Adicionar ao final (append)
echo "mais dados" >> arquivo.txt

# Descartar saída
curl ... > /dev/null

# Redirecionar erro para stdout
comando 2>&1

# Descartar tudo (stdout e stderr)
comando &>/dev/null

# Redirecionar stderr para arquivo
comando 2>erros.log
```

**Onde usamos:**
- `> "$filename"` em `reporter.sh` — criar relatório
- `>> "$filename"` em `reporter.sh` — adicionar linhas ao CSV
- `&>/dev/null` em `utils.sh` — esconder saída de `command -v`
- `>&2` em `ui.sh` — mensagens de erro vão para stderr

---

## 11. Command Substitution

### `$()` — Capturar Saída de Comando

```bash
# Captura a saída de um comando em uma variável
timestamp=$(date +"%Y-%m-%d %H:%M:%S")
http_code=$(curl -s -o /dev/null -w "%{http_code}" "$url")
project_dir=$(dirname "$script_path")
```

**Onde usamos:** Amplamente em todo o projeto — é a forma principal de capturar resultados de comandos.

---

## 12. Testes e Comparações

### `[[ ]]` — Teste Condicional

```bash
# Strings
[[ "$a" == "$b" ]]     # Igualdade
[[ "$a" != "$b" ]]     # Diferença
[[ -z "$a" ]]          # String vazia
[[ -n "$a" ]]          # String não vazia

# Números
[[ "$a" -eq "$b" ]]    # Igual
[[ "$a" -ne "$b" ]]    # Diferente
[[ "$a" -gt "$b" ]]    # Maior que
[[ "$a" -lt "$b" ]]    # Menor que
[[ "$a" -ge "$b" ]]    # Maior ou igual
[[ "$a" -le "$b" ]]    # Menor ou igual

# Arquivos
[[ -f "$arquivo" ]]    # É um arquivo regular?
[[ -d "$diretorio" ]]  # É um diretório?
[[ -x "$script" ]]     # Tem permissão de execução?

# Lógica
[[ "$a" == "x" && "$b" == "y" ]]   # AND
[[ "$a" == "x" || "$b" == "y" ]]   # OR
[[ ! -f "$arquivo" ]]              # NOT (negação)

# Regex
[[ "$url" =~ ^https?:// ]]        # Match com regex
```

**`[[ ]]` vs `[ ]`:** `[[ ]]` é mais moderno e seguro — suporta `&&`, `||`, regex, e não precisa de aspas em variáveis (mas use por segurança).

**Onde usamos:** Todo o projeto usa `[[ ]]` para condicionais.

---

## 13. Expressões Regulares

### `=~` — Match com Regex

```bash
# Validar URL
if [[ "$url" =~ ^https?://[a-zA-Z0-9] ]]; then
    echo "URL válida"
fi

# Verificar se é número
if [[ "$valor" =~ ^[0-9]+$ ]]; then
    echo "É um número"
fi

# Verificar código HTTP
if [[ "$code" =~ ^2 ]]; then
    echo "Código 2xx (sucesso)"
fi
```

**`^`** — Início da string.
**`$`** — Final da string.
**`?`** — O caractere anterior é opcional (0 ou 1 vez).
**`+`** — O caractere anterior aparece 1 ou mais vezes.
**`*`** — O caractere anterior aparece 0 ou mais vezes.
**`[a-z]`** — Qualquer caractere de a a z.

**Onde usamos:** `utils.sh` (validação de URL), `checker.sh` (interpretação de códigos), `ui.sh` (validação de input numérico).

---

## 14. Processamento de Texto

### `awk` — Processador de Texto Avançado

```bash
# Extrair campos (colunas)
echo "200 1.234" | awk '{print $1}'       # 200
echo "200 1.234" | awk '{print $2}'       # 1.234

# Operações matemáticas
echo "1.5 2.3 3.7" | awk '{
    sum = 0
    for (i = 1; i <= NF; i++) sum += $i
    printf "%.3f", sum / NF
}'
# Resultado: 2.500

# NF = número de campos (Number of Fields)
```

**Onde usamos:** `checker.sh` (separar HTTP code e latência), `utils.sh` (calcular médias), `install.sh` (extrair versão).

---

### `sed` — Stream Editor

```bash
# Substituir texto
sed -i 's/old/new/g' arquivo.txt

# Remover carriage return (Windows → Unix)
sed -i 's/\r$//' script.sh

# Remover códigos ANSI de cores
echo -e "\033[31mTexto\033[0m" | sed 's/\x1b\[[0-9;]*m//g'
```

**`-i`** — Edita o arquivo in-place (modifica o original).
**`s/padrão/substituição/g`** — Substitui todas as ocorrências (`g` = global).

**Onde usamos:** `install.sh` (corrigir line endings), `ui.sh` (remover ANSI para calcular tamanho de texto).

---

### `tr` — Translate/Delete Characters

```bash
# Substituir caracteres
echo "hello" | tr 'a-z' 'A-Z'     # HELLO

# Deletar caracteres (caracteres de controle)
echo "$input" | tr -d '\000-\010\013\014\016-\037'

# Preencher com caracteres
printf '%40s' '' | tr ' ' '█'     # ████████████████████████████████████████
printf '%40s' '' | tr ' ' '─'     # ────────────────────────────────────────
```

**Onde usamos:** `utils.sh` (sanitizar input), `ui.sh` (criar barras de progresso e separadores).

---

### `grep` — Buscar Padrões

```bash
# Buscar texto em arquivo
grep "error" log.txt

# -q = silencioso (só retorna código de saída)
# -i = case-insensitive
if grep -qi "microsoft" /proc/version 2>/dev/null; then
    echo "WSL detectado"
fi
```

**Onde usamos:** `install.sh` (detectar WSL via `/proc/version`).

---

### `sort` — Ordenar

```bash
# Ordenar arquivos por nome
find . -name "*.csv" | sort

# -z = delimitador null (para find -print0)
find . -name "*.csv" -print0 | sort -z
```

**Onde usamos:** `reporter.sh` (listar relatórios ordenados).

---

## 15. Rede e HTTP

### `curl` — Requisições HTTP

```bash
# Verificar site (nosso uso principal)
curl -o /dev/null      \  # Descartar body da resposta
     -s                \  # Silencioso (sem barra de progresso)
     -w "%{http_code} %{time_total}" \  # Formato de saída: código HTTP e tempo
     --max-time 10     \  # Timeout máximo de 10 segundos
     -L                \  # Seguir redirecionamentos
     -k                \  # Aceitar SSL inválido
     "https://google.com"

# Enviar dados JSON para Discord Webhook
curl -H "Content-Type: application/json" \  # Header HTTP
     -d '{"content":"mensagem"}'          \  # Dados JSON
     "$WEBHOOK_URL"                          # URL destino

# -o = output (onde salvar)
# -s = silent (sem progresso)
# -w = write-out (formato de saída)
# -H = header
# -d = data (corpo da requisição POST)
# -L = location (seguir redirects)
# -k = insecure (ignorar SSL)
```

**Variáveis de formato do `curl -w`:**
- `%{http_code}` — Código HTTP da resposta (200, 404, etc.)
- `%{time_total}` — Tempo total da requisição em segundos

**Onde usamos:** `checker.sh` (verificar sites), `notifier.sh` (enviar para Discord).

---

## 16. Controle de Terminal

### `tput` — Manipulação do Terminal

```bash
# Cores
tput setaf 1    # Vermelho (foreground)
tput setaf 2    # Verde
tput setaf 3    # Amarelo
tput setaf 4    # Azul
tput setaf 5    # Magenta
tput setaf 6    # Cyan
tput setaf 7    # Branco

# Estilos
tput bold       # Negrito
tput dim        # Diminuído
tput smul       # Sublinhado (start)
tput sgr0       # Reset (voltar ao normal)

# Tela
tput clear      # Limpar tela
tput cols       # Largura do terminal (número de colunas)
tput lines      # Altura do terminal (número de linhas)
tput cup 0 0    # Mover cursor para posição (linha, coluna)
tput civis      # Esconder cursor
tput cnorm      # Mostrar cursor
```

**Vantagem sobre ANSI escape codes:** `tput` é mais portável — funciona em qualquer terminal que suporte `terminfo`.

**Onde usamos:** `ui.sh` (todas as cores e estilos), `ui.sh` (spinner esconde/mostra cursor).

---

### Escape Codes ANSI (Fallback)

```bash
# Se tput não está disponível, usamos escape codes direto
RED='\033[0;31m'
GREEN='\033[0;32m'
BOLD='\033[1m'
RESET='\033[0m'

echo -e "${RED}Texto vermelho${RESET}"
```

**`\033[`** — Escape sequence CSI (Control Sequence Introducer).
**`0;31m`** — 0=normal, 31=vermelho.
**`\033[0m`** — Reset de todas as formatações.

**Onde usamos:** `ui.sh` (fallback quando tput não disponível), `install.sh` e `utils.sh`.

---

## 17. Processos e Sinais

### `&` — Executar em Background

```bash
# Roda a função em background
show_loading "Verificando..." &
SPINNER_PID=$!       # $! = PID do último processo em background

# ... fazer algo demorado ...

# Parar o processo
kill "$SPINNER_PID" 2>/dev/null
wait "$SPINNER_PID" 2>/dev/null
```

**Onde usamos:** `ui.sh` (spinner de loading roda em background enquanto curl executa).

---

### `trap` — Capturar Sinais

```bash
# Executar função quando receber SIGINT (Ctrl+C) ou SIGTERM
trap 'cleanup_function' SIGINT SIGTERM

# Executar ao sair do script (qualquer motivo)
trap 'cleanup' EXIT

# Restaurar comportamento padrão
trap - SIGINT SIGTERM
```

**Sinais comuns:**
- `SIGINT` (2) — Ctrl+C
- `SIGTERM` (15) — Pedido de encerramento
- `EXIT` — Quando o script termina (qualquer motivo)

**Onde usamos:** `monitor.sh` (saída limpa), `watcher.sh` (parar monitoramento graciosamente).

---

### `kill` — Enviar Sinal para Processo

```bash
# Verificar se processo existe
kill -0 "$pid" 2>/dev/null    # Retorna 0 se existe

# Encerrar processo
kill "$pid"                    # Envia SIGTERM
kill -9 "$pid"                 # Envia SIGKILL (força)
```

**Onde usamos:** `ui.sh` (parar spinner de loading).

---

### `wait` — Aguardar Processo

```bash
# Aguardar processo em background terminar
wait "$pid" 2>/dev/null
```

**Onde usamos:** `ui.sh` (aguardar spinner terminar após kill).

---

### `sleep` — Pausar Execução

```bash
sleep 30        # Pausar 30 segundos
sleep 0.1       # Pausar 100 milissegundos (para animações)
```

**Onde usamos:** `watcher.sh` (intervalo entre verificações), `ui.sh` (velocidade do spinner).

---

## 18. Manipulação de Arquivos

### `mkdir` — Criar Diretório

```bash
mkdir -p reports     # -p = cria diretórios pais se necessário (não dá erro se já existir)
```

### `chmod` — Alterar Permissões

```bash
chmod +x monitor.sh        # Adicionar permissão de execução
chmod +x lib/*.sh           # Wildcards funcionam
```

### `cp` — Copiar Arquivo

```bash
cp discord.conf.example discord.conf
```

### `cat` — Exibir Conteúdo

```bash
cat arquivo.txt             # Exibe todo o conteúdo
```

### `find` — Buscar Arquivos

```bash
# Buscar arquivos por nome e tipo
find "$reports_dir" -maxdepth 1 -type f \( -name "*.csv" -o -name "*.txt" \) -print0

# -maxdepth 1 = não buscar em subdiretórios
# -type f = apenas arquivos (não diretórios)
# -name = padrão de nome
# -o = OR (ou)
# -print0 = separar por null (seguro para nomes com espaços)
```

**Onde usamos:** `reporter.sh` (listar relatórios existentes).

---

### `du` — Tamanho de Arquivo

```bash
du -h arquivo.txt    # -h = formato legível (KB, MB, etc.)
```

**Onde usamos:** `reporter.sh` (exibir tamanho dos relatórios).

---

### `basename` e `dirname`

```bash
basename "/home/user/projeto/monitor.sh"  # monitor.sh
dirname "/home/user/projeto/monitor.sh"   # /home/user/projeto
```

**Onde usamos:** `utils.sh` (get_project_dir), `reporter.sh` (nomes de arquivo).

---

## 19. Aritmética

### `$((...))` — Expressões Aritméticas

```bash
# Operações básicas
resultado=$((5 + 3))       # 8
resultado=$((10 / 3))      # 3 (inteiro!)
resultado=$((i + 1))       # Incremento

# Dentro de condicionais
if [[ $((current * 100 / total)) -ge 50 ]]; then
    echo "Mais de 50%"
fi
```

**Limitação:** Bash só faz aritmética com inteiros. Para decimais, usamos `awk` ou `printf`.

**Onde usamos:** `ui.sh` (barra de progresso — calcular porcentagem e preenchimento).

---

## 20. Argumentos de Linha de Comando

### Variáveis Especiais

```bash
$0      # Nome do script
$1      # Primeiro argumento
$2      # Segundo argumento
$#      # Número de argumentos
$@      # Todos os argumentos (como lista)
$?      # Código de saída do último comando
$$      # PID do script atual
$!      # PID do último processo em background
```

---

### `shift` — Deslocar Argumentos

```bash
# Remove o primeiro argumento, $2 vira $1, $3 vira $2, etc.
while [[ $# -gt 0 ]]; do
    case "$1" in
        --check) url="$2"; shift 2 ;;   # Consome 2 argumentos
        --help)  show_help; exit 0 ;;
    esac
done
```

**Onde usamos:** `monitor.sh` (parse_cli_args).

---

## 21. Source e Modularização

### `source` — Incluir Outro Script

```bash
# Carrega funções e variáveis de outro arquivo
source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/ui.sh"

# Equivalente:
. "$SCRIPT_DIR/lib/utils.sh"
```

**O que faz:** Executa o arquivo no contexto do script atual. Diferente de `bash script.sh`, que executa em um subprocesso separado. Com `source`, as funções e variáveis ficam disponíveis no script que fez o source.

**Onde usamos:** `monitor.sh` carrega todos os módulos com `source`.

---

### `${BASH_SOURCE[0]}` — Caminho do Script

```bash
# Diretório do script atual (funciona mesmo com symlinks)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
```

**`${BASH_SOURCE[0]}`** — Caminho do arquivo sendo executado. Mais confiável que `$0` quando usando `source`.

**Onde usamos:** `monitor.sh`, `utils.sh` (get_project_dir).

---

## 22. Here Documents

### `<< EOF` — Bloco de Texto Multi-linha

```bash
# Here document (variáveis são expandidas)
cat << EOF
Nome: $nome
Data: $(date)
EOF

# Here document com quotes (variáveis NÃO expandidas)
cat << 'EOF'
Isso é literal: $nome não será expandido
EOF

# Escrever para arquivo
cat > config/discord.conf << EOF
WEBHOOK_URL="$webhook_url"
EOF
```

**Onde usamos:** `notifier.sh` (JSON payload do Discord), `notifier.sh` (salvar config).

---

## 23. Códigos de Saída

### `return` vs `exit`

```bash
# return — sai da FUNÇÃO (não do script)
validate_url() {
    if [[ -z "$1" ]]; then
        return 1    # Falha
    fi
    return 0        # Sucesso
}

# exit — sai do SCRIPT inteiro
if ! check_dependencies; then
    exit 1          # Encerra o programa
fi
```

**Convenção:**
- `0` = sucesso
- `1` = erro genérico
- `2+` = erros específicos

**Onde usamos:** Todo o projeto segue esta convenção.

---

### `$?` — Código de Saída do Último Comando

```bash
curl -s "https://google.com"
if [[ $? -eq 0 ]]; then
    echo "Curl executou com sucesso"
fi

# Equivalente mais idiomático:
if curl -s "https://google.com"; then
    echo "Curl executou com sucesso"
fi
```

---

## 24. Boas Práticas

### Resumo das Práticas Utilizadas

| Prática | Por quê | Exemplo |
|---------|---------|---------|
| **Aspas duplas em variáveis** | Previne word splitting | `"$url"` não `$url` |
| **`local` em funções** | Evita poluir escopo global | `local resultado="x"` |
| **`set -uo pipefail`** | Detecta erros cedo | No topo do script |
| **`[[ ]]` ao invés de `[ ]`** | Mais seguro e poderoso | Suporta regex, `&&`, `\|\|` |
| **`$(...)` ao invés de `` `...` ``** | Aninhável e legível | `$(dirname "$(pwd)")` |
| **Modularização (source)** | Código organizado | Um arquivo por responsabilidade |
| **Funções pequenas** | Fácil de testar e manter | Uma função = uma tarefa |
| **Nomes descritivos** | Código auto-documentado | `check_site()` não `cs()` |
| **Trap para cleanup** | Saída limpa sempre | `trap 'cleanup' EXIT` |
| **Validar inputs** | Segurança e robustez | `sanitize_input()` |

---

### Comandos Especiais Usados

| Comando | Descrição | Arquivo |
|---------|-----------|---------|
| `command -v` | Verifica se comando existe (melhor que `which`) | `utils.sh`, `install.sh` |
| `2>/dev/null` | Esconde mensagens de erro | Vários |
| `\| head -n1` | Pega apenas a primeira linha | `install.sh` |
| `printf '\a'` | Beep sonoro no terminal | `watcher.sh` |
| `-t 1` | Testa se stdout é um terminal | `ui.sh` |

---

> **Dica de estudo:** Para cada comando, tente executá-lo isoladamente no terminal para entender o comportamento antes de ver no contexto do projeto.
>
> ```bash
> # Exemplo: testar curl
> curl -o /dev/null -s -w "%{http_code} %{time_total}" https://google.com
> ```
