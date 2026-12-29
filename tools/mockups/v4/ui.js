// Rot Shift v4 UI mockups. Plain DOM, rendered to PNG by render.mjs. Page: ui.html?screen=<name>
// Note tags: a § number = from the design doc, "new" = a default the doc leaves open, "fix"/"ask" = needs an answer.

// Simple flat food icons (SVG, 100x100)
function icon(id) {
	const o = (s) => `<svg viewBox="0 0 100 100" class="icon">${s}</svg>`;
	const plate = `<ellipse cx="50" cy="78" rx="40" ry="11" fill="#fff" stroke="#1B1530" stroke-width="4"/>`;
	switch (id) {
		case "breadstick":
			return o(plate + `<rect x="18" y="52" width="66" height="16" rx="8" fill="#D9A55B" stroke="#1B1530" stroke-width="4" transform="rotate(-14 50 60)"/><circle cx="34" cy="62" r="2" fill="#fff"/><circle cx="52" cy="57" r="2" fill="#fff"/><circle cx="68" cy="53" r="2" fill="#fff"/>`);
		case "olive":
			return o(plate + `<ellipse cx="38" cy="62" rx="14" ry="11" fill="#6B8E23" stroke="#1B1530" stroke-width="4"/><ellipse cx="62" cy="60" rx="14" ry="11" fill="#556B2F" stroke="#1B1530" stroke-width="4"/><circle cx="62" cy="60" r="4" fill="#E0262C"/>`);
		case "crust":
			return o(plate + `<path d="M20 66 Q50 40 80 66" fill="none" stroke="#C8873A" stroke-width="12" stroke-linecap="round"/><path d="M20 66 Q50 40 80 66" fill="none" stroke="#1B1530" stroke-width="3" stroke-linecap="round" opacity=".5"/>`);
		case "slice":
			return o(`<path d="M50 88 L18 26 Q50 12 82 26 Z" fill="#FFC94A" stroke="#1B1530" stroke-width="4" stroke-linejoin="round"/><path d="M18 26 Q50 12 82 26 L78 34 Q50 22 22 34 Z" fill="#C8873A" stroke="#1B1530" stroke-width="3"/><circle cx="45" cy="45" r="7" fill="#D9442B"/><circle cx="60" cy="58" r="6" fill="#D9442B"/><circle cx="48" cy="68" r="5" fill="#D9442B"/>`);
		case "knots":
			return o(plate + [30, 50, 70].map((x) => `<circle cx="${x}" cy="62" r="11" fill="#E8B866" stroke="#1B1530" stroke-width="4"/><path d="M${x - 5} 60 q5 -6 10 0" stroke="#7A9A3A" stroke-width="3" fill="none"/>`).join(""));
		case "spaghetti":
			return o(`<path d="M14 52 h72 q-4 34 -36 34 q-32 0 -36 -34z" fill="#fff" stroke="#1B1530" stroke-width="4"/><ellipse cx="50" cy="50" rx="34" ry="12" fill="#F2D06B" stroke="#1B1530" stroke-width="4"/><circle cx="42" cy="46" r="6" fill="#8B3A2E"/><circle cx="58" cy="48" r="6" fill="#8B3A2E"/><path d="M30 50 q8 -8 16 0 q8 8 16 0 q6 -6 10 0" stroke="#D9A33B" stroke-width="3" fill="none"/>`);
		case "sub":
			return o(plate + `<rect x="14" y="48" width="72" height="22" rx="11" fill="#D9A55B" stroke="#1B1530" stroke-width="4"/>${[30, 44, 58, 72].map((x) => `<circle cx="${x}" cy="54" r="6" fill="#8B3A2E" stroke="#1B1530" stroke-width="2"/>`).join("")}<rect x="18" y="58" width="64" height="5" fill="#D9442B"/>`);
		case "lasagna":
			return o(plate + `<rect x="24" y="36" width="52" height="36" rx="4" fill="#F2C46B" stroke="#1B1530" stroke-width="4"/>${[46, 56, 64].map((y) => `<rect x="24" y="${y}" width="52" height="4" fill="#D9442B"/>`).join("")}<rect x="24" y="36" width="52" height="7" fill="#FFE9A8"/>`);
		case "risotto":
			return o(`<path d="M16 46 h68 v26 q0 12 -12 12 h-44 q-12 0 -12 -12z" fill="#5A5E66" stroke="#1B1530" stroke-width="4"/><ellipse cx="50" cy="46" rx="34" ry="10" fill="#F5E6B8" stroke="#1B1530" stroke-width="4"/><circle cx="40" cy="44" r="3" fill="#7A9A3A"/><circle cx="58" cy="47" r="3" fill="#7A9A3A"/><rect x="8" y="50" width="10" height="6" rx="3" fill="#2B2E35"/><rect x="82" y="50" width="10" height="6" rx="3" fill="#2B2E35"/>`);
		case "gelato":
			return o(`<path d="M36 52 L50 92 L64 52 Z" fill="#E8B866" stroke="#1B1530" stroke-width="4" stroke-linejoin="round"/><circle cx="50" cy="46" r="15" fill="#FFF1B5" stroke="#1B1530" stroke-width="4"/><circle cx="50" cy="30" r="13" fill="#B6F0B0" stroke="#1B1530" stroke-width="4"/><circle cx="50" cy="16" r="11" fill="#FFB3C7" stroke="#1B1530" stroke-width="4"/>`);
		case "tiramisu":
			return o(plate + `<rect x="22" y="34" width="56" height="38" rx="5" fill="#F5E6CF" stroke="#1B1530" stroke-width="4"/><rect x="22" y="48" width="56" height="6" fill="#7A4A24"/><rect x="22" y="34" width="56" height="9" fill="#5C3A1E"/>`);
		case "cannolo":
			return o(`<rect x="18" y="38" width="64" height="26" rx="13" fill="#FFD23F" stroke="#1B1530" stroke-width="4" transform="rotate(-12 50 51)"/><ellipse cx="22" cy="58" rx="8" ry="12" fill="#FFF8EC" stroke="#1B1530" stroke-width="4" transform="rotate(-12 50 51)"/><ellipse cx="80" cy="45" rx="8" ry="12" fill="#FFF8EC" stroke="#1B1530" stroke-width="4" transform="rotate(-12 50 51)"/><path d="M40 30 l4 -8 l4 8 l8 4 l-8 4 l-4 8 l-4 -8 l-8 -4z" fill="#fff"/>`);
		case "truffle":
			return o(plate + `<ellipse cx="50" cy="64" rx="34" ry="12" fill="#F2D06B" stroke="#1B1530" stroke-width="4"/><path d="M26 62 q8 -10 16 0 q8 10 16 0 q8 -10 16 0" stroke="#D9A33B" stroke-width="3" fill="none"/><circle cx="44" cy="54" r="7" fill="#2B1E14" stroke="#1B1530" stroke-width="2"/><circle cx="60" cy="56" r="5" fill="#3B2A1C"/>`);
		case "banquet":
			return o(`<ellipse cx="50" cy="74" rx="44" ry="14" fill="#FFD23F" stroke="#1B1530" stroke-width="4"/><ellipse cx="50" cy="56" rx="24" ry="17" fill="#B5651D" stroke="#1B1530" stroke-width="4"/><rect x="66" y="44" width="16" height="6" rx="3" fill="#FFF8EC" stroke="#1B1530" stroke-width="3" transform="rotate(-30 74 47)"/><circle cx="26" cy="68" r="6" fill="#D9442B"/><circle cx="76" cy="70" r="6" fill="#3DDC84"/>`);
		case "crate":
			return o(`<rect x="14" y="34" width="72" height="52" rx="6" fill="#C8873A" stroke="#1B1530" stroke-width="4"/><path d="M14 52 h72 M14 70 h72" stroke="#1B1530" stroke-width="3"/><circle cx="34" cy="28" r="10" fill="#FFB3C7" stroke="#1B1530" stroke-width="3"/><path d="M48 32 L60 12 L72 32Z" fill="#FFC94A" stroke="#1B1530" stroke-width="3"/>`);
		case "royal":
			return o(`<ellipse cx="50" cy="76" rx="44" ry="12" fill="#B98CFF" stroke="#1B1530" stroke-width="4"/><path d="M14 74 q36 -70 72 0z" fill="#E8E8F0" stroke="#1B1530" stroke-width="4"/><circle cx="50" cy="30" r="6" fill="#FFD23F" stroke="#1B1530" stroke-width="3"/><path d="M30 18 l6 8 l7 -10 l7 10 l7 -10 l7 10 l6 -8 v12 h-40z" fill="#FFD23F" stroke="#1B1530" stroke-width="3" transform="translate(0 -10)"/>`);
		case "espresso":
			return o(`<circle cx="50" cy="50" r="44" fill="#2A1B5C"/><circle cx="22" cy="24" r="2" fill="#fff"/><circle cx="80" cy="30" r="2" fill="#fff"/><circle cx="74" cy="80" r="2" fill="#fff"/><path d="M28 44 h44 v22 q0 16 -22 16 q-22 0 -22 -16z" fill="#fff" stroke="#1B1530" stroke-width="4"/><path d="M72 50 q12 0 12 8 q0 8 -12 8" fill="none" stroke="#1B1530" stroke-width="4"/><ellipse cx="50" cy="45" rx="22" ry="5" fill="#5C3A1E"/><path d="M42 36 q4 -8 0 -14 M54 36 q4 -8 0 -14" stroke="#B98CFF" stroke-width="3" fill="none"/>`);
		case "nonna":
			return o(`<rect x="22" y="16" width="56" height="70" rx="6" fill="#FFF4E0" stroke="#1B1530" stroke-width="4"/><path d="M32 32 h36 M32 44 h36 M32 56 h24" stroke="#C8873A" stroke-width="4" stroke-linecap="round"/><circle cx="66" cy="70" r="12" fill="#E0262C" stroke="#1B1530" stroke-width="3"/><path d="M60 70 l4 4 l8 -8" stroke="#fff" stroke-width="3" fill="none"/>`);
	}
	return "";
}

