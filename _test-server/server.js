#!/usr/bin/env node
// =============================================================================
// Test Server for Site Monitor — Discord Notification Testing
// Run: node server.js
// Dashboard: http://localhost:3333
// Target URL for monitor: http://localhost:3333/site
// =============================================================================

const http = require("http");

const PORT = 3333;

// Current simulated state
let serverState = {
  mode: "online",       // online | offline | error500 | error503 | error404 | error403 | slow | timeout
  latencyMs: 0,         // artificial delay in ms
  customCode: null,     // custom HTTP code override
  history: [],          // action history log
};

function addHistory(action) {
  const entry = {
    time: new Date().toLocaleTimeString("pt-BR"),
    action,
  };
  serverState.history.unshift(entry);
  if (serverState.history.length > 30) serverState.history.pop();
}

// Resolve the HTTP status code and body for /site based on current mode
function resolveSiteResponse() {
  if (serverState.customCode) {
    return { code: serverState.customCode, body: `Custom HTTP ${serverState.customCode}` };
  }
  switch (serverState.mode) {
    case "online":    return { code: 200, body: "OK — Site is online" };
    case "error500":  return { code: 500, body: "Internal Server Error" };
    case "error503":  return { code: 503, body: "Service Unavailable" };
    case "error404":  return { code: 404, body: "Not Found" };
    case "error403":  return { code: 403, body: "Forbidden" };
    case "slow":      return { code: 200, body: "OK — Site is online (slow)", delay: 8000 };
    case "timeout":   return { code: null, body: null, hang: true }; // never respond → curl timeout
    case "offline":   return { code: null, body: null, drop: true }; // destroy connection
    default:          return { code: 200, body: "OK" };
  }
}

