import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

import { AdbRemote } from "./adb.ts";
import { loadAppPort, loadTvConfig } from "./config.ts";
import { ACTION_NAMES } from "./types.ts";

import type { IncomingMessage, ServerResponse } from "node:http";
import type { ActionName } from "./types.ts";

const PUBLIC_DIR = path.resolve(process.cwd(), "public");

const CONTENT_TYPES: Record<string, string> = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8"
};

type ResponseLike = Pick<ServerResponse, "writeHead" | "end">;
type RequestLike = Pick<IncomingMessage, "method" | "url">;

function json(response: ResponseLike, statusCode: number, payload: unknown): void {
  response.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": "no-store"
  });
  response.end(JSON.stringify(payload));
}

function text(response: ResponseLike, statusCode: number, payload: string): void {
  response.writeHead(statusCode, {
    "Content-Type": "text/plain; charset=utf-8",
    "Cache-Control": "no-store"
  });
  response.end(payload);
}

function parseUrlPath(request: RequestLike): string {
  const requestUrl = new URL(request.url ?? "/", "http://127.0.0.1");
  return requestUrl.pathname;
}

function createStaticFilePath(urlPath: string): string {
  if (urlPath === "/") {
    return path.join(PUBLIC_DIR, "index.html");
  }

  const normalizedPath = path.normalize(urlPath).replace(/^(\.\.[/\\])+/, "");
  return path.join(PUBLIC_DIR, normalizedPath);
}

async function serveStatic(response: ServerResponse, urlPath: string): Promise<void> {
  const filePath = createStaticFilePath(urlPath);
  try {
    const file = await readFile(filePath);
    const extension = path.extname(filePath);
    response.writeHead(200, {
      "Content-Type": CONTENT_TYPES[extension] ?? "application/octet-stream",
      "Cache-Control": "no-store"
    });
    response.end(file);
  } catch {
    text(response, 404, "Not found");
  }
}

function isActionName(value: string): value is ActionName {
  return ACTION_NAMES.includes(value as ActionName);
}

export function createApp(remote = new AdbRemote(loadTvConfig())) {
  return createServer(async (request, response) => {
    await handleRequest(request, response, remote);
  });
}

export async function handleRequest(
  request: RequestLike,
  response: ResponseLike,
  remote = new AdbRemote(loadTvConfig())
): Promise<void> {
  const method = request.method ?? "GET";
  const urlPath = parseUrlPath(request);

  if (method === "GET" && urlPath === "/health") {
    json(response, 200, await remote.getHealth());
    return;
  }

  if (method === "GET" && urlPath === "/tv/status") {
    json(response, 200, {
      config: loadTvConfig(),
      state: remote.getConnectionState(),
      logs: remote.getLogs()
    });
    return;
  }

  if (method === "POST" && urlPath === "/tv/reconnect") {
    const result = await remote.reconnect();
    json(response, result.ok ? 200 : 503, result);
    return;
  }

  if (method === "POST" && urlPath.startsWith("/actions/")) {
    const action = decodeURIComponent(urlPath.slice("/actions/".length));
    if (!isActionName(action)) {
      json(response, 400, {
        ok: false,
        message: `Unknown action "${action}".`,
        allowedActions: ACTION_NAMES
      });
      return;
    }

    const result = await remote.sendAction(action);
    json(response, result.ok ? 200 : 503, result);
    return;
  }

  if (method === "GET") {
    await serveStatic(response as ServerResponse, urlPath);
    return;
  }

  text(response, 405, "Method not allowed");
}

function isMainModule(): boolean {
  if (!process.argv[1]) {
    return false;
  }

  return fileURLToPath(import.meta.url) === path.resolve(process.argv[1]);
}

if (isMainModule()) {
  const port = loadAppPort();
  const server = createApp();

  server.listen(port, "127.0.0.1", () => {
    console.log(`TCL TV remote running at http://127.0.0.1:${port}`);
  });
}