const robuxIcon = `<svg viewBox="0 0 24 24" class="rbx"><path d="M12 1.5 21 6.75v10.5L12 22.5 3 17.25V6.75Z" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linejoin="round"/><rect x="9" y="9" width="6" height="6" rx="1" fill="currentColor"/></svg>`;

const RARITY = { Common: "#C9CED8", Uncommon: "#5BD15B", Rare: "#4DA3FF", Epic: "#B15CFF", Legendary: "#FFB21E", Mythic: "#FF466E", Secret: "#2B2735" };
const TYPE = { Fire: ["🔥", "#FF7A3D"], Water: ["💧", "#38A7FF"], Nature: ["🌿", "#4FC95A"], Electric: ["⚡", "#D99A00"] };
const INCOME = { Common: "$2", Uncommon: "$10", Rare: "$45", Epic: "$250", Legendary: "$1.6K", Mythic: "$10K", Secret: "$70K" };
const ROSTER = ["toastronaut", "pickelbo", "mushmallow", "lampion", "teapotamus", "thunderpuff"];
const cap = (s) => s[0].toUpperCase() + s.slice(1);
const face = (id, size, extra = "") => `<div class="face" style="width:${size}px;height:${size}px;${extra}"><img src="art/${id}.png"></div>`;
const rar = (r) => `<span class="chip2" style="background:${RARITY[r]}">${r}</span>`;
const typ = (t) => `<span class="chip2" style="background:${TYPE[t][1]}">${TYPE[t][0]} ${t}</span>`;
const mut = (m) => `<span class="chip2" style="background:${{ Gold: "#F2A50C", Rainbow: "linear-gradient(90deg,#FF5C5C,#FFD23F,#3DDC84,#4DA3FF,#B15CFF)", Dark: "#2B0A10" }[m]}">${m}</span>`;
const hpColor = (v) => (v <= 0.25 ? "var(--red)" : v <= 0.5 ? "var(--yellow)" : "var(--green)");
const loyColor = (v) => (v <= 0.1 ? "var(--red)" : v <= 0.25 ? "var(--yellow)" : "var(--green)");
const long = (v, color, text = "", style = "") => `<div class="long" style="${style}"><i style="width:${v * 100}%;background:${color}"></i>${text ? `<span class="hpt">${text}</span>` : ""}</div>`;
const hud = (cash = "$84,200", ips = "+$62.1K/s", phase = "DAY", t = "4:12") => `<div class="hud"><div class="cash"><span class="coin">$</span>${cash}</div><div class="ips">${ips}</div><div class="phase"><span class="sun" ${phase === "NIGHT" ? 'style="background:#B98CFF"' : ""}></span>${phase} <span>${t}</span></div></div>`;
const panel = (color, title, body, style = "") => `<div class="panel" style="${style}"><div class="banner ${color}">${title}</div><div class="close">✕</div>${body}</div>`;
const rbx = (n) => `${robuxIcon}${n}`;

