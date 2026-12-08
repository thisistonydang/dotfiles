/**
 * Plannotator in Rex
 *
 * Opens Plannotator reviews in a terminal-browser split next to Pi, when Pi
 * runs in Rex. Outside Rex, reviews open in the normal browser.
 *
 * It works by pointing PLANNOTATOR_BROWSER at open-review.sh for this Pi
 * process. Plannotator reads that variable each time it opens a review.
 * If you already set PLANNOTATOR_BROWSER yourself, this leaves it alone.
 *
 * To turn it off, delete or rename this folder, then run /reload.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { accessSync, chmodSync, constants } from "node:fs";
import { fileURLToPath } from "node:url";

export default function (_pi: ExtensionAPI) {
	if (process.env.PLANNOTATOR_BROWSER?.trim()) return;

	const script = fileURLToPath(new URL("./open-review.sh", import.meta.url));

	// Git can lose the executable bit, and Plannotator runs the file directly.
	try {
		accessSync(script, constants.X_OK);
	} catch {
		chmodSync(script, 0o755);
	}

	process.env.PLANNOTATOR_BROWSER = script;
}
