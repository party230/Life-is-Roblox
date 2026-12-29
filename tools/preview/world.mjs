// Renders build/world.json (from world.luau) to PNGs with three.js in headless Chromium.
// Usage (repo root): node tools/preview/world.mjs build/world.json assets/previews [shots.json]
// shots.json overrides the default shots: [{ name, mode, camera, target, frame?, world?, ortho?, ... }]
import { chromium } from "playwright-core";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const [, , input, outDir, shotsFile] = process.argv;

// Camera shots. Plot-local unless `world`: x across the base, y up, -z toward the gate and the hub.
const SHOTS = [
	{ name: "world-map-topdown", mode: "day", world: true, camera: [0, 900, 0], target: [0, 0, 0], ortho: 390, width: 1600, height: 1600, labelDistance: 0, shadowRadius: 420 },
	{ name: "world-hub-day", mode: "day", world: true, camera: [140, 72, 88], target: [-14, 2, -8], fov: 50, labelDistance: 260, shadowRadius: 170 },
	{ name: "world-conveyor-day", mode: "day", world: true, camera: [-60, 12, 74], target: [-8, 5.5, 44], fov: 56, labelDistance: 110, shadowRadius: 110 },
	{ name: "world-portal-day", mode: "day", world: true, camera: [104, 17, -22], target: [50, 12, 2], fov: 62, labelDistance: 110, shadowRadius: 110 },
	{ name: "world-colosseum-day", mode: "day", world: true, camera: [-11, 27, -44], target: [2, 13, 8], fov: 70, labelDistance: 80, shadowRadius: 80 },
	{ name: "world-base-day", mode: "day", camera: [26, 74, -60], target: [0, 0, -1], fov: 52, labelDistance: 110 },
	{ name: "world-pedestals-day", mode: "day", camera: [-14, 11, -38], target: [4, 4.5, 2], fov: 64, labelDistance: 62 },
	{ name: "world-pedestals-others-day", mode: "day", frame: "neighbourBase", camera: [-14, 11, -38], target: [4, 4.5, 2], fov: 64, labelDistance: 62, hideOwner: true },
	{ name: "world-hub-night", mode: "night", world: true, camera: [140, 58, 88], target: [-14, 4, -8], fov: 50, labelDistance: 200, shadowRadius: 170, maxLights: 16 },
];

const FILES = {
	"/": [path.join(here, "world.html"), "text/html"],
	"/world.js": [path.join(here, "world.js"), "text/javascript"],
	"/three.module.js": [path.join(here, "node_modules/three/build/three.module.js"), "text/javascript"],
	"/world.json": [path.resolve(input), "application/json"],
	"/Fredoka.ttf": [path.join(here, "../mockups/fonts/Fredoka-VF.ttf"), "font/ttf"],
};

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
const data = JSON.parse(fs.readFileSync(input, "utf8"));
fs.mkdirSync(outDir, { recursive: true });
const shots = shotsFile ? JSON.parse(fs.readFileSync(shotsFile, "utf8")) : SHOTS;

async function renderAll(list) {
	const browser = await chromium.launch({
		executablePath: exe,
		args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"],
	});
	const page = await browser.newPage({ viewport: { width: 1600, height: 1600 } });
	page.on("console", (m) => m.type() === "error" && console.error("page:", m.text()));
	page.on("pageerror", (e) => console.error("page error:", e.message));
	await page.route("http://preview.local/**", (route) => {
		const url = new URL(route.request().url());
		let file = FILES[url.pathname];
		if (!file && url.pathname.startsWith("/addons/")) {
			file = [path.join(here, "node_modules/three/examples/jsm", url.pathname.slice(8)), "text/javascript"];
		}
		if (!file || !fs.existsSync(file[0])) return route.fulfill({ status: 404, body: "not found" });
		route.fulfill({ body: fs.readFileSync(file[0]), contentType: file[1] });
	});
	await page.goto("http://preview.local/");
	await page.waitForFunction(() => typeof window.renderShot === "function");
	for (const s of list) {
		const shot = s.stall ? stallShot(data, s) : s;
		await page.evaluate((shot) => window.renderShot(shot), shot);
		const out = path.join(outDir, `${s.name}.png`);
		await page.locator("canvas").screenshot({ path: out, omitBackground: !!shot.transparent });
		console.log("wrote", out);
	}
	await browser.close();
}
// software rendering is slow: share the shots between three browsers
await Promise.all([0, 1, 2].map((k) => renderAll(shots.filter((_, i) => i % 3 === k))));
