// Draws build/ui.json (the game's real UI tree, from ui.luau) to PNGs in headless Chromium, over a world render.
// Usage (repo root): node tools/preview/ui.mjs build/ui.json assets/previews
// Stand-ins: fonts are the open versions of Roblox's Fredoka One and Nunito; 3D previews on cards are model portraits.
// Prints a warning for any text wider than the box it sits in.
import { chromium } from "playwright-core";
import fs from "node:fs";
import path from "node:path";

const [, , input, outDir] = process.argv;
const W = 1440, H = 664;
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

const data64 = (file, type) => `data:${type};base64,${fs.readFileSync(file).toString("base64")}`;
const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;");
const css = (c, a = 1) => `rgba(${c.join(",")},${a})`;
const len = (scale, offset) => (scale ? `calc(${scale * 100}% + ${offset}px)` : `${offset}px`);

// drawn by portraits.luau through the card's own camera
function portrait({ species, variant, size }) {
	return data64(`build/portraits/${species}-${variant}-${size.join("x")}.png`, "image/png");
}

function html(n, inFlow) {
	if (!n.visible) return "";
	const s = [];
	const isText = n.text !== undefined && n.text !== "";
	const autoX = n.auto.includes("X");
	if (inFlow) s.push("position:relative", "flex:none");
	else {
		s.push("position:absolute", `left:${len(n.pos[0], n.pos[1])}`, `top:${len(n.pos[2], n.pos[3])}`);
		s.push(`transform:translate(${-n.anchor[0] * 100}%,${-n.anchor[1] * 100}%)`);
	}
	s.push(`z-index:${n.z}`, `height:${len(n.size[2], n.size[3])}`);
	s.push(autoX ? `width:max-content;min-width:${n.size[1]}px` : `width:${len(n.size[0], n.size[1])}`);
	if (n.alpha > 0) s.push(`background:${css(n.color, n.alpha)}`);
	if (n.corner) s.push(`border-radius:${n.corner[0] > 0 ? "999px" : n.corner[1] + "px"}`);
	if (n.stroke && !isText) {
		s.push(`box-shadow:0 0 0 ${n.stroke.width}px ${n.stroke.rainbow ? "#ff5cd6" : css(n.stroke.color)}`);
	}
	if (n.clip) s.push("overflow:hidden");
	if (n.padding) s.push(`padding:0 ${n.padding[1]}px 0 ${n.padding[0]}px`);
	const flows = autoX && !isText;
	if (flows) s.push("display:flex", "align-items:center", `gap:${n.gap ?? 0}px`);
	let inner = "";
	if (isText) {
		const justify = { Left: "flex-start", Center: "center", Right: "flex-end" }[n.align];
		s.push("display:flex", "align-items:center", `justify-content:${justify}`, "white-space:pre");
		s.push(`font:${n.font === "Nunito" ? 700 : 600} ${n.textSize}px/1.15 ${n.font}, "Noto Color Emoji"`);
		s.push(`color:${css(n.textColor)}`, `text-align:${n.align.toLowerCase()}`);
		if (n.stroke) s.push(`-webkit-text-stroke:${n.stroke.width * 2}px ${css(n.stroke.color)}`, "paint-order:stroke fill");
		if (n.fit) s.push("white-space:normal", `font-size:${n.fit}px`);
		inner = `<span class="t"${n.fit ? " data-fit" : ""}>${esc(n.text)}</span>`;
	}
	if (n.brainrot) inner = `<img src="${portrait(n.brainrot)}" style="width:100%;height:100%;object-fit:contain">`;
	if (n.canvas > n.size[3])
		inner += `<div style="position:absolute;right:0;top:0;border-radius:5px;width:${n.bar.width}px;height:${(100 * n.size[3]) / n.canvas}%;background:${css(n.bar.color)}"></div>`;
	const kids = Object.values(n.children).map((c) => html(c, flows)).join("");
	const box = n.alpha > 0 && !isText ? " data-box" : "";
	return `<div${box} data-name="${esc(n.name)}" style="${esc(s.join(";")).replace(/"/g, "'")}">${inner}${kids}</div>`;
}

const scenes = JSON.parse(fs.readFileSync(input, "utf8"));
const fonts = ["Fredoka", "Nunito"]
	.map((f) => `@font-face{font-family:${f};font-weight:200 1000;src:url(${data64(`tools/mockups/fonts/${f}-VF.ttf`, "font/ttf")})}`)
	.join("");
fs.mkdirSync(outDir, { recursive: true });
const browser = await chromium.launch({ executablePath: exe });
await Promise.all(
	scenes.map(async (scene) => {
		const page = await browser.newPage({ viewport: { width: W, height: H }, deviceScaleFactor: 2 });
		const bg = path.join(outDir, scene.background);
		const background = fs.existsSync(bg) ? `url(${data64(bg, "image/png")}) center/cover` : "#7ec0ee";
		await page.setContent(
			`<style>${fonts}*{box-sizing:border-box}body{margin:0}#s{position:relative;width:${W}px;height:${H}px;overflow:hidden;background:${background}}</style><div id="s">${html(scene.root)}</div>`,
		);
		await page.evaluate(() => document.fonts.ready);
		await page.evaluate(() => {
			for (const t of document.querySelectorAll("[data-fit]")) {
				const box = t.parentElement, max = parseFloat(getComputedStyle(box).fontSize);
				for (let size = max; size > 5 && (t.offsetWidth > box.clientWidth || t.scrollWidth > box.clientWidth || t.offsetHeight > box.clientHeight + 1); size -= 0.5)
					box.style.fontSize = `${size}px`;
			}
		});
		const spills = await page.evaluate(() =>
			[...document.querySelectorAll(".t")].flatMap((t) => {
				const box = t.parentElement.closest("[data-box]");
				if (!box) return [];
				const a = t.getBoundingClientRect(), b = box.getBoundingClientRect();
				const over = Math.max(b.left - a.left, a.right - b.right);
				return over > 1 ? [`"${t.textContent}" is ${Math.round(over)} px wider than ${box.dataset.name}`] : [];
			}),
		);
		for (const s of spills) console.warn(`${scene.name}: ${s}`);
		const out = path.join(outDir, `${scene.name}.png`);
		await page.screenshot({ path: out });
		console.log("wrote", out);
	}),
);
await browser.close();
