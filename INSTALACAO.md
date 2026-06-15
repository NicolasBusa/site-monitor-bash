# 📦 Guia de Instalação — Site Monitor

> Instruções detalhadas para instalar e configurar o Site Monitor em diferentes ambientes.

---

## ⚡ Instalação Rápida (1 comando)

```bash
# Clone o repositório e execute o instalador
git clone <URL_DO_REPOSITORIO> && cd programaBash && bash install.sh
```

Se já tem os arquivos (pendrive, download manual):
```bash
cd /caminho/para/programaBash
bash install.sh
```

---

## 📋 Pré-requisitos

| Requisito | Versão Mínima | Como verificar |
|-----------|---------------|----------------|
| **Bash** | 4.0+ | `bash --version` |
| **curl** | Qualquer | `curl --version` |
| **tput** (ncurses) | Qualquer | `tput cols` |

---

## 🐧 Instalação em Linux Nativo

### Ubuntu / Debian

```bash
# 1. Instalar dependências (se não tiver)
sudo apt-get update
sudo apt-get install -y curl ncurses-bin

# 2. Navegar até o diretório do projeto
cd /caminho/para/programaBash

# 3. Executar o instalador
bash install.sh

# 4. Executar o programa
bash monitor.sh
```

### Fedora

```bash
sudo dnf install -y curl ncurses
cd /caminho/para/programaBash
bash install.sh
bash monitor.sh
```

### Arch Linux

```bash
sudo pacman -S curl ncurses
cd /caminho/para/programaBash
bash install.sh
bash monitor.sh
```

---

## 🪟 Instalação em WSL (Windows)

### Passo 1: Ativar WSL no Windows

1. Abra o **PowerShell como Administrador**
2. Execute:
   ```powershell
   wsl --install
   ```
3. Reinicie o computador
4. Ao reiniciar, o Ubuntu será configurado automaticamente
5. Crie um nome de usuário e senha quando solicitado

### Passo 2: Instalar o Ubuntu (se não veio automaticamente)

```powershell
# No PowerShell
wsl --install -d Ubuntu
```

### Passo 3: Acessar o projeto no WSL

Se o projeto está na pasta do Windows (ex: `D:\programaBash`):

```bash
# Os discos do Windows são montados em /mnt/
cd /mnt/d/programaBash

# OU se está no Desktop
cd /mnt/c/Users/SEU_USUARIO/Desktop/programaBash
```

Se o projeto está dentro do WSL:
```bash
cd ~/programaBash
```

### Passo 4: Instalar e executar

```bash
bash install.sh
bash monitor.sh
```

### ⚠️ Problemas comuns no WSL

**Erro: "Permission denied"**
```bash
chmod +x monitor.sh
chmod +x lib/*.sh
chmod +x install.sh
```

**Erro: "/bin/bash^M: bad interpreter" (line endings)**
```bash
# Opção 1: Usando dos2unix
sudo apt-get install -y dos2unix
dos2unix monitor.sh lib/*.sh install.sh

# Opção 2: Usando sed (sem instalar nada)
sed -i 's/\r$//' monitor.sh lib/*.sh install.sh
```

**Cores não aparecem no terminal**
- Use o **Windows Terminal** (recomendado) em vez do CMD
- Ou use o terminal integrado do VS Code

---

## 🏫 Instalação nos PCs da Faculdade

### Cenário 1: Com acesso `sudo`

```bash
# Copie o projeto (pendrive, git, etc)
cd /caminho/para/programaBash
bash install.sh
bash monitor.sh
```

### Cenário 2: Sem acesso `sudo`

O programa funciona sem instalar nada **se `curl` e `tput` já estiverem no sistema** (maioria dos Linux vem com ambos).

```bash
# Verifique se as dependências já existem
which curl    # Deve mostrar /usr/bin/curl
which tput    # Deve mostrar /usr/bin/tput

# Se ambos existem, basta rodar:
cd /caminho/para/programaBash
chmod +x monitor.sh lib/*.sh
bash monitor.sh
```