function fighter(side, id, name, rarity, type, lv, hp, max, who) {
	return `<div class="fighter" style="${side}:18px">${face(id, 88)}<div class="fb"><div class="fn"><span>${name} <span class="muted" style="font-size:18px">Lv ${lv}</span></span><span class="muted" style="font:800 15px Nunito;align-self:center">${who}</span></div>
	<div style="display:flex;gap:6px">${rar(rarity)}${typ(type)}</div>${long(hp / max, hpColor(hp / max), `${hp} / ${max}`)}</div></div>`;
}
const clock = (sec, turn) => `<div class="vs"><div class="clock"><b>${sec}</b></div><div class="turn out">TURN ${turn}</div></div>`;
const top2 = (sec, turn, a, b, you = "YOU") => fighter("left", "toastronaut", "Toastronaut", "Epic", "Electric", 21, a, 312, you) + clock(sec, turn) + fighter("right", "lampion", "Lampion", "Legendary", "Fire", 18, b, 369, "NovaKat");

// Selling: numbers come from the same table as the game (Config/Rarities, Config/Variants); you get half the normal price.
const PRICE = { Common: 100, Uncommon: 750, Rare: 5000, Epic: 40000, Legendary: 350000, Mythic: 3000000, Secret: 25000000 };
const MUT = { "": 1, gold: 2, rainbow: 4, dark: 6 };
const sellFor = ([, m, r]) => (PRICE[r] * MUT[m]) / 2;
const money = (n) => `$${n.toLocaleString("en-US")}`;
const STORED = [["pickelbo", "", "Common"], ["thunderpuff", "", "Common"], ["mushmallow", "", "Common"], ["lampion", "", "Common"], ["toastronaut", "", "Common"], ["pickelbo", "gold", "Common"], ["lampion", "rainbow", "Common"], ["toastronaut", "", "Uncommon"], ["mushmallow", "", "Uncommon"], ["teapotamus", "", "Uncommon"], ["thunderpuff", "", "Uncommon"], ["teapotamus", "gold", "Uncommon"], ["pickelbo", "", "Rare"], ["lampion", "", "Rare"]];
const PICKED = [0, 1, 2, 3, 7];
const sellTotal = PICKED.reduce((t, i) => t + sellFor(STORED[i]), 0);
const art = ([id, m]) => `<img src="art/${id}${m && `-${m}`}.png">`;
const gb = (x, y, w, h, c, text, extra = "") => `<div class="gb" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;--c:${c};${extra}">${text}</div>`;
const storageButton = () => gb(22, 296, 84, 78, "var(--orange)", `<span style="font-size:40px;-webkit-text-stroke:0">📦</span><span class="badge">23</span>`) + `<div class="cap" style="left:4px;top:382px">Storage</div>`;
const sellCard = (b, i) => `<div class="sc ${PICKED.includes(i) ? "sel" : ""}"><div class="pic" style="background:color-mix(in srgb, ${RARITY[b[2]]} 32%, white)">${art(b)}</div><span class="rc" style="background:${RARITY[b[2]]}">${b[2]}</span>${PICKED.includes(i) ? `<span class="tk">✓</span>` : ""}<div class="nm">${cap(b[0])}</div><div class="mu" style="color:${{ gold: "#B87A00", rainbow: "#8B5CF6", dark: "#B3122E" }[b[1]] || "#6B7285"}">${b[1] ? cap(b[1]) : "Normal"}</div><div class="pr">${money(sellFor(b))}</div></div>`;
const storageScreen = () => `<div class="shade" style="background:none"></div>${storageButton()}<div class="shade"></div>
	<div class="gp" style="left:140px;top:104px;width:1160px;height:544px"><div class="gban" style="background:var(--orange)">MY BRAINROTS</div>
	${gb(1108, -26, 62, 64, "var(--red)", "✕")}
	${gb(26, 46, 210, 50, "var(--yellow)", "Storage 23/50", "font-size:21px;border-radius:18px")}${gb(250, 46, 224, 50, "#fff", "Pedestals 10/10", "font-size:21px;border-radius:18px")}
	<div class="muted" style="position:absolute;right:30px;top:60px;font-size:20px">Tap the ones you want to sell</div>
	<div style="position:absolute;left:14px;right:14px;top:108px;height:352px;overflow:hidden;padding:14px 14px 0 12px"><div class="sg" style="row-gap:16px">${STORED.map(sellCard).join("")}</div></div>
	<div style="position:absolute;right:7px;top:122px;width:9px;height:170px;border-radius:5px;background:#B9B0A0"></div>
	${gb(26, 466, 250, 56, "#fff", "+ Plain Commons", "font-size:21px;border-radius:18px")}${gb(290, 466, 110, 56, "#fff", "Clear", "font-size:21px;border-radius:18px")}
	${gb(790, 464, 336, 60, "var(--orange)", `SELL ${PICKED.length} for ${money(sellTotal)}`)}</div>`;

