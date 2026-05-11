const actionButtons = [...document.querySelectorAll("[data-action]")];
const reconnectButton = document.querySelector("#reconnect-button");
const refreshButton = document.querySelector("#refresh-button");
const statusPill = document.querySelector("#status-pill");
const statusMessage = document.querySelector("#status-message");
const statusDetail = document.querySelector("#status-detail");
const logList = document.querySelector("#log-list");
const toast = document.querySelector("#toast");

let toastTimer = null;

function showToast(message) {
  toast.textContent = message;
  toast.classList.add("visible");

  if (toastTimer) {
    clearTimeout(toastTimer);
  }

  toastTimer = setTimeout(() => {
    toast.classList.remove("visible");
  }, 2200);
}

function setControlsEnabled(enabled) {
  for (const button of actionButtons) {
    button.disabled = !enabled;
  }
}

function renderLogs(logs) {
  if (!logs || logs.length === 0) {
    logList.innerHTML = '<li class="log-empty">No commands sent yet.</li>';
    return;
  }

  logList.innerHTML = logs
    .map((entry) => {
      const timestamp = new Date(entry.timestamp).toLocaleTimeString();
      const stateClass = entry.ok ? "ok" : "error";
      return `
        <li class="log-entry ${stateClass}">
          <strong>${entry.action}</strong> · ${timestamp}<br>
          ${entry.message}
        </li>
      `;
    })
    .join("");
}

function renderStatus(health, status) {
  const configuredDevice = status?.config
    ? `${status.config.host}:${status.config.port}`
    : "No TV configured";

  statusDetail.textContent = `Device: ${configuredDevice}`;

  if (!health.adbInstalled) {
    statusPill.textContent = "adb missing";
    statusPill.className = "status-pill offline";
    statusMessage.textContent = health.message;
    setControlsEnabled(false);
    return;
  }

  if (!health.tvConfigured) {
    statusPill.textContent = "not configured";
    statusPill.className = "status-pill offline";
    statusMessage.textContent = health.message;
    setControlsEnabled(false);
    return;
  }

  if (health.connected) {
    statusPill.textContent = "connected";
    statusPill.className = "status-pill online";
    statusMessage.textContent = health.message;
    setControlsEnabled(true);
    return;
  }

  if (health.tvReachable) {
    statusPill.textContent = "reachable, not connected";
    statusPill.className = "status-pill";
    statusMessage.textContent = health.message;
    setControlsEnabled(false);
    return;
  }

  statusPill.textContent = "offline";
  statusPill.className = "status-pill offline";
  statusMessage.textContent = health.message;
  setControlsEnabled(false);
}

async function loadStatus(showErrors = false) {
  try {
    const [healthResponse, statusResponse] = await Promise.all([
      fetch("/health"),
      fetch("/tv/status")
    ]);

    const health = await healthResponse.json();
    const status = await statusResponse.json();
    renderStatus(health, status);
    renderLogs(status.logs);
  } catch (error) {
    statusPill.textContent = "backend unavailable";
    statusPill.className = "status-pill offline";
    statusMessage.textContent = "Could not reach the local backend.";
    statusDetail.textContent = "";
    setControlsEnabled(false);
    if (showErrors) {
      showToast(error instanceof Error ? error.message : "Request failed");
    }
  }
}

async function postJson(url) {
  const response = await fetch(url, {
    method: "POST"
  });

  const body = await response.json();
  if (!response.ok) {
    throw new Error(body.message || "Request failed");
  }

  return body;
}

for (const button of actionButtons) {
  button.addEventListener("click", async () => {
    const { action } = button.dataset;
    if (!action) {
      return;
    }

    button.disabled = true;

    try {
      const result = await postJson(`/actions/${encodeURIComponent(action)}`);
      showToast(result.message);
    } catch (error) {
      showToast(error instanceof Error ? error.message : "Action failed");
    } finally {
      await loadStatus();
    }
  });
}

reconnectButton.addEventListener("click", async () => {
  reconnectButton.disabled = true;
  try {
    const result = await postJson("/tv/reconnect");
    showToast(result.message);
  } catch (error) {
    showToast(error instanceof Error ? error.message : "Reconnect failed");
  } finally {
    reconnectButton.disabled = false;
    await loadStatus();
  }
});

refreshButton.addEventListener("click", async () => {
  refreshButton.disabled = true;
  await loadStatus(true);
  refreshButton.disabled = false;
});

await loadStatus();
setInterval(() => {
  void loadStatus();
}, 5000);
