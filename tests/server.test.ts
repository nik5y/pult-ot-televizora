import test from "node:test";
import assert from "node:assert/strict";

import { handleRequest } from "../src/server.ts";

test("unknown actions return a client-safe validation error", async () => {
  const remote = {
    getHealth: async () => ({
      adbInstalled: true,
      backendRunning: true,
      tvConfigured: true,
      tvReachable: true,
      connected: true,
      message: "Ready."
    }),
    getConnectionState: () => ({
      connected: true,
      tvReachable: true,
      lastMessage: "Ready.",
      deviceId: "127.0.0.1:5555",
      updatedAt: new Date().toISOString()
    }),
    getLogs: () => [],
    reconnect: async () => ({ ok: true, message: "Connected." }),
    sendAction: async () => ({
      ok: true,
      action: "home",
      message: "Sent."
    })
  };

  let statusCode = 0;
  let bodyText = "";

  const response = {
    writeHead(code: number) {
      statusCode = code;
      return response;
    },
    end(payload?: string) {
      bodyText = payload ?? "";
      return response;
    }
  };

  await handleRequest(
    {
      method: "POST",
      url: "/actions/not-real"
    },
    response,
    remote as never
  );

  assert.equal(statusCode, 400);
  const body = JSON.parse(bodyText);
  assert.equal(body.ok, false);
  assert.match(body.message, /unknown action/i);
});
