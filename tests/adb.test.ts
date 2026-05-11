import test from "node:test";
import assert from "node:assert/strict";

import { AdbRemote } from "../src/adb.ts";

import type { ActionName } from "../src/types.ts";

test("sendAction returns a clear error when adb is missing", async () => {
  const remote = new AdbRemote(
    { host: "127.0.0.1", port: 65535 },
    async (command, args) => {
      if (command === "adb" && args[0] === "version") {
        return {
          code: 1,
          stdout: "",
          stderr: "not found"
        };
      }

      return {
        code: 1,
        stdout: "",
        stderr: ""
      };
    }
  ,
    async () => true
  );

  const result = await remote.sendAction("home");
  assert.equal(result.ok, false);
  assert.match(result.message, /adb is not installed/i);
});

test("reconnect reports configuration errors before trying adb", async () => {
  const remote = new AdbRemote(null, async () => ({
    code: 0,
    stdout: "Android Debug Bridge version 1.0.41",
    stderr: ""
  }));

  const result = await remote.reconnect();
  assert.equal(result.ok, false);
  assert.match(result.message, /TV is not configured/i);
});

test("sendAction maps a supported action to the expected keycode", async () => {
  const invocations: Array<{ command: string; args: string[] }> = [];
  const remote = new AdbRemote(
    { host: "127.0.0.1", port: 65535 },
    async (command, args) => {
      invocations.push({ command, args });

      if (args[0] === "version") {
        return {
          code: 0,
          stdout: "Android Debug Bridge version 1.0.41",
          stderr: ""
        };
      }

      if (args[0] === "devices") {
        return {
          code: 0,
          stdout: "List of devices attached\n127.0.0.1:65535\tdevice\n",
          stderr: ""
        };
      }

      if (args.includes("keyevent")) {
        return {
          code: 0,
          stdout: "",
          stderr: ""
        };
      }

      return {
        code: 0,
        stdout: "",
        stderr: ""
      };
    }
  ,
    async () => true
  );

  const result = await remote.sendAction("volume_up" satisfies ActionName);
  assert.equal(result.ok, true);

  const keyeventCall = invocations.find((entry) => entry.args.includes("keyevent"));
  assert.ok(keyeventCall);
  assert.equal(keyeventCall.args.at(-1), "KEYCODE_VOLUME_UP");
});
