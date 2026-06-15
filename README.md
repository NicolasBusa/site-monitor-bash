# 🌐 Site Monitor — Verificação de Sites

> Script 100% Bash para verificação e monitoramento de disponibilidade de sites com interface visual no terminal, notificação via Discord Webhook e exportação de relatórios.

**Integrantes:**
- Nicolas Busa de Araujo
- Sofia Barros Lopes
- Gleyce Kelly

**Disciplina:** Paradigmas de Linguagens de Programação — 2026

---

## ✨ Funcionalidades

| Funcionalidade | Descrição |
|---------------|-----------|
| 🔍 **Verificação de Site** | Verifica se um site está online, retornando código HTTP e latência |
| 🔍 **Verificação Múltipla** | Verifica vários sites de uma vez com tabela de resultados |
| 📡 **Monitoramento Contínuo** | Monitora sites em loop com intervalo configurável |
| 🔔 **Notificação Discord** | Alerta via Webhook quando um site cai ou recupera (suporta **todos** os códigos de erro HTTP) |
| ⏱️ **Medição de Latência** | Tempo de resposta de cada site em milissegundos |
| 📊 **Códigos HTTP** | Identifica e explica códigos (200, 301, 404, 500...) |
| 📄 **Relatórios CSV/TXT** | Exporta dados de verificação em formatos CSV e TXT |
| 🌐 **Suporte a Rede Local** | Permite testar sites em `localhost` e IPs da rede local (WSL) |
| 🎨 **Interface Visual** | TUI com cores, ASCII art, menus, spinners e barras de progresso |

---

## 🚀 Início Rápido

### Pré-requisitos

- Bash 4.0+
- curl
- Terminal com suporte a cores (recomendado: Windows Terminal, GNOME Terminal, etc.)

### Instalação

```bash
# Clone o repositório
git clone <URL_DO_REPOSITORIO>
cd programaBash

# Execute o instalador
bash install.sh

# Inicie o programa
bash monitor.sh
```

> 📖 Guia completo de instalação: [INSTALACAO.md](INSTALACAO.md)

---

## 📖 Como Usar

### Modo Interativo (Menu)

```bash
bash monitor.sh
```

O menu principal será exibido com as seguintes opções:

```
[1] 🔍 Verificar site único
[2] 🔍 Verificar múltiplos sites
[3] 📡 Monitorar site
[4] 📡 Monitorar múltiplos sites
[5] ⚙️  Configurar Discord Webhook
[6] 🧪 Testar notificação Discord
[7] 📊 Exportar relatório
[8] 📁 Ver relatórios anteriores
[9] ❌ Sair
```

### Modo CLI (Linha de Comando)

```bash
# Verificação rápida
bash monitor.sh --check google.com

# Monitoramento contínuo (intervalo de 60 segundos)
bash monitor.sh --watch github.com --interval 60

# Ajuda
bash monitor.sh --help
```

---

## 💬 Configurar Discord Webhook

1. No Discord, crie um servidor ou use um existente
2. Edite o canal desejado → **Integrações** → **Webhooks**
3. Crie um novo Webhook e copie a URL
4. No Site Monitor, selecione opção **[5]** e cole a URL

> Quando um site monitorado cair, uma notificação será enviada automaticamente ao seu canal Discord!

---

## 📂 Estrutura do Projeto

```
programaBash/
├── monitor.sh              ← Ponto de entrada principal
├── install.sh              ← Script de instalação
├── lib/
│   ├── utils.sh            ← Funções utilitárias (validação, formatação)
│   ├── ui.sh               ← Interface visual (cores, menus, animações)
│   ├── checker.sh          ← Verificação de sites (HTTP, latência)
│   ├── watcher.sh          ← Monitoramento contínuo
│   ├── notifier.sh         ← Notificação via Discord Webhook
│   └── reporter.sh         ← Geração de relatórios CSV/TXT
├── config/
│   ├── discord.conf.example ← Template de configuração
│   └── discord.conf        ← Sua configuração (não commitada)
├── _test-server/           ← Servidor Node.js para testes locais de erros HTTP e timeouts
├── reports/                ← Relatórios gerados
├── COMANDOS_BASH.md        ← Referência de todos os comandos Bash usados
├── INSTALACAO.md           ← Guia de instalação detalhado
├── TESTANDO.md             ← Guia de como usar o servidor de testes local
├── README.md               ← Este arquivo
└── site-monitor.md         ← Plano de desenvolvimento do projeto
```

---

## 🖥️ Conceitos Bash Demonstrados

Este projeto demonstra **24 conceitos fundamentais** da linguagem Bash:

| # | Conceito | Arquivo Principal |
|---|----------|-------------------|
| 1 | Shebang e `set` options | `monitor.sh` |
| 2 | Variáveis locais e globais | Todos |
| 3 | Expansão de variáveis | Todos |
| 4 | Condicionais (`if`, `case`) | `checker.sh`, `monitor.sh` |
| 5 | Loops (`while`, `for`) | `watcher.sh`, `checker.sh` |
| 6 | Funções | Todos |
| 7 | Arrays indexados | `checker.sh` |
| 8 | Arrays associativos | `watcher.sh` |
| 9 | I/O (`echo`, `printf`, `read`) | `ui.sh` |
| 10 | Redirecionamento | `reporter.sh` |
| 11 | Command substitution | Todos |
| 12 | Testes (`[[ ]]`) | Todos |
| 13 | Regex (`=~`) | `utils.sh` |
| 14 | `awk`, `sed`, `tr`, `grep` | Vários |
| 15 | `curl` (HTTP) | `checker.sh`, `notifier.sh` |
| 16 | `tput` (terminal) | `ui.sh` |
| 17 | Processos e sinais | `watcher.sh`, `ui.sh` |
| 18 | Manipulação de arquivos | `reporter.sh`, `install.sh` |
| 19 | Aritmética | `ui.sh` |
| 20 | Argumentos CLI | `monitor.sh` |
| 21 | `source` (modularização) | `monitor.sh` |
| 22 | Here documents | `notifier.sh` |
| 23 | Códigos de saída | Todos |
| 24 | Boas práticas | Todos |

> 📖 Documentação completa: [COMANDOS_BASH.md](COMANDOS_BASH.md)

---

## 📝 Licença

Projeto acadêmico para a disciplina de Paradigmas de Linguagens de Programação.