function getDashboardHTML() {
  const modeLabels = {
    online:   { emoji: "🟢", label: "Online (200)",           desc: "Retorna HTTP 200 OK normalmente" },
    error500: { emoji: "🔴", label: "Erro 500",               desc: "Internal Server Error" },
    error503: { emoji: "🔴", label: "Indisponível (503)",     desc: "Service Unavailable" },
    error404: { emoji: "🟠", label: "Não Encontrado (404)",   desc: "Not Found" },
    error403: { emoji: "🟠", label: "Proibido (403)",         desc: "Forbidden" },
    slow:     { emoji: "🟡", label: "Lento (8s delay)",       desc: "Responde com 8s de atraso" },
    timeout:  { emoji: "⚫", label: "Timeout (sem resposta)", desc: "Nunca responde — simula timeout" },
    offline:  { emoji: "⚫", label: "Offline (drop)",         desc: "Derruba a conexão imediatamente" },
  };

  const currentMode = modeLabels[serverState.mode] || modeLabels.online;

  const historyHTML = serverState.history.map(h =>
    `<div class="log-entry"><span class="log-time">${h.time}</span><span class="log-action">${h.action}</span></div>`
  ).join("") || '<div class="log-entry empty">Nenhuma ação ainda...</div>';

  const buttonsHTML = Object.entries(modeLabels).map(([key, val]) => {
    const active = serverState.mode === key ? "active" : "";
    return `<button class="mode-btn ${active}" onclick="setMode('${key}')" id="btn-${key}">
      <span class="btn-emoji">${val.emoji}</span>
      <span class="btn-label">${val.label}</span>
      <span class="btn-desc">${val.desc}</span>
    </button>`;
  }).join("");

  return `<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Site Monitor — Test Server</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    :root {
      --bg-primary: #0a0e17;
      --bg-secondary: #111827;
      --bg-card: #1a2236;
      --bg-card-hover: #1f2a42;
      --border: #2a3550;
      --text-primary: #e8edf5;
      --text-secondary: #8899b4;
      --text-muted: #556380;
      --accent-green: #34d399;
      --accent-green-glow: rgba(52, 211, 153, 0.15);
      --accent-red: #f87171;
      --accent-red-glow: rgba(248, 113, 113, 0.15);
      --accent-yellow: #fbbf24;
      --accent-orange: #fb923c;
      --accent-blue: #60a5fa;
      --accent-cyan: #22d3ee;
      --radius: 12px;
      --radius-sm: 8px;
      --shadow: 0 4px 24px rgba(0, 0, 0, 0.3);
    }

    body {
      font-family: 'Inter', -apple-system, sans-serif;
      background: var(--bg-primary);
      color: var(--text-primary);
      min-height: 100vh;
      overflow-x: hidden;
    }

    /* Animated background */
    body::before {
      content: '';
      position: fixed;
      inset: 0;
      background:
        radial-gradient(ellipse 600px 400px at 20% 20%, rgba(52, 211, 153, 0.06), transparent),
        radial-gradient(ellipse 500px 300px at 80% 80%, rgba(96, 165, 250, 0.05), transparent);
      pointer-events: none;
      z-index: 0;
    }

    .container {
      max-width: 960px;
      margin: 0 auto;
      padding: 2rem 1.5rem;
      position: relative;
      z-index: 1;
    }

    /* Header */
    .header {
      text-align: center;
      margin-bottom: 2rem;
    }
    .header h1 {
      font-size: 1.75rem;
      font-weight: 800;
      background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
      -webkit-background-clip: text;
      background-clip: text;
      -webkit-text-fill-color: transparent;
      margin-bottom: 0.35rem;
      letter-spacing: -0.5px;
    }
    .header p {
      color: var(--text-secondary);
      font-size: 0.9rem;
    }
    .header .url-badge {
      display: inline-flex;
      align-items: center;
      gap: 0.5rem;
      margin-top: 0.75rem;
      padding: 0.5rem 1rem;
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: 50px;
      font-family: 'JetBrains Mono', monospace;
      font-size: 0.82rem;
      color: var(--accent-cyan);
      cursor: pointer;
      transition: all 0.2s;
    }
    .header .url-badge:hover {
      border-color: var(--accent-cyan);
      background: rgba(34, 211, 238, 0.05);
    }
    .header .url-badge .copy-icon { font-size: 0.9rem; }

    /* Status indicator */
    .status-bar {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 0.75rem;
      padding: 1rem 1.5rem;
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      margin-bottom: 1.5rem;
      box-shadow: var(--shadow);
      transition: all 0.3s;
    }
    .status-bar.status-online { border-color: var(--accent-green); box-shadow: 0 0 20px var(--accent-green-glow); }
    .status-bar.status-error  { border-color: var(--accent-red);   box-shadow: 0 0 20px var(--accent-red-glow); }
    .status-bar.status-warn   { border-color: var(--accent-yellow); }
    .status-bar.status-dead   { border-color: var(--text-muted); }

    .status-dot {
      width: 12px; height: 12px;
      border-radius: 50%;
      background: var(--accent-green);
      animation: pulse 2s infinite;
    }
    .status-bar.status-error .status-dot { background: var(--accent-red); }
    .status-bar.status-warn  .status-dot { background: var(--accent-yellow); animation: none; }
    .status-bar.status-dead  .status-dot { background: var(--text-muted); animation: none; }

    @keyframes pulse {
      0%, 100% { opacity: 1; transform: scale(1); }
      50% { opacity: 0.5; transform: scale(0.85); }
    }

    .status-label {
      font-size: 1rem;
      font-weight: 600;
    }
    .status-mode {
      color: var(--text-secondary);
      font-size: 0.85rem;
    }

    /* Section titles */
    .section-title {
      font-size: 0.75rem;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: 1.5px;
      color: var(--text-muted);
      margin-bottom: 0.75rem;
    }

    /* Buttons grid */
    .buttons-grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
      gap: 0.75rem;
      margin-bottom: 2rem;
    }

    .mode-btn {
      display: flex;
      flex-direction: column;
      align-items: flex-start;
      gap: 0.25rem;
      padding: 1rem 1.1rem;
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      cursor: pointer;
      transition: all 0.2s ease;
      text-align: left;
      color: var(--text-primary);
      font-family: inherit;
    }
    .mode-btn:hover {
      background: var(--bg-card-hover);
      border-color: var(--accent-blue);
      transform: translateY(-2px);
      box-shadow: 0 6px 20px rgba(0, 0, 0, 0.3);
    }
    .mode-btn.active {
      border-color: var(--accent-cyan);
      background: rgba(34, 211, 238, 0.08);
      box-shadow: 0 0 16px rgba(34, 211, 238, 0.1);
    }
    .btn-emoji { font-size: 1.3rem; margin-bottom: 0.1rem; }
    .btn-label { font-size: 0.88rem; font-weight: 600; }
    .btn-desc  { font-size: 0.72rem; color: var(--text-secondary); line-height: 1.35; }

    /* Quick actions */
    .quick-actions {
      display: flex;
      gap: 0.5rem;
      flex-wrap: wrap;
      margin-bottom: 2rem;
    }
    .quick-btn {
      display: inline-flex;
      align-items: center;
      gap: 0.4rem;
      padding: 0.6rem 1rem;
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: 50px;
      color: var(--text-primary);
      font-family: inherit;
      font-size: 0.82rem;
      font-weight: 500;
      cursor: pointer;
      transition: all 0.2s;
    }
    .quick-btn:hover {
      background: var(--bg-card-hover);
      border-color: var(--accent-blue);
      transform: translateY(-1px);
    }
    .quick-btn.danger { border-color: rgba(248, 113, 113, 0.3); }
    .quick-btn.danger:hover { border-color: var(--accent-red); background: rgba(248, 113, 113, 0.08); }
    .quick-btn.success { border-color: rgba(52, 211, 153, 0.3); }
    .quick-btn.success:hover { border-color: var(--accent-green); background: rgba(52, 211, 153, 0.08); }

    /* History log */
    .log-panel {
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      padding: 1rem 1.25rem;
      max-height: 280px;
      overflow-y: auto;
    }
    .log-panel::-webkit-scrollbar { width: 4px; }
    .log-panel::-webkit-scrollbar-track { background: transparent; }
    .log-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 4px; }

    .log-entry {
      display: flex;
      align-items: center;
      gap: 0.75rem;
      padding: 0.5rem 0;
      border-bottom: 1px solid rgba(42, 53, 80, 0.5);
      font-size: 0.82rem;
      animation: fadeIn 0.3s ease;
    }
    .log-entry:last-child { border-bottom: none; }
    .log-entry.empty { color: var(--text-muted); justify-content: center; padding: 2rem; }
    .log-time { color: var(--text-muted); font-variant-numeric: tabular-nums; white-space: nowrap; min-width: 72px; }
    .log-action { color: var(--text-secondary); }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(-4px); }
      to { opacity: 1; transform: translateY(0); }
    }

    /* Instructions panel */
    .instructions {
      margin-top: 2rem;
      padding: 1.25rem 1.5rem;
      background: var(--bg-card);
      border: 1px solid var(--border);
      border-radius: var(--radius);
      font-size: 0.82rem;
      color: var(--text-secondary);
      line-height: 1.7;
    }
    .instructions h3 {
      font-size: 0.88rem;
      color: var(--text-primary);
      margin-bottom: 0.5rem;
    }
    .instructions code {
      background: var(--bg-primary);
      padding: 0.15rem 0.4rem;
      border-radius: 4px;
      font-size: 0.78rem;
      color: var(--accent-cyan);
    }

    /* Toast notification */
    .toast {
      position: fixed;
      bottom: 2rem;
      left: 50%;
      transform: translateX(-50%) translateY(100px);
      padding: 0.75rem 1.5rem;
      background: var(--bg-card);
      border: 1px solid var(--accent-green);
      border-radius: 50px;
      font-size: 0.85rem;
      color: var(--accent-green);
      box-shadow: 0 8px 30px rgba(0, 0, 0, 0.4);
      opacity: 0;
      transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
      z-index: 100;
      pointer-events: none;
    }
    .toast.show {
      opacity: 1;
      transform: translateX(-50%) translateY(0);
    }

    /* Responsive */
    @media (max-width: 640px) {
      .buttons-grid { grid-template-columns: 1fr 1fr; }
      .header h1 { font-size: 1.4rem; }
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🧪 Site Monitor — Test Server</h1>
      <p>Painel de controle para simular cenários de monitoramento</p>
      <div class="url-badge" onclick="copyURL()" title="Clique para copiar">
        <span class="copy-icon">📋</span>
        <span>http://localhost:${PORT}/site</span>
      </div>
    </div>

    <div class="status-bar ${
      serverState.mode === "online" ? "status-online" :
      ["error500", "error503"].includes(serverState.mode) ? "status-error" :
      ["error404", "error403", "slow"].includes(serverState.mode) ? "status-warn" :
      "status-dead"
    }" id="status-bar">
      <div class="status-dot"></div>
      <span class="status-label">${currentMode.emoji} ${currentMode.label}</span>
      <span class="status-mode">— ${currentMode.desc}</span>
    </div>

    <div class="section-title">Modos de Simulação</div>
    <div class="buttons-grid" id="buttons-grid">
      ${buttonsHTML}
    </div>

    <div class="section-title">Ações Rápidas</div>
    <div class="quick-actions">
      <button class="quick-btn success" onclick="setMode('online')">✅ Restaurar Online</button>
      <button class="quick-btn danger" onclick="crashSequence()">💥 Simular Crash</button>
      <button class="quick-btn" onclick="flapSequence()">🔄 Flap (Online ↔ Offline)</button>
      <button class="quick-btn danger" onclick="setMode('offline')">🔌 Derrubar Agora</button>
    </div>

    <div class="section-title">Histórico de Ações</div>
    <div class="log-panel" id="log-panel">
      ${historyHTML}
    </div>

    <div class="instructions">
      <h3>📖 Como usar</h3>
      <p>
        1. Inicie seu Site Monitor com <code>bash monitor.sh --watch localhost:${PORT}/site -i 10</code><br>
        2. Use os botões acima para alterar o comportamento do servidor<br>
        3. Observe as notificações chegando no Discord quando o status mudar<br>
        4. Quando terminar, feche este servidor com <code>Ctrl+C</code> e delete a pasta <code>_test-server/</code>
      </p>
    </div>
  </div>

  <div class="toast" id="toast"></div>

  <script>
    function showToast(msg) {
      const t = document.getElementById('toast');
      t.textContent = msg;
      t.classList.add('show');
      setTimeout(() => t.classList.remove('show'), 2500);
    }

    function copyURL() {
      navigator.clipboard.writeText('http://localhost:${PORT}/site');
      showToast('URL copiada!');
    }

    async function setMode(mode) {
      try {
        const res = await fetch('/api/mode', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ mode }),
        });
        if (res.ok) {
          showToast('Modo alterado: ' + mode.toUpperCase());
          setTimeout(() => location.reload(), 400);
        }
      } catch (e) {
        showToast('Erro ao alterar modo');
      }
    }

    async function crashSequence() {
      showToast('💥 Simulando crash em 2s...');
      await new Promise(r => setTimeout(r, 2000));
      await setMode('error500');
    }

    async function flapSequence() {
      showToast('🔄 Flapping: alternando a cada 15s (3 ciclos)...');
      const modes = ['offline', 'online', 'offline', 'online', 'offline', 'online'];
      for (let i = 0; i < modes.length; i++) {
        setTimeout(() => setMode(modes[i]), i * 15000);
      }
    }

    // Auto-refresh status every 5s
    setInterval(async () => {
      try {
        const res = await fetch('/api/status');
        const data = await res.json();
        // Lightweight refresh of status bar only
        const bar = document.getElementById('status-bar');
        if (data.mode) {
          document.title = 'Test Server — ' + data.mode.toUpperCase();
        }
      } catch {}
    }, 5000);
  </script>
</body>
</html>`;
}

