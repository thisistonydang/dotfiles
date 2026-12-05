import { execFile } from "node:child_process";
import { readFile, rm } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";

import streamDeck, {
  action,
  DidReceiveSettingsEvent,
  KeyAction,
  KeyDownEvent,
  SingletonAction,
  WillAppearEvent,
} from "@elgato/streamdeck";

const execFileAsync = promisify(execFile);
const PLUGIN_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const SCRIPTS_DIR = path.join(PLUGIN_DIR, "scripts");
const HELPER_APP = path.join(PLUGIN_DIR, "helper", "Bluetooth Helper.app");
const STATUS_DIR = os.tmpdir();
const REFRESH_INTERVAL_MS = 5_000;

type NoSettings = Record<string, never>;

type HeadphonesSettings = {
  deviceName?: string;
};

type ToggleAppSettings = {
  bundleId?: string;
  target?: string;
};

/** Runs one of the scripts that ship inside the plugin folder. */
async function runScript(name: string, args: string[] = []): Promise<void> {
  await execFileAsync("/bin/bash", [path.join(SCRIPTS_DIR, name), ...args]);
}

let helperRuns = 0;

/**
 * Runs the Bluetooth helper app and returns true if the device is connected.
 * The helper is an app (not a plain script) so macOS can grant it Bluetooth
 * access, which is why it writes its answer to a file.
 */
async function runBluetoothHelper(mode: "status" | "toggle", deviceName: string): Promise<boolean> {
  const statusFile = path.join(STATUS_DIR, `td-controls-bluetooth-${process.pid}-${++helperRuns}.status`);
  try {
    await execFileAsync("/usr/bin/open", ["-W", "-n", HELPER_APP, "--args", mode, deviceName, statusFile]);
    const state = (await readFile(statusFile, "utf8")).trim();
    if (state !== "0" && state !== "1") {
      throw new Error(`Unexpected Bluetooth status: ${state}`);
    }
    return state === "1";
  } finally {
    await rm(statusFile, { force: true });
  }
}

/** Shows an app, or hides it if it's already in front. */
@action({ UUID: "com.tonydang.td-controls.toggle-app" })
class ToggleApp extends SingletonAction<ToggleAppSettings> {
  override async onKeyDown(ev: KeyDownEvent<ToggleAppSettings>): Promise<void> {
    const bundleId = ev.payload.settings.bundleId?.trim();
    if (!bundleId) {
      await ev.action.showAlert();
      return;
    }

    const target = ev.payload.settings.target?.trim();
    try {
      await runScript("toggle-app.sh", target ? [bundleId, target] : [bundleId]);
    } catch (error) {
      streamDeck.logger.error(`Failed to toggle ${bundleId}:`, error);
      await ev.action.showAlert();
    }
  }
}

/** Hides every app window. */
@action({ UUID: "com.tonydang.td-controls.hide-all-apps" })
class HideAllApps extends SingletonAction<NoSettings> {
  override async onKeyDown(ev: KeyDownEvent<NoSettings>): Promise<void> {
    try {
      await runScript("hide-all-apps.sh");
    } catch (error) {
      streamDeck.logger.error("Failed to hide all apps:", error);
      await ev.action.showAlert();
    }
  }
}

/** Connects or disconnects Bluetooth headphones (found by name) and shows their status. */
@action({ UUID: "com.tonydang.td-controls.toggle-headphones" })
class ToggleHeadphones extends SingletonAction<HeadphonesSettings> {
  private refreshing = false;

  constructor() {
    super();
    setInterval(() => void this.refreshAll(), REFRESH_INTERVAL_MS);
  }

  override async onWillAppear(ev: WillAppearEvent<HeadphonesSettings>): Promise<void> {
    if (ev.action.isKey()) await this.refreshAction(ev.action, ev.payload.settings);
  }

  override async onDidReceiveSettings(ev: DidReceiveSettingsEvent<HeadphonesSettings>): Promise<void> {
    if (ev.action.isKey()) await this.refreshAction(ev.action, ev.payload.settings);
  }

  override async onKeyDown(ev: KeyDownEvent<HeadphonesSettings>): Promise<void> {
    const deviceName = ev.payload.settings.deviceName?.trim();
    if (!deviceName) {
      await ev.action.showAlert();
      return;
    }

    try {
      const connected = await runBluetoothHelper("toggle", deviceName);
      await this.updateAction(ev.action, connected);
    } catch (error) {
      streamDeck.logger.error(`Failed to toggle ${deviceName}:`, error);
      await ev.action.showAlert();
    }
  }

  private async refreshAction(
    action: KeyAction<HeadphonesSettings>,
    settings: HeadphonesSettings,
  ): Promise<void> {
    const deviceName = settings.deviceName?.trim();
    if (!deviceName) return;

    try {
      await this.updateAction(action, await runBluetoothHelper("status", deviceName));
    } catch (error) {
      streamDeck.logger.error(`Failed to read the status of ${deviceName}:`, error);
    }
  }

  private async updateAction(action: KeyAction<HeadphonesSettings>, connected: boolean): Promise<void> {
    await Promise.all([action.setState(connected ? 1 : 0), action.setTitle("")]);
  }

  private async refreshAll(): Promise<void> {
    if (this.refreshing) return;
    this.refreshing = true;

    try {
      for (const currentAction of this.actions) {
        if (currentAction.isKey()) {
          await this.refreshAction(currentAction, await currentAction.getSettings());
        }
      }
    } finally {
      this.refreshing = false;
    }
  }
}

streamDeck.logger.setLevel("info");
streamDeck.actions.registerAction(new ToggleApp());
streamDeck.actions.registerAction(new HideAllApps());
streamDeck.actions.registerAction(new ToggleHeadphones());
streamDeck.connect();