const SCREENS = {
	battle: {
		title: "Battle: your turn", sub: "Phone layout. The world stays visible; every button is thumb-sized.", bg: "bg-battle",
		html: () => `${top2(14, 4, 164, 269)}
		<div class="log"><b>Toastronaut</b> guards<br><b>Lampion</b> uses Ember Bite: 59 → 30<br><span style="color:#FFB3C7">♥ Loyalty 92%: full power</span></div>
		<div class="moves">
			<div class="move special"><span class="em">🍞</span><div><div class="mn">BURNT ORBIT</div><div class="ms">Power 90 · hits twice · once per battle</div></div><div class="pips"><i></i><i></i><i></i></div><span class="key">4</span></div>
			<div class="move" style="background:#E0A200"><span class="em">⚡</span><div><div class="mn">Zap Toss</div><div class="ms">Power 40 · Electric</div></div><span class="key">1</span></div>
			<div class="move" style="background:#8E97A8"><span class="em">👊</span><div><div class="mn">Crumb Slam</div><div class="ms">Power 30 · Neutral</div></div><span class="key">2</span></div>
			<div class="move" style="background:#4DA3FF"><span class="em">🛡️</span><div><div class="mn">Guard</div><div class="ms">Halves damage this turn</div></div><span class="key">3</span></div>
			<div class="move" style="background:#A49DB3"><span class="em">🔒</span><div><div class="mn">2nd special</div><div class="ms">Evolve at Lv 25</div></div></div>
		</div>`,
		notes: [["§7", "20 s a turn. If the clock runs out, the first move is used. The faster brainrot goes first."], ["§7", "The special glows when its 3 charges are full. Before that it's grey and the dots fill up."], ["§7", "A move shows ×1.5 or ×0.75 on its tag when the type matters. Electric against Fire is neutral, so nothing shows here."], ["§9", "The 4th small slot stays locked until you evolve. Then it holds the second special, charging in 4 turns."], ["§12", "On PC the same buttons use keys 1 to 4."], ["new", "Move names are mine. Every brainrot gets its own pair."]],
	},
	crowd: {
		title: "Watching a battle", sub: "Anyone can walk into the colosseum. Picks are free.", bg: "bg-stands",
		html: () => `${top2(9, 2, 253, 319, "BlockyBen")}
		<div class="panel" style="width:560px;top:auto;bottom:16px;left:18px;transform:none;padding:44px 20px 14px;height:206px"><div class="banner yellow" style="font-size:27px;padding:4px 34px">WHO WINS?</div>
			<div style="display:flex;gap:14px">
				<div class="boxw" style="flex:1;display:flex;gap:10px;align-items:center;padding:8px 10px;box-shadow:0 0 0 6px var(--green)">${face("toastronaut", 74)}<div><div class="ttl" style="font-size:19px">Toastronaut</div><span class="btn green small">✓ Picked</span></div></div>
				<div class="boxw" style="flex:1;display:flex;gap:10px;align-items:center;padding:8px 10px">${face("lampion", 74)}<div><div class="ttl" style="font-size:19px">Lampion</div><span class="btn blue small">Pick</span></div></div>
			</div>
			<div class="row" style="margin-top:12px;font:800 16px Nunito"><span>Right pick: <b>1 free Breadstick</b></span><span class="muted">2 of 5 rewards this hour</span></div>
		</div>
		<div style="position:absolute;right:20px;bottom:18px;text-align:center"><div class="out" style="font-size:24px;margin-bottom:8px">CHEER</div><div style="display:flex;gap:12px">
			${[["❤️", "#FF8FB0"], ["🔥", "#FF9A4D"], ["GG", "#7CC4FF"], ["W", "#FFD23F"]].map(([t, c]) => `<div style="width:104px;height:104px;border-radius:50%;background:${c};border:5px solid var(--ink);display:flex;align-items:center;justify-content:center;font-size:46px;box-shadow:inset 0 -8px 0 rgba(0,0,0,.16)" class="out">${t}</div>`).join("")}</div></div>`,
		notes: [["§8", "You can pick until turn 3 starts. The panel then closes and shows your pick."], ["§8", "A right pick gives one small food, up to 5 an hour. No cash or Robux is ever staked by the crowd."], ["§8", "Cheers float up over your head and on the hanging big screen."], ["§11", "The doc's rule: spectator picks stay free, because anything like gambling is against Roblox's rules."]],
	},
	challenge: {
		title: "Challenge a player", sub: "Both players accept, and each stakes the brainrot they fight with.", bg: "bg-hub", dim: true,
		html: () => hud() + panel("red", "CHALLENGE NOVAKAT", `<div class="colsx"><div style="flex:1;display:flex;flex-direction:column;gap:12px">
			<div class="row"><span class="ttl">Pick your fighter</span><span class="muted">What you fight with is what you stake</span></div>
			<div style="display:grid;grid-template-columns:repeat(5,1fr);gap:12px">${[["toastronaut", "Epic", "Electric", 21, 1], ["lampion", "Legendary", "Fire", 6], ["thunderpuff-dark", "Mythic", "Electric", 14], ["mushmallow", "Rare", "Nature", 9], ["pickelbo-gold", "Common", "Water", 30]].map(([id, r, t, l, s]) => `<div class="tile ${s ? "sel" : ""}">${s ? '<div class="tick">✓</div>' : ""}${face(id, 92)}<div class="tn">${cap(id.split("-")[0])}</div><div style="display:flex;flex-direction:column;gap:3px;align-items:center">${rar(r)}<span class="muted" style="font-size:15px">${TYPE[t][0]} Lv ${l}</span></div></div>`).join("")}</div>
			<div class="warn">⚠️ The winner takes the loser's brainrot. If you lose, your Toastronaut is gone.</div>
			<div style="display:flex;gap:14px;margin-top:auto"><span class="btn green big" style="flex:1">Send challenge</span><span class="btn purple big">Force it ${rbx(99)}</span></div>
		</div>
		<div class="boxw" style="width:300px;display:flex;flex-direction:column;gap:8px"><div class="ttl">Forced battle rules</div>${["They can't refuse, but they pick their own fighter", "Your stake must be the same rarity as their fighter or higher", "Once per 15 min on the same player", "They can lose 2 a day at most this way", "No new players (first 2 h)"].map((t) => `<div style="font:700 16px/1.25 Nunito;display:flex;gap:8px"><span>•</span>${t}</div>`).join("")}</div></div>`),
		notes: [["§7", "Mutual: the other player sees the same picker and has to accept. Forced: R$99, they can't refuse."], ["new", "Order for a forced battle: they pick first, then you stake equal or higher. The Robux is only charged if you own a valid stake."], ["rule", "A stolen brainrot can't be picked until dawn decides who owns it."], ["ask", "Losing a brainrot because someone else paid is the riskiest part of the plan with Roblox. See the Roblox question in DESIGN_V4.md."]],
	},
	forced: {
		title: "You've been forced", sub: "What the target sees. No refusing, but the choice of fighter is theirs.", bg: "bg-base", dim: true,
		html: () => hud() + panel("purple", "FORCED BATTLE!", `<div style="display:flex;flex-direction:column;gap:14px;align-items:center;height:100%">
			<div style="font:700 26px Fredoka;text-align:center">Zed_77 forced a battle with you<div class="muted" style="font:700 18px Nunito">Pick your fighter. They have to stake the same rarity or higher.</div></div>
			<div style="display:grid;grid-template-columns:repeat(6,150px);gap:14px">${[["pickelbo", "Common", "Water", 12, 1], ["mushmallow", "Rare", "Nature", 9], ["teapotamus", "Uncommon", "Water", 4], ["lampion", "Legendary", "Fire", 6], ["thunderpuff", "Rare", "Electric", 2], ["toastronaut-rainbow", "Rare", "Electric", 11]].map(([id, r, t, l, s]) => `<div class="tile ${s ? "sel" : ""}">${s ? '<div class="tick">✓</div>' : ""}${face(id, 92)}<div class="tn">${cap(id.split("-")[0])}</div>${rar(r)}<span class="muted" style="font-size:15px">${TYPE[t][0]} Lv ${l}</span></div>`).join("")}</div>
			<div style="width:100%;margin-top:auto;display:flex;gap:20px;align-items:center"><div style="flex:1">${long(0.55, "var(--yellow)", "", "height:30px")}<div class="muted" style="margin-top:4px;font-size:16px">Runs out: your lowest-rarity brainrot fights</div></div><span class="btn green big">Fight with Pickelbo</span></div>
		</div>`),
		notes: [["§7", "The target always chooses, so nobody can snipe a Secret by paying."], ["new", "20 s to pick. If you're away, your lowest-rarity brainrot fights, so being AFK never costs your best one."], ["§7", "Shields: 2 h for new players, once per 15 min per target, 2 losses a day at most."]],
	},
	feed: {
		title: "Feed card", sub: "Opens at your own pedestal. The exact loyalty number is only ever shown here, and only to you.", bg: "bg-base", dim: true,
		html: () => hud() + panel("pink", "MUSHMALLOW", `<div class="colsx"><div style="width:380px;display:flex;flex-direction:column;gap:10px">
			<div style="display:flex;gap:14px">${face("mushmallow", 150)}<div style="display:flex;flex-direction:column;gap:7px;align-items:flex-start">${rar("Rare")}${typ("Nature")}<div style="font:700 22px Fredoka;color:#1F9D5B">$45/s</div><div class="muted">Always full income</div></div></div>
			<div class="boxw" style="padding:10px 14px"><div class="row"><span class="ttl">♥ Loyalty</span><span class="ttl" style="color:#B88600">21%</span></div>${long(0.21, loyColor(0.21), "", "margin-top:4px;height:30px")}<div style="font:800 16px Nunito;margin-top:6px">Empty in 6 min. At 0% it escapes at dawn.</div></div>
			<div class="boxw" style="padding:10px 14px"><div class="row"><span class="ttl">Level 9</span><span class="muted">40 / 100 XP</span></div>${long(0.4, "var(--blue)", "", "margin-top:4px;height:20px")}<div class="muted" style="margin-top:4px;font-size:15px">Evolves at level 25</div></div>
		</div>
		<div style="flex:1;display:flex;flex-direction:column;gap:10px"><div class="ttl">Feed it</div>
			<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:10px">${FOOD.map(([id, n, r, , own], i) => `<div class="tile ${i === 2 ? "sel" : ""} ${own ? "" : "off"}" style="padding:6px"><div style="width:62px;height:62px">${icon(id)}</div><div class="tn" style="font-size:15px">${n}</div><span style="font:700 19px Fredoka;color:${i >= 2 ? "#1F9D5B" : "#B8562B"}">${i >= 2 ? "+25%" : "+5%"}</span><span class="muted" style="font-size:14px">you have ${own}</span></div>`).join("")}
			<div class="tile" style="padding:6px;background:#FFF3C4"><div style="width:62px;height:62px">${icon("royal")}</div><div class="tn" style="font-size:15px">Golden Feast</div><span class="btn green small">${rbx(49)}</span></div></div>
			<div style="display:flex;gap:12px;margin-top:auto"><span class="btn green big" style="flex:1">Feed Spaghetti Bowl</span><span class="btn blue big">Sell</span></div></div></div>`),
		notes: [["§5", "Food of the same rarity or higher gives +25%. Lower food gives +5%. The card shows it before you feed."], ["§5", "Income is always full. The old rule where low loyalty cut income is gone."], ["keep", "Your bar rule stays: one long green bar, yellow at 25%, red at 10%, and no number above the brainrot's head."], ["§5", "Golden Feast fills the bar to 100% and freezes the drain for 30 min."], ["new", "XP per level isn't in the doc. I'd use 100, so one win is one level."]],
	},
	food: {
		title: "Food Shop", sub: "Seven foods, one per rarity, plus the Golden Feast.", bg: "bg-hub", dim: true,
		html: () => hud() + panel("orange", "FOOD SHOP", `<div class="row"><span class="ttl">Match the rarity for +25%</span><div class="qty"><span class="on">×1</span><span>×5</span><span>×10</span></div></div>
			<div style="display:grid;grid-template-columns:repeat(8,1fr);gap:10px;margin-top:14px">${FOOD.map(([id, n, r, price, own]) => `<div class="tile" style="height:296px;padding:10px 6px;border-top:14px solid ${RARITY[r]}"><div style="width:88px;height:88px">${icon(id)}</div><div class="tn" style="text-align:center;height:44px;line-height:1.15">${n}</div>${rar(r)}<div class="muted" style="font-size:15px;margin-top:6px">you have ${own}</div><span class="btn green" style="margin-top:auto;width:100%;font-size:21px;padding:8px 0">${price}</span></div>`).join("")}
			<div class="tile" style="height:296px;padding:10px 6px;background:#FFF3C4;border-top:14px solid #F2A50C"><div style="width:88px;height:88px">${icon("royal")}</div><div class="tn" style="text-align:center;height:44px;line-height:1.15">Golden Feast</div><div style="font:800 14px/1.2 Nunito;text-align:center">Fills to 100%, no drain for 30 min</div><span class="btn green" style="margin-top:auto;width:100%;font-size:21px;padding:8px 0">${rbx(49)}</span></div></div>`, "height:440px"),
		notes: [["§5", "Prices are the doc's. Keeping a brainrot fed costs about 24% of what it earns, at every rarity."], ["new", "The doc only names food tiers, so I kept seven of the current foods."], ["cut", "Replaces today's 18 foods and the Premium tab. The Golden Feast is the only Robux food."]],
	},
	steal: {
		title: "Stealing", sub: "What the thief sees while carrying.", bg: "bg-steal",
		html: () => `<div style="position:absolute;left:50%;top:16px;transform:translateX(-50%);width:640px;text-align:center"><div class="out" style="font-size:40px">RUN! 0:32</div>${long(0.71, "var(--pink)", "", "height:32px")}<div class="out" style="font-size:20px;margin-top:6px">to your steal pad · 118 studs</div></div>
			<div style="position:absolute;left:18px;top:18px;background:var(--panel);border:4px solid var(--ink);border-radius:20px;padding:8px 14px 8px 8px;display:flex;gap:10px;align-items:center">${face("lampion", 74)}<div><div class="ttl">Lampion</div>${rar("Legendary")}</div></div>
			<div style="position:absolute;right:18px;top:18px;display:flex;flex-direction:column;gap:8px;align-items:flex-end"><span class="chip2" style="background:var(--orange);height:34px;font-size:18px">🐢 60% speed</span><span class="chip2" style="background:var(--red);height:34px;font-size:18px">🚫 No jumping</span></div>
			<div style="position:absolute;left:50%;top:52%;transform:translate(-50%,-50%);font-size:74px" class="out">⬆</div>
			<div style="position:absolute;left:20px;bottom:18px;background:rgba(27,21,48,.85);border-radius:16px;padding:10px 18px;color:#fff;font:700 18px Nunito">🏏 <b style="color:#FFE23D">BlockyBen</b> is chasing you. One bonk and you drop it.</div>
			<span class="btn red big" style="position:absolute;right:20px;bottom:20px">Drop it</span>`,
		notes: [["§6", "One bonk drops the brainrot and it walks back to its pedestal."], ["§6", "On the pad its loyalty freezes. At dawn 85% or more runs home. Under 85% it's yours at 40%."], ["fix", "45 s isn't enough. At 60% speed you cover 432 studs, and the 3 farthest bases are 444 to 477 away. I'd use 60 s."], ["§6", "Then a 2 min wait before the next steal."], ["§6", "Bases can only be robbed while the owner is online."]],
	},
	scanner: {
		title: "Loyalty scanner", sub: "Point it at someone else's brainrot before you risk the steal.", bg: "bg-scan",
		html: () => `<div style="position:absolute;inset:0;background:rgba(10,40,24,.28)"></div>
			<div style="position:absolute;left:50%;top:18px;transform:translateX(-50%)" class="out"><span style="font-size:32px">BLOCKYBEN'S BASE</span></div>
			${[["21%", "37%", "LOW", "var(--red)"], ["42.5%", "37%", "MEDIUM", "var(--yellow)"], ["60%", "33%", "HIGH", "var(--green)"]].map(([x, y, t, c]) => `<div style="position:absolute;left:${x};top:${y};transform:translate(-50%,-100%);background:#14121C;border:5px solid ${c};border-radius:18px;padding:4px 16px;text-align:center"><div class="out" style="font-size:30px;color:${c}">${t}</div></div>`).join("")}
			<div style="position:absolute;left:20px;bottom:18px;background:var(--panel);border:4px solid var(--ink);border-radius:20px;padding:10px 18px;width:420px"><div class="row"><span class="ttl">Scan: 0:21 left</span><span class="ttl">7 scans</span></div>${long(0.7, "var(--green)", "", "margin-top:6px")}</div>
			<div style="position:absolute;right:20px;bottom:18px;display:flex;gap:12px"><span class="btn green">10 scans $50K</span><span class="btn green">10 scans ${rbx(19)}</span></div>`,
		notes: [["§6", "Shows High, Medium or Low for 30 s. Never the number, and only the scanner's user sees it."], ["new", "The levels match what a thief needs: High = 85% or more (it runs home), Medium = 50 to 84%, Low = under 50%."], ["ask", "Your older rule said nothing you can buy may reveal loyalty. This doc sells scans, so I followed the doc."]],
	},
	trade: {
		title: "Trading", sub: "In the Trade Zone or by tapping a player. No Robux.", bg: "bg-hub", dim: true,
		html: () => { const side = (who, items, cash, ready, color) => `<div class="boxw" style="flex:1;display:flex;flex-direction:column;gap:10px;box-shadow:${ready ? "0 0 0 6px var(--green)" : "none"}"><div class="row"><span class="ttl">${who}</span><span class="chip2" style="background:${ready ? "var(--green)" : "#B9B4C4"}">${ready ? "✓ Ready" : "Not ready"}</span></div>
				<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:10px">${items.map((i) => i ? `<div class="tile" style="padding:5px;border-top:10px solid ${RARITY[i[1]] || "#FFB21E"}">${i[2] ? `<div style="width:78px;height:78px">${icon(i[0])}</div>` : face(i[0], 78)}<div class="tn" style="font-size:14px">${i[3]}</div></div>` : `<div class="tile" style="border-style:dashed;background:#F4ECDD;height:130px;justify-content:center;font:700 34px Fredoka;color:#B9B4C4">+</div>`).join("")}</div>
				<div class="row" style="margin-top:auto"><span class="ttl">Cash</span><span class="ttl" style="color:#1F9D5B">${cash}</span></div></div>`;
			return hud() + panel("blue", "TRADE WITH PIXELPIA", `<div style="display:flex;flex-direction:column;height:100%;gap:12px"><div style="display:flex;gap:18px;flex:1">${side("You give", [["toastronaut-rainbow", "Rare", 0, "Rainbow"], ["spaghetti", "Rare", 1, "×5"], 0, 0], "$25,000", true)}${side("You get", [["teapotamus-gold", "Epic", 0, "Gold Epic"], 0, 0, 0], "$0", true)}</div>
				<div style="display:flex;gap:14px;align-items:center"><div style="flex:1;font:700 24px Fredoka">Both ready. Check it again: <span style="color:var(--red)">3</span></div><span class="btn red big">Cancel</span><span class="btn grey big">Confirm</span></div></div>`); },
		notes: [["§10", "Both press Ready, 5 s countdown, then both press Confirm. Any change resets it."], ["§10", "30 s wait between trades. No Robux in trades."], ["§6", "Stolen brainrots can't be traded until dawn."], ["new", "The swap runs on the server in one step, so nothing can be duplicated if a player leaves mid-trade."]],
	},
	index: {
		title: "Index", sub: "Same grid as the big board in the hub.", bg: "bg-hub", dim: true,
		html: () => { const own = { Common: 6, Uncommon: 6, Rare: 4, Epic: 3, Legendary: 1, Mythic: 0, Secret: 0 };
			return hud() + panel("green", "INDEX", `<div class="row"><div class="tabs"><span class="tab on">Normal 20/42</span><span class="tab">Gold 3/42</span><span class="tab">Rainbow 1/42</span><span class="tab">Dark 0/42</span></div><span class="ttl">Bonus: <span style="color:#1F9D5B">+10% cash</span></span></div>
				<div style="display:flex;flex-direction:column;gap:5px;margin-top:10px">${Object.keys(own).map((r, ri) => `<div style="display:flex;align-items:center;gap:12px;background:${own[r] === 6 ? "#DFF9E8" : "#fff"};border:3px solid var(--ink);border-radius:14px;padding:2px 14px;height:51px"><div style="width:130px">${rar(r)}</div>${ROSTER.map((id, i) => `<div style="width:92px;height:44px;border-radius:10px;border:3px solid ${RARITY[r]};background:#F4ECDD;display:flex;justify-content:center"><img src="art/${id}.png" style="height:42px;${(i + ri * 2) % 6 < own[r] ? "" : "filter:brightness(0) opacity(.55)"}"></div>`).join("")}<div style="margin-left:auto;font:700 19px Fredoka;color:${own[r] === 6 ? "#1F9D5B" : "#6B7285"}">${own[r] === 6 ? "✓ +5% cash" : `${own[r]}/6`}</div></div>`).join("")}</div>`, "height:530px;top:88px"); },
		notes: [["§9", "Owning all 6 in a rarity row gives +5% cash forever."], ["new", "Only the Normal tab pays the bonus. Gold, Rainbow and Dark tabs are for collecting, unless you want them to pay too."], ["§9", "It counts everything you've ever owned, even if it's stolen or traded later."]],
	},
	rebirth: {
		title: "Rebirth", sub: "At the glowing fountain.", bg: "bg-hub", dim: true,
		html: () => hud("$6,140,000") + panel("purple", "REBIRTH 2", `<div class="colsx"><div style="flex:1;display:flex;flex-direction:column;gap:12px">
			<div class="ttl">You need</div>
			<div class="boxw" style="padding:10px 14px"><div class="row"><span style="font:700 20px Fredoka">$5,000,000</span><span class="chip2" style="background:var(--green)">✓</span></div>${long(1, "var(--green)", "", "margin-top:6px;height:22px")}</div>
			<div class="boxw" style="padding:8px 14px;display:flex;align-items:center;gap:12px">${face("lampion", 62)}<span style="font:700 20px Fredoka;flex:1">One Legendary</span><span class="chip2" style="background:var(--green)">✓</span></div>
			<div class="ttl">You get</div>
			<div style="display:flex;gap:12px"><div class="boxw" style="flex:1;text-align:center"><div class="out" style="font-size:36px;color:#7CFF9B">+50%</div><b>cash forever</b></div><div class="boxw" style="flex:1;text-align:center"><div class="out" style="font-size:36px;color:#D9B3FF">+1</div><b>pedestal (12 now)</b></div></div></div>
			<div style="flex:1.1;display:flex;flex-direction:column;gap:12px"><div class="ttl">Keep one brainrot</div>
			<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:12px">${[["thunderpuff-dark", 1], ["toastronaut"], ["lampion"], ["teapotamus"], ["pickelbo-gold"], ["mushmallow"], ["toastronaut-rainbow"], ["thunderpuff"]].map(([id, s]) => `<div class="tile ${s ? "sel" : ""}" style="padding:6px">${s ? '<div class="tick">✓</div>' : ""}${face(id, 92)}</div>`).join("")}</div>
			<div class="warn">Resets your cash and every other brainrot.</div><span class="btn purple big" style="margin-top:auto">Rebirth, keep Thunderpuff</span></div></div>`),
		notes: [["§9", "Costs $1M, then $5M, then $25M, and so on. One Legendary each time."], ["new", "Your food, index, cosmetics, gamepasses and rank all stay. The doc doesn't say, so tell me if any should reset."], ["§9", "Pedestals: 10 at the start, 16 at most, from rebirths and the +4 pass together."]],
	},
	ladder: {
		title: "Ranked ladder", sub: "Mutual and forced battles both count. Resets every Monday.", bg: "bg-stands", dim: true,
		html: () => hud() + panel("yellow", "RANKED WEEK", `<div class="colsx"><div style="flex:1.3;display:flex;flex-direction:column;gap:7px">${[["1", "NovaKat", "1,412", "lampion", "#FFD23F"], ["2", "BlockyBen", "1,356", "toastronaut", "#D5DAE3"], ["3", "Zed_77", "1,290", "thunderpuff-dark", "#E0A070"], ["4", "PixelPia", "1,244", "teapotamus-gold", "#fff"], ["5", "ToastFan", "1,201", "toastronaut-gold", "#fff"]].map(([n, w, r, id, c]) => `<div style="display:flex;align-items:center;gap:14px;background:${c};border:4px solid var(--ink);border-radius:16px;padding:3px 16px 3px 12px;height:66px"><span style="font:700 28px Fredoka;width:30px">${n}</span>${face(id, 52, "border-width:3px;border-radius:12px")}<span style="font:700 22px Fredoka;flex:1">${w}</span><span style="font:700 24px Fredoka">${r}</span></div>`).join("")}
			<div style="display:flex;align-items:center;gap:14px;background:#D6EBFF;border:4px solid var(--blue);border-radius:16px;padding:3px 16px 3px 12px;height:58px"><span style="font:700 22px Fredoka;width:54px">#212</span><span style="font:700 22px Fredoka;flex:1">You</span><span style="font:700 24px Fredoka">1,048</span></div></div>
			<div style="flex:1;display:flex;flex-direction:column;gap:12px"><div class="boxw" style="background:#FFF3C4"><div class="ttl">🏆 Weekly #1</div><div style="font:700 17px/1.3 Nunito;margin-top:4px">A gold statue of you outside the colosseum, in every server, all week.</div></div><div class="boxw"><div class="ttl">✨ Top 100</div><div style="font:700 17px/1.3 Nunito;margin-top:4px">An attack trail nobody can buy.</div></div><div class="boxw" style="margin-top:auto"><div class="row"><span class="ttl">Resets in</span><span class="ttl" style="color:var(--red)">2d 14h</span></div></div></div></div>`),
		notes: [["§8", "Everyone starts at 1,000 and it resets on Monday."], ["new", "Rating moves the usual way (Elo): beating someone stronger gives more, and losing to someone weaker costs more."], ["new", "Fighting the same player over and over gives less each time, so friends can't farm the top spot."]],
	},
	shop: {
		title: "Robux shop", sub: "Prices from the doc. Nothing here is a random box.", bg: "bg-hub", dim: true,
		html: () => { const it = (e, n, d, p, c) => `<div class="tile" style="padding:8px 6px;background:${c || "#fff"}"><div style="font-size:42px;height:52px">${e}</div><div class="tn" style="font-size:18px">${n}</div><div class="muted" style="font-size:13.5px;line-height:1.15;text-align:center;height:33px">${d}</div><span class="btn green small" style="margin-top:4px;width:92%;font-size:19px">${rbx(p)}</span></div>`;
			return hud() + panel("purple", "SHOP", `<div class="ttl">Passes (forever)</div><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin:6px 0 10px">${it("💰", "2x Cash", "Double income, always", 399, "#FFF3C4")}${it("🏛️", "+4 Pedestals", "Up to 16 in total", 249, "#E3F0FF")}${it("🍝", "Auto-Feeder", "Feeds from your food stock", 349, "#E7FCEF")}${it("👑", "VIP", "Chat tag, ×1.2 mutation luck, 1 free food a day", 299, "#F1E4FF")}</div>
			<div class="ttl">Boosts and cash</div><div style="display:grid;grid-template-columns:repeat(7,1fr);gap:10px;margin-top:6px">${it("🍖", "Golden Feast", "100% + 30 min freeze", 49)}${it("🔒", "Shutter 10 min", "Max 3 an hour", 25)}${it("⚔️", "Forced battle", "They can't refuse", 99)}${it("📡", "10 scans", "High, Medium or Low", 19)}${it("💵", "Cash S", "Pack 1", 49)}${it("💵", "Cash M", "Pack 2", 199)}${it("💵", "Cash L", "Pack 3", 499)}</div>`, "height:530px;top:88px"); },
		notes: [["§11", "Trails (R$49 to 149) and colosseum entrances (R$99 to 199) get their own tab. Looks only."], ["ask", "VIP's ×1.2 mutation luck is a paid odds boost. The mutation odds will be shown next to it, and Roblox's current rule on that needs checking before launch."], ["new", "Cash pack sizes aren't in the doc. I'd scale them with progress, like you chose before."], ["cut", "The Bond Collar and the old premium foods go away."]],
	},
	"sell-card": {
		title: "Selling, one at a time", sub: "The brainrot card you already have, with one new button.", built: "bg-built-card.jpg",
		html: () => `<div class="built">${gb(852, 483, 218, 68, "var(--orange)", "SELL $5,000", "font-size:26px")}</div>`,
		notes: [["new", "SELL is on the far side from FEED, so you don't hit it by accident. It always shows what you'd get."], ["ask", "<b>You get half the normal price.</b> This Gold Rare costs $10,000, so it sells for $5,000. It can't be 60% or more: escaped ones cost 60%, and players could buy and sell them for free money."], ["new", "Selling one off a pedestal frees it, and your best one in storage steps up by itself."], ["new", "You can't sell one while it's running away."], ["§6", "When stealing arrives: a stolen one can't be sold until dawn, the same as your trading rule."]],
	},
	"sell-storage": {
		title: "Storage, and selling many", sub: "A new screen. It's also the first place you can see what's in storage.", built: "bg-built-hud.jpg",
		html: () => `<div class="built">${storageScreen()}</div>`,
		notes: [["new", "Opens from a new Storage button under Shop. The number is how many are waiting."], ["new", "Tap to pick, tap again to unpick. The weakest come first."], ["new", "Prices under each one are what you'd get. The orange button adds them up."], ["new", "Plain Commons picks every Common with no mutation. It never picks Gold, Rainbow or Dark."], ["new", "The Pedestals tab works the same way for the ones in your base."], ["new", "You can't sell your very last brainrot, so you always have some income."]],
	},
	"sell-confirm": {
		title: "Are you sure?", sub: "Shown before every sale, from the card or from storage.", built: "bg-built-hud.jpg",
		html: () => `<div class="built">${storageScreen()}<div class="shade" style="background:rgba(11,10,30,.55)"></div>
			<div class="gp" style="left:390px;top:150px;width:660px;height:388px;text-align:center"><div class="gban" style="background:var(--orange)">SELL ${PICKED.length} BRAINROTS?</div>
			<div style="display:flex;gap:12px;justify-content:center;margin-top:62px">${PICKED.map((i) => `<div style="width:104px"><div class="face" style="width:100px;height:100px;background:color-mix(in srgb, ${RARITY[STORED[i][2]]} 32%, white)">${art(STORED[i])}</div><div style="font:700 15px Fredoka;margin-top:4px">${cap(STORED[i][0])}</div></div>`).join("")}</div>
			<div style="font:700 44px Fredoka;color:#1F9A5F;margin-top:12px">+${money(sellTotal)}</div><div class="muted" style="font-size:20px">You can't get them back.</div>
			${gb(40, 304, 250, 62, "#fff", "Keep them", "font-size:26px")}${gb(362, 304, 250, 62, "var(--orange)", "SELL", "font-size:30px")}</div></div>`,
		notes: [["new", "If you picked anything Epic or better, or any Gold, Rainbow or Dark, a red line names it: “Includes a Rainbow Lampion!”"], ["new", "The cash goes straight to you, not to the collector."], ["new", "The server works out the price and checks you still own them all. If anything changed, nothing is sold."]],
	},
};

const FOOD = [["breadstick", "Stale Breadstick", "Common", "$200", 12], ["slice", "Pizza Slice", "Uncommon", "$1K", 6], ["spaghetti", "Spaghetti Bowl", "Rare", "$4.5K", 3], ["lasagna", "Lasagna Brick", "Epic", "$25K", 1], ["gelato", "Gelato Tower", "Legendary", "$160K", 0], ["truffle", "Truffle Pasta", "Mythic", "$1M", 0], ["banquet", "Banquet Platter", "Secret", "$7M", 0]];

window.SCREEN_NAMES = Object.keys(SCREENS);
const s = SCREENS[new URLSearchParams(location.search).get("screen")] || SCREENS.battle;
document.getElementById("title").textContent = s.title;
document.getElementById("subtitle").textContent = s.sub;
const el = document.getElementById("screen");
el.style.setProperty("--bg", `url(art/${s.built || `${s.bg}.png`})`);
if (s.dim) el.classList.add("dim");
el.innerHTML = s.html();
const TAG = { ask: "q", fix: "q" };
document.getElementById("notes").innerHTML = `<h3>How it works</h3>${s.notes.map(([t, x]) => `<div class="note"><span class="tag ${TAG[t] || ""}">${t}</span><div>${x}</div></div>`).join("")}`;