// HTTP Server
const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://localhost:${PORT}`);

  // --- Dashboard ---
  if (url.pathname === "/" && req.method === "GET") {
    res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
    res.end(getDashboardHTML());
    return;
  }

  // --- API: Set mode ---
  if (url.pathname === "/api/mode" && req.method === "POST") {
    let body = "";
    req.on("data", chunk => body += chunk);
    req.on("end", () => {
      try {
        const { mode } = JSON.parse(body);
        const validModes = ["online", "offline", "error500", "error503", "error404", "error403", "slow", "timeout"];
        if (validModes.includes(mode)) {
          const oldMode = serverState.mode;
          serverState.mode = mode;
          serverState.customCode = null;
          addHistory(`${oldMode.toUpperCase()} → ${mode.toUpperCase()}`);
          console.log(`[MODE] ${oldMode} → ${mode}`);
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ ok: true, mode }));
        } else {
          res.writeHead(400, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ error: "Invalid mode" }));
        }
      } catch {
        res.writeHead(400, { "Content-Type": "application/json" });
        res.end(JSON.stringify({ error: "Invalid JSON" }));
      }
    });
    return;
  }

  // --- API: Get status ---
  if (url.pathname === "/api/status" && req.method === "GET") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({
      mode: serverState.mode,
      history: serverState.history.slice(0, 10),
    }));
    return;
  }

  // --- Target endpoint: /site ---
  if (url.pathname === "/site") {
    const response = resolveSiteResponse();

    // Drop connection (simulate offline)
    if (response.drop) {
      addHistory(`📡 Request to /site → CONNECTION DROPPED`);
      console.log(`[/site] DROP connection (simulating offline)`);
      req.socket.destroy();
      return;
    }

    // Hang forever (simulate timeout)
    if (response.hang) {
      addHistory(`📡 Request to /site → HANGING (timeout)`);
      console.log(`[/site] HANG (simulating timeout)`);
      // Just don't respond — curl will eventually timeout
      return;
    }

    // Delayed response
    const delay = response.delay || serverState.latencyMs || 0;
    const send = () => {
      addHistory(`📡 Request to /site → HTTP ${response.code}`);
      console.log(`[/site] HTTP ${response.code} (${serverState.mode})`);
      res.writeHead(response.code, { "Content-Type": "text/plain" });
      res.end(response.body);
    };

    if (delay > 0) {
      setTimeout(send, delay);
    } else {
      send();
    }
    return;
  }

  // --- 404 for everything else ---
  res.writeHead(404, { "Content-Type": "text/plain" });
  res.end("Not found");
});

server.listen(PORT, "0.0.0.0", () => {
  const os = require("os");
  const nets = os.networkInterfaces();
  let localIP = "localhost";
  for (const name of Object.keys(nets)) {
    for (const net of nets[name]) {
      if (net.family === "IPv4" && !net.internal) {
        localIP = net.address;
        break;
      }
    }
  }
  console.log("");
  console.log("  ╔══════════════════════════════════════════════════════════╗");
  console.log("  ║   🧪 Site Monitor — Test Server                         ║");
  console.log("  ╠══════════════════════════════════════════════════════════╣");
  console.log(`  ║   Dashboard:  http://localhost:${PORT}                      ║`);
  console.log(`  ║   Target URL: http://localhost:${PORT}/site                 ║`);
  console.log("  ║                                                          ║");
  console.log(`  ║   Para WSL:   http://${localIP}:${PORT}/site`.padEnd(60) + "║");
  console.log("  ║                                                          ║");
  console.log("  ║   Pressione Ctrl+C para encerrar                         ║");
  console.log("  ╚══════════════════════════════════════════════════════════╝");
  console.log("");
  addHistory("🚀 Server iniciado");
});