### Cenário 3: Usando pendrive/USB

1. Copie a pasta `programaBash/` inteira para o pendrive
2. No PC da faculdade, monte o pendrive:
   ```bash
   # Normalmente monta automaticamente. Senão:
   sudo mount /dev/sdb1 /mnt/usb
   ```
3. Execute diretamente do pendrive:
   ```bash
   cd /media/SEU_USUARIO/PENDRIVE/programaBash
   # OU
   cd /mnt/usb/programaBash

   chmod +x monitor.sh lib/*.sh
   bash monitor.sh
   ```

> **Dica:** Se copiar do Windows para Linux, lembre de corrigir line endings:
> ```bash
> sed -i 's/\r$//' monitor.sh lib/*.sh install.sh
> ```

---

## 💬 Configurar Discord Webhook

### Passo 1: Criar servidor Discord (se necessário)

1. Abra o Discord
2. Clique no botão **"+"** na barra lateral esquerda
3. Selecione **"Criar Meu Próprio"**
4. Dê um nome (ex: "Monitoramento de Sites")
5. Crie um canal de texto (ex: "#alertas")

### Passo 2: Criar Webhook

1. No canal desejado, clique na **engrenagem** (Editar Canal)
2. Vá em **Integrações** → **Webhooks**
3. Clique em **"Novo Webhook"**
4. Dê um nome (ex: "Site Monitor Bot")
5. Clique em **"Copiar URL do Webhook"**

### Passo 3: Configurar no Site Monitor

**Opção A: Via menu interativo**
1. Execute `bash monitor.sh`
2. Selecione opção **[5] Configurar Discord Webhook**
3. Cole a URL copiada

**Opção B: Editando arquivo de config**
```bash
# Edite o arquivo de configuração
nano config/discord.conf

# Cole a URL:
WEBHOOK_URL="https://discord.com/api/webhooks/SEU_ID/SEU_TOKEN"
```

### Passo 4: Testar

1. No menu, selecione opção **[6] Testar notificação Discord**
2. Verifique se a mensagem apareceu no canal Discord

---

## 🔧 Troubleshooting (Solução de Problemas)

| Problema | Causa | Solução |
|----------|-------|---------|
| `Permission denied` | Arquivo sem permissão de execução | `chmod +x monitor.sh lib/*.sh` |
| `curl: command not found` | curl não instalado | `sudo apt-get install curl` |
| `tput: command not found` | ncurses não instalado | `sudo apt-get install ncurses-bin` |
| `/bin/bash^M: bad interpreter` | Line endings do Windows (CRLF) | `sed -i 's/\r$//' *.sh lib/*.sh` |
| Cores não aparecem | Terminal sem suporte ANSI | Use Windows Terminal ou terminal do VS Code |
| Discord não recebe | Webhook URL inválida | Reconfigure na opção 5 do menu |
| `bash: declare: -A: invalid option` | Bash < 4.0 | Atualize: `sudo apt-get install bash` |
| Caracteres estranhos no banner | Encoding do terminal | Configure UTF-8: `export LANG=en_US.UTF-8` |

---

## 📂 Estrutura de Arquivos

```
programaBash/
├── monitor.sh              ← Execute este arquivo
├── install.sh              ← Script de instalação
├── lib/
│   ├── utils.sh            ← Funções utilitárias
│   ├── ui.sh               ← Interface visual (cores, menus)
│   ├── checker.sh          ← Verificação de sites
│   ├── watcher.sh          ← Monitoramento contínuo
│   ├── notifier.sh         ← Notificação Discord
│   └── reporter.sh         ← Geração de relatórios
├── config/
│   ├── discord.conf.example ← Template de configuração
│   └── discord.conf        ← Sua configuração (criado pelo install.sh)
├── _test-server/           ← Servidor Node.js para testes locais
├── reports/                ← Relatórios gerados (CSV/TXT)
├── COMANDOS_BASH.md        ← Documentação dos comandos Bash
├── INSTALACAO.md           ← Este arquivo
└── README.md               ← Documentação do projeto
```
