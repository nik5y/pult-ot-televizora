export const ACTION_NAMES = [
  "up",
  "down",
  "left",
  "right",
  "enter",
  "back",
  "home",
  "volume_up",
  "volume_down",
  "mute"
] as const;

export type ActionName = (typeof ACTION_NAMES)[number];

export type HealthResponse = {
  adbInstalled: boolean;
  backendRunning: boolean;
  tvConfigured: boolean;
  tvReachable: boolean;
  connected: boolean;
  message: string;
};

export type ActionResponse = {
  ok: boolean;
  action: ActionName;
  message: string;
};

export type TvConfig = {
  host: string;
  port: number;
};

export type ConnectionState = {
  connected: boolean;
  tvReachable: boolean;
  lastMessage: string;
  deviceId: string;
  updatedAt: string;
};

export type CommandLogEntry = {
  timestamp: string;
  action: string;
  ok: boolean;
  message: string;
};
