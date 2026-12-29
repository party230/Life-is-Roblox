// Renders the v4 UI mockups (ui.html) to PNG. Usage (repo root): node tools/mockups/v4/render.mjs [screen ...]
import { chromium } from "playwright-core";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const outDir = "assets/mockups/v4";

let exe = process.env.CHROMIUM_PATH;
const root = process.env.PLAYWRIGHT_BROWSERS_PATH || "/opt/pw-browsers";
if (!exe && fs.existsSync(root)) {
	for (const d of fs.readdirSync(root).filter((d) => d.startsWith("chromium_headless_shell"))) {
		for (const rel of ["chrome-linux/headless_shell", "chrome-headless-shell-linux64/chrome-headless-shell"]) {
			const p = path.join(root, d, rel);
			if (fs.existsSync(p)) exe = p;
		}
	}
}
const browser = await chromium.launch({ executablePath: exe, args: ["--allow-file-access-from-files"] });
const url = (s) => `${pathToFileURL(path.join(here, "ui.html")).href}?screen=${s}`;
const probe = await browser.newPage();
await probe.goto(url("battle"));
const names = process.argv.length > 2 ? process.argv.slice(2) : await probe.evaluate(() => window.SCREEN_NAMES);
fs.mkdirSync(outDir, { recursive: true });
await Promise.all(
	names.map(async (s) => {
		const page = await browser.newPage({ viewport: { width: 2000, height: 900 } });
		page.on("pageerror", (e) => console.error("page error:", s, e.message));
		await page.goto(url(s));
		await page.evaluate(() => document.fonts.ready);
		await page.waitForTimeout(150);
		// flag anything that spills out of its panel
		const spill = await page.evaluate(() =>
			[...document.querySelectorAll(".panel")].filter((p) => p.scrollHeight > p.clientHeight + 2).map((p) => p.scrollHeight - p.clientHeight),
		);
		if (spill.length) console.warn(`${s}: content overflows its panel by ${spill} px`);
		const out = path.join(outDir, `ui-${s}.png`);
		await page.screenshot({ path: out });
		console.log("wrote", out);
	}),
);
await browser.close();
