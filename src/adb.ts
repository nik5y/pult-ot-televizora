import { spawn } from "node:child_process";
import net from "node:net";

import type {
  ActionName,
  ActionResponse,
  CommandLogEntry,
  ConnectionState,
  HealthResponse,
  TvConfig
} from "./types.ts";

const ACTION_TO_KEYCODE: Record<ActionName, string> = {
  up: "KEYCODE_DPAD_UP",
  down: "KEYCODE_DPAD_DOWN",
  left: "KEYCODE_DPAD_LEFT",
  right: "KEYCODE_DPAD_RIGHT",
  enter: "KEYCODE_DPAD_CENTER",
  back: "KEYCODE_BACK",
  home: "KEYCODE_HOME",
  volume_up: "KEYCODE_VOLUME_UP",
  volume_down: "KEYCODE_VOLUME_DOWN",
  mute: "KEYCODE_MUTE"
};

const MAX_LOG_ENTRIES = 20;

type ExecResult = {
  code: number;
  stdout: string;
  stderr: string;
};

type ExecRunner = (
  command: string,
  args: string[],
  timeoutMs?: number
) => Promise<ExecResult>;

type ReachabilityChecker = (host: string, port: number, timeoutMs?: number) => Promise<boolean>;

export class AdbRemote {
  private readonly tvConfig: TvConfig | null;
  private readonly deviceId: string | null;
  private readonly execRunner: ExecRunner;
  private readonly reachabilityChecker: ReachabilityChecker;
  private readonly logs: CommandLogEntry[] = [];
  private state: ConnectionState;

  constructor(tvConfig: TvConfig | null, execRunner?: ExecRunner, reachabilityChecker?: ReachabilityChecker) {
    this.tvConfig = tvConfig;
    this.deviceId = tvConfig ? `${tvConfig.host}:${tvConfig.port}` : null;
    this.execRunner = execRunner ?? runCommand;
    this.reachabilityChecker = reachabilityChecker ?? isTcpReachable;
    this.state = {
      connected: false,
      tvReachable: false,
      lastMessage: tvConfig ? "Awaiting first connection check." : "TV is not configured.",
      deviceId: this.deviceId ?? "",
      updatedAt: new Date().toISOString()
    };
  }

  private log(action: string, ok: boolean, message: string): void {
    this.logs.unshift({
      timestamp: new Date().toISOString(),
      action,
      ok,
      message
    });

    if (this.logs.length > MAX_LOG_ENTRIES) {
      this.logs.length = MAX_LOG_ENTRIES;
    }
  }

  private updateState(partial: Partial<ConnectionState>): void {
    this.state = {
      ...this.state,
      ...partial,
      updatedAt: new Date().toISOString()
    };
  }

  getLogs(): CommandLogEntry[] {
    return [...this.logs];
  }

  getConnectionState(): ConnectionState {
    return { ...this.state };
  }

  async getHealth(): Promise<HealthResponse> {
    const adbInstalled = await this.isAdbInstalled();
    const tvConfigured = Boolean(this.tvConfig);
    const tvReachable = this.tvConfig
      ? await this.reachabilityChecker(this.tvConfig.host, this.tvConfig.port)
      : false;
    const connected = adbInstalled && this.deviceId ? await this.isConnected() : false;

    let message = "Ready.";
    if (!adbInstalled) {
      message = "adb is not installed or not available on PATH.";
    } else if (!tvConfigured) {
      message = "TV is not configured. Add TV_HOST to .env.";
    } else if (!tvReachable) {
      message = "TV is configured but not reachable on the network.";
    } else if (!connected) {
      message = "TV is reachable but adb is not connected yet.";
    }

    this.updateState({
      connected,
      tvReachable,
      lastMessage: message
    });

    return {
      adbInstalled,
      backendRunning: true,
      tvConfigured,
      tvReachable,
      connected,
      message
    };
  }

  async reconnect(): Promise<{ ok: boolean; message: string }> {
    const adbInstalled = await this.isAdbInstalled();
    if (!adbInstalled) {
      const message = "adb is not installed or not available on PATH.";
      this.updateState({ connected: false, lastMessage: message });
      this.log("reconnect", false, message);
      return { ok: false, message };
    }

    if (!this.tvConfig || !this.deviceId) {
      const message = "TV is not configured. Add TV_HOST to .env.";
      this.updateState({ connected: false, tvReachable: false, lastMessage: message });
      this.log("reconnect", false, message);
      return { ok: false, message };
    }

    const reachable = await this.reachabilityChecker(this.tvConfig.host, this.tvConfig.port);
    if (!reachable) {
      const message = `TV ${this.deviceId} is not reachable. Check Wi-Fi, IP, and wireless debugging.`;
      this.updateState({ connected: false, tvReachable: false, lastMessage: message });
      this.log("reconnect", false, message);
      return { ok: false, message };
    }

    const result = await this.execRunner("adb", ["connect", this.deviceId], 6_000);
    const output = `${result.stdout}\n${result.stderr}`.trim();
    const connected = await this.isConnected();
    const ok = result.code === 0 || connected;
    const message = ok
      ? output || `Connected to ${this.deviceId}.`
      : output || `Failed to connect to ${this.deviceId}.`;

    this.updateState({ connected, tvReachable: true, lastMessage: message });
    this.log("reconnect", ok, message);
    return { ok, message };
  }

