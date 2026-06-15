# 🧪 Guia do Servidor de Testes (`_test-server`)

O projeto inclui um **servidor local de testes** construído em Node.js. O objetivo dele é simular o comportamento de um site real (quedas, lentidão, erros de servidor), permitindo que você teste todas as funcionalidades do **Site Monitor** e as notificações do **Discord** sem depender de sites externos de terceiros.

---

## 🚀 Como iniciar o servidor de testes

### Pré-requisitos
Para rodar o servidor de testes, você precisará ter o **Node.js** instalado no seu computador.
Caso não tenha, baixe e instale em: [nodejs.org](https://nodejs.org/).

### Iniciando o servidor

1. Abra um terminal e navegue até a pasta do servidor de testes:
   ```bash
   cd _test-server
   ```
2. Execute o servidor:
   ```bash
   node server.js
   ```
3. O servidor será iniciado e exibirá um banner no terminal com as URLs disponíveis:
   ```text
     ╔══════════════════════════════════════════════════════════╗
     ║   🧪 Site Monitor — Test Server                         ║
     ╠══════════════════════════════════════════════════════════╣
     ║   Dashboard:  http://localhost:3333                      ║
     ║   Target URL: http://localhost:3333/site                 ║
     ║                                                          ║
     ║   Para WSL:   http://192.168.x.x:3333/site               ║
     ║                                                          ║
     ║   Pressione Ctrl+C para encerrar                         ║
     ╚══════════════════════════════════════════════════════════╝
   ```

---

## 🎛️ Como usar o Dashboard

O servidor possui um painel de controle interativo acessível pelo navegador.

1. Abra seu navegador de internet.
2. Acesse a URL do **Dashboard** (geralmente `http://localhost:3333`).

Nesse painel, você verá o "Status Atual" do site simulado e um histórico de todas as requisições que o script Bash fez.

### Simulando cenários (Botões)

No painel, você pode clicar nos botões para forçar o servidor a se comportar de maneiras diferentes:

- **🟢 200 OK (Online):** O site responde normalmente. Ideal para ver a mensagem "RECUPERADO" no Discord.
- **🔴 500 / 502 / 503 (Erros de Servidor):** Simula falhas internas. Acionará os alertas de queda do script.
- **🟠 403 / 404 (Erros de Cliente):** Simula páginas não encontradas ou acesso negado.
- **🟡 Timeout (Lentidão extrema):** Faz o servidor demorar infinitamente para responder, forçando o script Bash a dar *timeout*.
- **☠️ Drop Connection (Offline):** Derruba imediatamente a conexão de quem tentar acessar, simulando que a máquina/site está completamente desligada(o).

Você também pode configurar o **Atraso da Resposta (Latência)** via um seletor no painel para testar os tempos de latência capturados pelo script Bash (ex: forçar o site a demorar 2 segundos para responder).

---

## 💻 Como monitorar o servidor de testes pelo Bash

Com o servidor Node.js rodando em uma janela de terminal, abra **outra janela de terminal** (Bash) na raiz do projeto e inicie o monitor:

### Se você usa Windows nativo, Mac ou Linux puro:
Use a `Target URL` que usa o `localhost`:

```bash
bash monitor.sh --watch http://localhost:3333/site
```
Ou abra o menu interativo (`bash monitor.sh`), selecione a opção **3** ou **1** e digite `http://localhost:3333/site`.

### Se você usa WSL (Windows Subsystem for Linux):
O WSL roda em uma rede separada do Windows. O `localhost` do WSL não é o mesmo `localhost` do Windows.
Neste caso, olhe no banner inicial do servidor Node.js onde diz **"Para WSL:"** e copie aquele IP (que é o IP da sua rede local).

Exemplo:
```bash
bash monitor.sh --watch http://192.168.5.243:3333/site
```

### O Teste Prático

1. Coloque o script Bash para monitorar o site.
2. Abra o Dashboard no navegador.
3. Clique no botão de erro **500 (Internal Error)** ou **Offline**.
4. Observe o terminal do seu script Bash detectar a queda imediatamente!
5. Se você configurou um Webhook do Discord (Opção 5 do menu), confira seu aplicativo do Discord — a notificação de erro vai aparecer lá!
6. Clique em **200 OK** novamente no Dashboard para ver a notificação verde de "Site Recuperado" chegando.
