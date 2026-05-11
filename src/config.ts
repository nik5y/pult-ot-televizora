import { existsSync, readFileSync } from "node:fs";
import path from "node:path";

import type { TvConfig } from "./types.ts";

const DEFAULT_APP_PORT = 4312;
const DEFAULT_TV_PORT = 5555;

function parseDotEnvFile(filePath: string): Record<string, string> {
  if (!existsSync(filePath)) {
    return {};
  }

  const file = readFileSync(filePath, "utf8");
  const lines = file.split(/\r?\n/);
  const entries: Record<string, string> = {};

  for (const rawLine of lines) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#")) {
      continue;
    }

    const separatorIndex = line.indexOf("=");
    if (separatorIndex === -1) {
      continue;
    }

    const key = line.slice(0, separatorIndex).trim();
    const value = line.slice(separatorIndex + 1).trim();

    if (key && !(key in entries)) {
      entries[key] = value;
    }
  }

  return entries;
}

function getLocalEnv(): Record<string, string> {
  const localEnvPath = path.resolve(process.cwd(), ".env");
  return parseDotEnvFile(localEnvPath);
}

function getEnvValue(key: string): string | undefined {
  return process.env[key] ?? getLocalEnv()[key];
}

function parsePort(value: string | undefined, fallback: number): number {
  if (!value) {
    return fallback;
  }

  const parsed = Number.parseInt(value, 10);
  if (!Number.isFinite(parsed) || parsed <= 0 || parsed > 65535) {
    return fallback;
  }

  return parsed;
}

export function loadTvConfig(): TvConfig | null {
  const host = getEnvValue("TV_HOST")?.trim();
  if (!host) {
    return null;
  }

  return {
    host,
    port: parsePort(getEnvValue("TV_PORT"), DEFAULT_TV_PORT)
  };
}

export function loadAppPort(): number {
  return parsePort(getEnvValue("APP_PORT"), DEFAULT_APP_PORT);
}