  async sendAction(action: ActionName): Promise<ActionResponse> {
    if (!(await this.isAdbInstalled())) {
      const message = "adb is not installed or not available on PATH.";
      this.updateState({ connected: false, lastMessage: message });
      this.log(action, false, message);
      return { ok: false, action, message };
    }

    if (!this.tvConfig || !this.deviceId) {
      const message = "TV is not configured. Add TV_HOST to .env.";
      this.updateState({ connected: false, tvReachable: false, lastMessage: message });
      this.log(action, false, message);
      return { ok: false, action, message };
    }

    const ready = await this.ensureConnected();
    if (!ready.ok) {
      this.log(action, false, ready.message);
      return { ok: false, action, message: ready.message };
    }

    const keycode = ACTION_TO_KEYCODE[action];
    const result = await this.execRunner(
      "adb",
      ["-s", this.deviceId, "shell", "input", "keyevent", keycode],
      5_000
    );
    const output = `${result.stdout}\n${result.stderr}`.trim();
    const ok = result.code === 0;
    const message = ok
      ? `Sent ${action} (${keycode}) to ${this.deviceId}.`
      : output || `Failed to send ${action} to ${this.deviceId}.`;

    this.updateState({ connected: ok, tvReachable: true, lastMessage: message });
    this.log(action, ok, message);
    return { ok, action, message };
  }

  private async ensureConnected(): Promise<{ ok: boolean; message: string }> {
    const reachable = this.tvConfig
      ? await this.reachabilityChecker(this.tvConfig.host, this.tvConfig.port)
      : false;
    this.updateState({ tvReachable: reachable });

    if (!reachable) {
      const message = `TV ${this.deviceId} is not reachable.`;
      this.updateState({ connected: false, lastMessage: message });
      return { ok: false, message };
    }

    if (await this.isConnected()) {
      this.updateState({
        connected: true,
        lastMessage: `Connected to ${this.deviceId}.`
      });
      return { ok: true, message: `Connected to ${this.deviceId}.` };
    }

    const reconnectResult = await this.reconnect();
    return reconnectResult.ok
      ? { ok: true, message: reconnectResult.message }
      : { ok: false, message: reconnectResult.message };
  }

  private async isAdbInstalled(): Promise<boolean> {
    const result = await this.execRunner("adb", ["version"], 5_000);
    return result.code === 0;
  }

  private async isConnected(): Promise<boolean> {
    if (!this.deviceId) {
      return false;
    }

    const result = await this.execRunner("adb", ["devices"], 5_000);
    if (result.code !== 0) {
      return false;
    }

    const lines = result.stdout.split(/\r?\n/).map((line) => line.trim());
    return lines.some((line) => line === `${this.deviceId}\tdevice`);
  }
}

async function runCommand(command: string, args: string[], timeoutMs = 5_000): Promise<ExecResult> {
  return new Promise((resolve) => {
    const child = spawn(command, args, {
      stdio: ["ignore", "pipe", "pipe"]
    });

    let stdout = "";
    let stderr = "";
    let settled = false;

    const finish = (code: number, extraError = "") => {
      if (settled) {
        return;
      }

      settled = true;
      resolve({
        code,
        stdout: stdout.trim(),
        stderr: [stderr.trim(), extraError.trim()].filter(Boolean).join("\n").trim()
      });
    };

    const timer = setTimeout(() => {
      child.kill("SIGTERM");
      finish(124, `Command timed out after ${timeoutMs}ms.`);
    }, timeoutMs);

    child.stdout.on("data", (chunk: Buffer | string) => {
      stdout += chunk.toString();
    });

    child.stderr.on("data", (chunk: Buffer | string) => {
      stderr += chunk.toString();
    });

    child.on("error", (error) => {
      clearTimeout(timer);
      finish(1, error.message);
    });

    child.on("close", (code) => {
      clearTimeout(timer);
      finish(code ?? 1);
    });
  });
}

async function isTcpReachable(host: string, port: number, timeoutMs = 1_500): Promise<boolean> {
  return new Promise((resolve) => {
    const socket = new net.Socket();
    let settled = false;

    const finish = (value: boolean) => {
      if (settled) {
        return;
      }

      settled = true;
      socket.destroy();
      resolve(value);
    };

    socket.setTimeout(timeoutMs);
    socket.once("connect", () => finish(true));
    socket.once("timeout", () => finish(false));
    socket.once("error", () => finish(false));
    socket.connect(port, host);
  });
}
