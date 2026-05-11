import test from "node:test";
import assert from "node:assert/strict";

import { loadAppPort, loadTvConfig } from "../src/config.ts";

test("loadTvConfig returns null when TV_HOST is missing", () => {
  const previous = process.env.TV_HOST;
  delete process.env.TV_HOST;

  assert.equal(loadTvConfig(), null);

  if (previous) {
    process.env.TV_HOST = previous;
  }
});

test("loadTvConfig reads host and port from env", () => {
  const previousHost = process.env.TV_HOST;
  const previousPort = process.env.TV_PORT;

  process.env.TV_HOST = "192.168.0.5";
  process.env.TV_PORT = "4000";

  assert.deepEqual(loadTvConfig(), {
    host: "192.168.0.5",
    port: 4000
  });

  if (previousHost) {
    process.env.TV_HOST = previousHost;
  } else {
    delete process.env.TV_HOST;
  }

  if (previousPort) {
    process.env.TV_PORT = previousPort;
  } else {
    delete process.env.TV_PORT;
  }
});

test("loadAppPort falls back to the default for invalid values", () => {
  const previous = process.env.APP_PORT;
  process.env.APP_PORT = "not-a-number";
  assert.equal(loadAppPort(), 4312);

  if (previous) {
    process.env.APP_PORT = previous;
  } else {
    delete process.env.APP_PORT;
  }
});
