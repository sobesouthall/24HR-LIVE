const clamp = (value, min = 0, max = 100) => Math.max(min, Math.min(max, value));

function createInitialState() {
  return {
    viewers: 1248, peakViewers: 1248, hype: 62, stamina: 78,
    controversy: 12, quality: 84, money: 24, appeal: 76,
    chaos: 0, clips: 0, combo: 0, ended: false
  };
}

function applyEffects(current, effects = {}) {
  const next = { ...current };
  for (const key of ["hype", "stamina", "controversy", "quality", "appeal", "chaos"]) {
    if (effects[key]) next[key] = clamp(next[key] + effects[key]);
  }
  if (effects.viewers) next.viewers = Math.max(0, Math.round(next.viewers + effects.viewers));
  if (effects.money) next.money = Math.max(0, next.money + effects.money);
  if (effects.clips) next.clips += effects.clips;
  next.peakViewers = Math.max(next.peakViewers, next.viewers);
  return next;
}

function getEnding(current, currentElapsed, duration) {
  if (current.stamina <= 0) return "collapse";
  if (current.controversy >= 100) return "cancelled";
  if (current.hype <= 0 || current.viewers < 50) return "bored";
  if (current.quality <= 0) return "offline";
  if (currentElapsed >= duration) return "success";
  return null;
}

const $ = (selector) => document.querySelector(selector);
const canvas = $("#world");
const ctx = canvas.getContext("2d", { alpha: false });
const FOV = Math.PI / 3;
const RUN_DURATION = 360;

const map = [
  "1111111111111111",
  "1000000000000001",
  "1000000000000001",
  "1000000000022201",
  "1000000000000201",
  "1000000000000201",
  "1000000000000001",
  "1000000000000001",
  "1000000000000001",
  "1000000333000001",
  "1000000300000001",
  "1000000300000001",
  "1000000000000001",
  "1111111111111111"
];

const wallColors = {
  1: ["#5d315c", "#8d4c78"],
  2: ["#70415e", "#bd6c82"],
  3: ["#4c355f", "#745a91"]
};

const zones = [
  { name: "STREAM CORNER", test: (x, y) => x < 7 && y < 6, flavor: "Chat loves the polished camera angle." },
  { name: "KITCHENETTE", test: (x, y) => x > 10 && y < 7, flavor: "Cooking content is risky but delicious." },
  { name: "VANITY", test: (x, y) => x < 6 && y > 8, flavor: "A dangerously flattering mirror." },
  { name: "ENTRYWAY", test: (x, y) => x > 10 && y > 8, flavor: "Every knock could become content." },
  { name: "LOUNGE NOOK", test: () => true, flavor: "The neon makes everything clip-worthy." }
];

const props = [
  { id: "computer", name: "STREAM CONTROLS", x: 2.2, y: 1.8, icon: "monitor", color: "#a879ff", cooldown: 24,
    effects: { quality: 18, hype: -3, viewers: 45 }, message: "Bitrate rescued. Chat pretends they never noticed.", action: "TECH CHECK" },
  { id: "ring", name: "RING LIGHT", x: 5.2, y: 1.7, icon: "ring", color: "#fff0cf", cooldown: 22,
    effects: { appeal: 14, quality: 8, hype: 4, viewers: 55 }, message: "The lighting? Suddenly expensive.", action: "GLOW UP" },
  { id: "camera", name: "CAMERA FRAMING", x: 6.5, y: 4.1, icon: "camera", color: "#ff5fa2", cooldown: 26,
    effects: { appeal: 10, quality: 12, viewers: 75 }, message: "New angle unlocked: suspiciously put together.", action: "REFRAME" },
  { id: "stove", name: "CHERRY-RED STOVE", x: 13.2, y: 2.0, icon: "stove", color: "#ed315f", cooldown: 35, minigame: "cook" },
  { id: "food", name: "MIDNIGHT SNACK", x: 10.3, y: 2.0, icon: "food", color: "#f3c978", cooldown: 28,
    effects: { stamina: 22, hype: 5, appeal: -3, viewers: 80 }, message: "The crunch hit the mic. Chat is divided.", action: "SNACK CAM" },
  { id: "sink", name: "SINK OF CONSEQUENCES", x: 13.3, y: 5.9, icon: "sink", color: "#91c7ff", cooldown: 30,
    effects: { appeal: 17, stamina: -7, hype: -3, controversy: -5 }, message: "Live dishwashing: oddly therapeutic.", action: "CLEAN STREAM" },
  { id: "phone", name: "PHONE", x: 3.1, y: 9.3, icon: "phone", color: "#ff6fae", cooldown: 24,
    effects: { hype: 12, stamina: -5, controversy: 9, viewers: 120 }, message: "You read one DM aloud. It had layers.", action: "TEA SPILLED" },
  { id: "mirror", name: "VANITY MIRROR", x: 1.8, y: 11.2, icon: "mirror", color: "#ffbad9", cooldown: 25,
    effects: { hype: 8, stamina: -2, appeal: 8, viewers: 65 }, message: "Fit check passed by a narrow democratic margin.", action: "FIT CHECK" },
  { id: "neon", name: "CHERRY NEON", x: 7.9, y: 11.5, icon: "neon", color: "#ff174f", cooldown: 20,
    effects: { hype: 9, appeal: 12, quality: -4, viewers: 85 }, message: "Cherry mode activated. Retinas optional.", action: "AESTHETIC SHIFT" },
  { id: "door", name: "FRONT DOOR", x: 14.0, y: 10.8, icon: "door", color: "#d39b70", cooldown: 32, minigame: "door" },
  { id: "couch", name: "VELVET COUCH", x: 8.4, y: 7.0, icon: "couch", color: "#b365a4", cooldown: 30,
    effects: { stamina: 18, hype: -8, appeal: 5, viewers: -45 }, message: "A soft reset. Chat starts a nap emote wall.", action: "COZY BREAK" },
  { id: "mic", name: "KARAOKE MIC", x: 9.7, y: 9.4, icon: "mic", color: "#da97ff", cooldown: 34,
    effects: { hype: 19, stamina: -12, controversy: 7, viewers: 160, clips: 1 }, message: "That note broke containment.", action: "KARAOKE ARC" }
];

const chatLibrary = [
  ["pixelpigeon", "wait the apartment is actually serving"],
  ["doomscroll_dad", "hydration check but make it threatening"],
  ["cherrybomb88", "ROOM TOUR ROOM TOUR ROOM TOUR"],
  ["softlaunch", "the lighting is doing more work than all of us"],
  ["mod_moss", "please stop asking if the door is haunted"],
  ["latte.exe", "this stream has the energy of a sleepover with consequences"],
  ["rentdue", "the sink has entered the cinematic universe"],
  ["parasocialite", "blink twice if the sponsor has you hostage"],
  ["lurkingirl", "first time here. deeply concerned. followed."],
  ["glittertax", "the neighbor is becoming a recurring character"],
  ["bufferingbae", "is the wifi powered by vibes"],
  ["emotionalwifi", "CLIP IT BEFORE SHE DELETES THE VOD"],
  ["chaircritic", "gaming chair posture arc when"],
  ["soupfan", "cook something!! no not like that"],
  ["nightmod", "chat we are using our inside voices"],
  ["ambientrat", "the cherry neon deserves its own channel"],
  ["tabhoarder", "I looked away for ONE second"],
  ["irlNPC", "this is either iconic or evidence"],
  ["mildpanic", "the room score just went up??"],
  ["moonmilk", "cozy chaos is my favorite genre"]
];

const events = [
  {
    tag: "CHAT DEMAND", title: "Chat demands the full room tour",
    body: "They want every corner on camera. The sink is not emotionally prepared.",
    choices: [
      ["Show everything", "Big hype, visible mess", { hype: 16, viewers: 170, appeal: -12, controversy: 6, stamina: -5 }],
      ["Curated angles only", "Safe and tasteful", { hype: 5, viewers: 55, appeal: 7, controversy: -2 }]
    ]
  },
  {
    tag: "SPONSOR PING", title: "A sponsor wants a product mention",
    body: "The brief says “organic enthusiasm.” The product is a sleep gummy.",
    choices: [
      ["Do the ad read", "Money up, cool factor down", { money: 45, hype: -8, viewers: -60, controversy: 3 }],
      ["Make it a bit", "Risk the contract for a clip", { money: 15, hype: 14, controversy: 13, viewers: 150, clips: 1 }]
    ]
  },
  {
    tag: "WALL IMPACT", title: "The neighbor bangs on the wall",
    body: "Three sharp knocks. Chat has already named them Wall Daddy.",
    choices: [
      ["Turn it down", "Responsible, tragically", { hype: -6, controversy: -8, quality: 4 }],
      ["Knock back in rhythm", "Escalate the lore", { hype: 18, controversy: 17, viewers: 190, chaos: 18, clips: 1 }]
    ]
  },
  {
    tag: "MOD ALERT", title: "Chat is getting weird",
    body: "Your mod says the vibe has crossed from fun-chaotic to screenshot-chaotic.",
    choices: [
      ["Enable slow mode", "Calm the room", { hype: -6, controversy: -18, quality: 5, viewers: -25 }],
      ["Let them cook", "Engagement at a price", { hype: 13, controversy: 16, viewers: 145, money: 8 }]
    ]
  },
  {
    tag: "CONNECTION", title: "Internet instability warning",
    body: "Dropped frames are climbing. The router is blinking in lowercase.",
    choices: [
      ["Lower stream quality", "Stable but less glamorous", { quality: 15, appeal: -7, hype: -3 }],
      ["Trust the fiber", "Hope is not a network plan", { quality: -18, hype: 8, viewers: 70, chaos: 10 }]
    ]
  },
  {
    tag: "TREND ALERT", title: "Drunky karaoke challenge unlocked",
    body: "A donation goal just cleared. They picked the highest song possible.",
    choices: [
      ["Commit to the note", "Clip-worthy, lung-hostile", { hype: 22, stamina: -17, controversy: 9, viewers: 220, clips: 1 }],
      ["Perform interpretive silence", "Strange enough to work", { hype: 9, stamina: -3, viewers: 90, appeal: 4 }]
    ]
  },
  {
    tag: "FRONT DOOR", title: "Someone is at the door",
    body: "No delivery notification. The doorknob just moved a little.",
    choices: [
      ["Answer on stream", "Maximum content potential", { hype: 15, controversy: 12, viewers: 165, chaos: 15 }],
      ["Pretend nobody lives here", "Protect the vibe", { hype: -5, controversy: -3, stamina: 3 }]
    ]
  },
  {
    tag: "CHAT POLL", title: "Rate your apartment setup",
    body: "Chat requests brutal honesty. Unfortunately, they have plenty.",
    choices: [
      ["Invite the roast", "Lose dignity, gain viewers", { hype: 14, appeal: -5, viewers: 140, stamina: -4 }],
      ["Defend every purchase", "Controversial lamp discourse", { hype: 8, controversy: 11, viewers: 80, appeal: 5 }]
    ]
  }
];

let state = createInitialState();
let player = { x: 4.2, y: 4.0, dir: .25, bob: 0 };
let running = false;
let pausedForUI = false;
let elapsed = 0;
let lastTime = performance.now();
let lastChat = 0;
let nextEvent = 28;
let currentDecision = null;
let decisionDeadline = 0;
let minigame = null;
let currentTarget = null;
let contentHistory = [];
let audioContext = null;
let muted = false;
const keys = new Set();
const depthBuffer = [];

function resize() {
  const ratio = Math.min(devicePixelRatio || 1, 1.5);
  canvas.width = Math.floor(innerWidth * ratio);
  canvas.height = Math.floor(innerHeight * ratio);
}
addEventListener("resize", resize);
resize();

function lockPointer() {
  try {
    const request = canvas.requestPointerLock?.();
    request?.catch?.(() => {});
  } catch {}
}

function solid(x, y) {
  const row = map[Math.floor(y)];
  return !row || row[Math.floor(x)] !== "0";
}

function wallAt(x, y) {
  const row = map[Math.floor(y)];
  return Number(row?.[Math.floor(x)] || 1);
}

function castRay(angle) {
  const sin = Math.sin(angle), cos = Math.cos(angle);
  let distance = 0;
  let lastCellX = Math.floor(player.x), lastCellY = Math.floor(player.y);
  let hitX = player.x, hitY = player.y;
  while (distance < 24) {
    distance += .025;
    hitX = player.x + cos * distance;
    hitY = player.y + sin * distance;
    if (solid(hitX, hitY)) break;
    lastCellX = Math.floor(hitX);
    lastCellY = Math.floor(hitY);
  }
  const cellX = Math.floor(hitX), cellY = Math.floor(hitY);
  const side = cellX !== lastCellX ? 0 : 1;
  return { distance, type: wallAt(hitX, hitY), side, hitX, hitY };
}

function renderWorld() {
  const w = canvas.width, h = canvas.height;
  const horizon = h * .48 + Math.sin(player.bob * 2) * h * .006;
  const ceiling = ctx.createLinearGradient(0, 0, 0, horizon);
  ceiling.addColorStop(0, "#160d21");
  ceiling.addColorStop(.65, "#39213e");
  ceiling.addColorStop(1, "#7e3e64");
  ctx.fillStyle = ceiling;
  ctx.fillRect(0, 0, w, horizon);
  const floor = ctx.createLinearGradient(0, horizon, 0, h);
  floor.addColorStop(0, "#5a2c48");
  floor.addColorStop(.35, "#2b182e");
  floor.addColorStop(1, "#100918");
  ctx.fillStyle = floor;
  ctx.fillRect(0, horizon, w, h - horizon);

  const columns = Math.min(640, Math.ceil(w / 2));
  const colWidth = w / columns;
  depthBuffer.length = columns;
  for (let column = 0; column < columns; column++) {
    const cameraX = column / columns - .5;
    const rayAngle = player.dir + cameraX * FOV;
    const hit = castRay(rayAngle);
    const corrected = hit.distance * Math.cos(rayAngle - player.dir);
    depthBuffer[column] = corrected;
    const wallHeight = Math.min(h * 1.4, h / Math.max(corrected, .01));
    const y = horizon - wallHeight / 2;
    const palette = wallColors[hit.type] || wallColors[1];
    const shade = clamp(1 - corrected / 19, .18, 1);
    ctx.fillStyle = tint(hit.side ? palette[0] : palette[1], shade);
    ctx.fillRect(column * colWidth, y, colWidth + 1, wallHeight);
    if (corrected < 9 && column % 9 === 0) {
      ctx.fillStyle = `rgba(255,220,235,${.03 * shade})`;
      ctx.fillRect(column * colWidth, y, 1, wallHeight);
    }
  }
  drawCeilingGlow(w, h, horizon);
  drawProps(w, h, horizon, columns);
}

function tint(hex, amount) {
  const value = parseInt(hex.slice(1), 16);
  const r = (value >> 16) & 255, g = (value >> 8) & 255, b = value & 255;
  return `rgb(${Math.round(r * amount)},${Math.round(g * amount)},${Math.round(b * amount)})`;
}

function drawCeilingGlow(w, h, horizon) {
  const glow = ctx.createRadialGradient(w * .7, horizon * .35, 0, w * .7, horizon * .35, w * .36);
  glow.addColorStop(0, "rgba(255,86,165,.14)");
  glow.addColorStop(1, "rgba(255,86,165,0)");
  ctx.fillStyle = glow;
  ctx.fillRect(0, 0, w, horizon);
}

function relativeAngle(x, y) {
  let angle = Math.atan2(y - player.y, x - player.x) - player.dir;
  while (angle > Math.PI) angle -= Math.PI * 2;
  while (angle < -Math.PI) angle += Math.PI * 2;
  return angle;
}

function drawProps(w, h, horizon, columns) {
  const visible = props
    .map((prop) => ({ ...prop, distance: Math.hypot(prop.x - player.x, prop.y - player.y), angle: relativeAngle(prop.x, prop.y) }))
    .filter((prop) => Math.abs(prop.angle) < FOV * .72 && prop.distance > .35)
    .sort((a, b) => b.distance - a.distance);

  for (const prop of visible) {
    const corrected = prop.distance * Math.cos(prop.angle);
    const screenX = w * (.5 + prop.angle / FOV);
    const size = Math.min(h * .7, h * .72 / corrected);
    const column = clamp(Math.floor((screenX / w) * columns), 0, columns - 1);
    if (corrected > depthBuffer[column] + .25) continue;
    const y = horizon + size * .23;
    drawProp(prop, screenX, y, size);
  }
}

function drawProp(prop, x, floorY, size) {
  ctx.save();
  ctx.translate(x, floorY);
  const active = currentTarget?.id === prop.id;
  if (active) {
    ctx.shadowColor = prop.color;
    ctx.shadowBlur = 25;
  }
  ctx.lineWidth = Math.max(1, size * .025);
  ctx.strokeStyle = active ? "#fff" : prop.color;
  ctx.fillStyle = tint(prop.color, .58);
  switch (prop.icon) {
    case "monitor":
      ctx.fillRect(-size * .42, -size * .72, size * .84, size * .48);
      ctx.strokeRect(-size * .42, -size * .72, size * .84, size * .48);
      ctx.fillStyle = "#e7b7ff"; ctx.fillRect(-size * .32, -size * .62, size * .64, size * .27);
      ctx.fillStyle = prop.color; ctx.fillRect(-size * .06, -size * .24, size * .12, size * .24);
      ctx.fillRect(-size * .28, 0, size * .56, size * .07); break;
    case "ring":
      ctx.beginPath(); ctx.arc(0, -size * .55, size * .28, 0, Math.PI * 2); ctx.stroke();
      ctx.beginPath(); ctx.arc(0, -size * .55, size * .17, 0, Math.PI * 2); ctx.stroke();
      ctx.fillRect(-size * .025, -size * .28, size * .05, size * .55); break;
    case "camera":
      ctx.fillRect(-size * .32, -size * .65, size * .64, size * .36);
      ctx.beginPath(); ctx.arc(0, -size * .47, size * .12, 0, Math.PI * 2); ctx.fillStyle = "#130b1b"; ctx.fill(); ctx.stroke();
      ctx.fillStyle = prop.color; ctx.fillRect(-size * .025, -size * .3, size * .05, size * .54); break;
    case "stove":
      ctx.fillRect(-size * .45, -size * .6, size * .9, size * .6);
      ctx.fillStyle = "#24121f"; ctx.fillRect(-size * .36, -size * .49, size * .72, size * .17);
      ctx.fillStyle = "#f4bd78";
      [-.25, -.08, .09, .26].forEach((dx) => { ctx.beginPath(); ctx.arc(size * dx, -size * .23, size * .035, 0, 7); ctx.fill(); }); break;
    case "food":
      ctx.beginPath(); ctx.ellipse(0, -size * .18, size * .45, size * .14, 0, 0, 7); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#f8c76f"; ctx.beginPath(); ctx.arc(-size * .05, -size * .3, size * .22, 0, 7); ctx.fill(); break;
    case "sink":
      ctx.fillRect(-size * .46, -size * .35, size * .92, size * .35);
      ctx.fillStyle = "#1d253a"; ctx.fillRect(-size * .33, -size * .31, size * .66, size * .14);
      ctx.beginPath(); ctx.arc(size * .1, -size * .48, size * .14, Math.PI, Math.PI * 2); ctx.stroke(); break;
    case "phone":
      roundRect(-size * .18, -size * .62, size * .36, size * .62, size * .06); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#1a1022"; ctx.fillRect(-size * .13, -size * .56, size * .26, size * .44); break;
    case "mirror":
      ctx.beginPath(); ctx.ellipse(0, -size * .5, size * .34, size * .5, 0, 0, 7); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "rgba(255,235,249,.5)"; ctx.beginPath(); ctx.ellipse(-size * .08, -size * .57, size * .13, size * .31, -.2, 0, 7); ctx.fill(); break;
    case "neon":
      ctx.shadowColor = prop.color; ctx.shadowBlur = size * .3; ctx.strokeStyle = prop.color;
      ctx.beginPath(); ctx.arc(-size * .14, -size * .45, size * .2, .2, 6); ctx.stroke();
      ctx.beginPath(); ctx.arc(size * .17, -size * .45, size * .2, .2, 6); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(0, -size * .6); ctx.quadraticCurveTo(size * .15, -size * .9, size * .34, -size * .86); ctx.stroke(); break;
    case "door":
      ctx.fillRect(-size * .34, -size * .92, size * .68, size * .92); ctx.strokeRect(-size * .34, -size * .92, size * .68, size * .92);
      ctx.fillStyle = "#f2c274"; ctx.beginPath(); ctx.arc(size * .22, -size * .43, size * .04, 0, 7); ctx.fill(); break;
    case "couch":
      roundRect(-size * .6, -size * .48, size * 1.2, size * .45, size * .13); ctx.fill(); ctx.stroke();
      roundRect(-size * .52, -size * .62, size * .47, size * .4, size * .09); ctx.fill(); ctx.stroke();
      roundRect(size * .05, -size * .62, size * .47, size * .4, size * .09); ctx.fill(); ctx.stroke(); break;
    case "mic":
      ctx.beginPath(); ctx.ellipse(0, -size * .65, size * .13, size * .24, 0, 0, 7); ctx.fill(); ctx.stroke();
      ctx.fillRect(-size * .025, -size * .42, size * .05, size * .42); break;
  }
  if (active && size > 55) {
    ctx.shadowBlur = 6;
    ctx.font = `${Math.max(9, size * .08)}px DM Mono`;
    ctx.textAlign = "center";
    ctx.fillStyle = "white";
    ctx.fillText(prop.name, 0, -size * 1.02);
  }
  ctx.restore();
}

function roundRect(x, y, width, height, radius) {
  ctx.beginPath();
  ctx.roundRect(x, y, width, height, radius);
}

function updateMovement(dt) {
  if (!running || pausedForUI) return;
  let forward = 0, strafe = 0;
  if (keys.has("KeyW")) forward += 1;
  if (keys.has("KeyS")) forward -= 1;
  if (keys.has("KeyD")) strafe += 1;
  if (keys.has("KeyA")) strafe -= 1;
  if (keys.has("ArrowLeft")) player.dir -= dt * 1.8;
  if (keys.has("ArrowRight")) player.dir += dt * 1.8;
  const moving = forward || strafe;
  const sprint = keys.has("ShiftLeft") && state.stamina > 5;
  const speed = sprint ? 3.1 : 1.9;
  if (sprint && moving) state.stamina = clamp(state.stamina - dt * 2.2);
  const length = Math.hypot(forward, strafe) || 1;
  const dx = (Math.cos(player.dir) * forward + Math.cos(player.dir + Math.PI / 2) * strafe) / length * speed * dt;
  const dy = (Math.sin(player.dir) * forward + Math.sin(player.dir + Math.PI / 2) * strafe) / length * speed * dt;
  if (!solid(player.x + dx * 1.5, player.y)) player.x += dx;
  if (!solid(player.x, player.y + dy * 1.5)) player.y += dy;
  if (moving) player.bob += dt * (sprint ? 9 : 6);
}

function updateTarget() {
  currentTarget = null;
  let best = Infinity;
  for (const prop of props) {
    const distance = Math.hypot(prop.x - player.x, prop.y - player.y);
    const angle = Math.abs(relativeAngle(prop.x, prop.y));
    if (distance < 2.15 && angle < .38 && distance < best) {
      const ray = castRay(player.dir + relativeAngle(prop.x, prop.y));
      if (ray.distance + .25 >= distance) {
        currentTarget = prop;
        best = distance;
      }
    }
  }
  $("#interaction").classList.toggle("hidden", !currentTarget || pausedForUI || !running);
  if (currentTarget) $("#interactionName").textContent = currentTarget.name;
}

function interact() {
  if (!currentTarget || pausedForUI || !running) return;
  const prop = currentTarget;
  const now = elapsed;
  if (prop.lastUsed && now - prop.lastUsed < prop.cooldown) {
    toast("CHAT HAS SEEN THIS BIT ALREADY");
    addChat("mod_moss", `maybe give the ${prop.name.toLowerCase()} a minute`);
    state = applyEffects(state, { hype: -4, viewers: -20 });
    return;
  }
  prop.lastUsed = now;
  if (prop.minigame) {
    beginMinigame(prop.minigame);
    return;
  }
  performContent(prop);
}

function performContent(prop, bonus = null) {
  const repeatedZone = contentHistory.slice(-2).includes(prop.id);
  const effects = { ...(prop.effects || {}) };
  if (repeatedZone) {
    effects.hype = (effects.hype || 0) - 7;
    effects.viewers = (effects.viewers || 0) - 45;
  }
  if (bonus) Object.entries(bonus).forEach(([key, value]) => effects[key] = (effects[key] || 0) + value);
  state = applyEffects(state, effects);
  contentHistory.push(prop.id);
  contentHistory = contentHistory.slice(-6);
  updateCombo(prop.id);
  addChat(...reactiveChat(prop.id));
  setTimeout(() => addChat("clipfarm", prop.message || "That was content, technically."), 450);
  toast(prop.action || "CONTENT MOMENT", effects.clips ? "gold" : "");
  sound("success");
  updateUI(true);
}

function updateCombo(id) {
  const recent = contentHistory.slice(-4);
  const unique = new Set(recent);
  if (unique.size === recent.length && recent.length >= 2) {
    state.combo = Math.min(5, state.combo + 1);
    state = applyEffects(state, { hype: state.combo * 2, viewers: state.combo * 18 });
    $("#comboValue").textContent = state.combo;
    $("#combo").classList.remove("hidden");
    clearTimeout(updateCombo.timer);
    updateCombo.timer = setTimeout(() => $("#combo").classList.add("hidden"), 2700);
    if (state.combo >= 4) {
      state = applyEffects(state, { clips: 1, money: 5 });
      toast("CLIP-WORTHY STREAK!", "gold");
    }
  } else if (recent.at(-2) === id) {
    state.combo = 0;
    $("#combo").classList.add("hidden");
  }
}

function reactiveChat(id) {
  const reactions = {
    computer: ["bufferingbae", "THE PIXELS HAVE RETURNED"],
    ring: ["glittertax", "face card + ring light = undefeated"],
    camera: ["chaircritic", "new angle just dropped"],
    food: ["soupfan", "oh no the chewing discourse begins"],
    sink: ["rentdue", "DISHWASHING ARC I USED TO PRAY FOR TIMES LIKE THIS"],
    phone: ["parasocialite", "PUT THE PHONE DOWN (keep reading)"],
    mirror: ["cherrybomb88", "FIT CHECK APPROVED"],
    neon: ["ambientrat", "the cherry light is carrying the production"],
    couch: ["moonmilk", "cozy intermission unlocked"],
    mic: ["tabhoarder", "I came back at the exact wrong note"]
  };
  return reactions[id] || ["pixelpigeon", "content has occurred"];
}

function beginMinigame(type) {
  pausedForUI = true;
  minigame = { type, t: Math.random() * .5, direction: 1 };
  $("#minigame").classList.remove("hidden");
  if (type === "cook") {
    $("#miniEyebrow").textContent = "COOKING CONTENT";
    $("#miniTitle").textContent = "Flip it at the perfect moment";
    $("#miniText").textContent = "Press SPACE when the marker crosses the sweet spot.";
    $("#sweetSpot").style.left = "58%";
  } else {
    $("#miniEyebrow").textContent = "DOOR CHAOS";
    $("#miniTitle").textContent = "Time the stealthy door check";
    $("#miniText").textContent = "Press SPACE in the safe zone before the knocking escalates.";
    $("#sweetSpot").style.left = "26%";
  }
  sound("alert");
}

function resolveMinigame() {
  if (!minigame) return;
  const position = minigame.t;
  const target = minigame.type === "cook" ? [.58, .74] : [.26, .42];
  const perfect = position >= target[0] && position <= target[1];
  const type = minigame.type;
  minigame = null;
  pausedForUI = false;
  $("#minigame").classList.add("hidden");
  if (type === "cook") {
    performContent(props.find((p) => p.id === "stove"), perfect
      ? { hype: 17, stamina: 12, viewers: 190, money: 7, clips: 1 }
      : { hype: -8, stamina: 5, controversy: 8, viewers: 35 });
    toast(perfect ? "PERFECT FLIP — CHAT ERUPTS" : "SLIGHTLY BURNT, HIGHLY WATCHABLE", perfect ? "gold" : "");
  } else {
    performContent(props.find((p) => p.id === "door"), perfect
      ? { hype: 15, controversy: -4, viewers: 145, clips: 1 }
      : { hype: 8, controversy: 14, chaos: 18, viewers: 95 });
    addChat("glittertax", perfect ? "the stealth door peek was CINEMA" : "WHY DID YOU YELL WHO IS IT");
    toast(perfect ? "CRISIS HANDLED ON CAMERA" : "NEIGHBOR LORE ESCALATES", perfect ? "gold" : "");
  }
}

function showDecision() {
  if (pausedForUI || !running) return;
  currentDecision = events[Math.floor(Math.random() * events.length)];
  pausedForUI = true;
  decisionDeadline = elapsed + 12;
  $("#decisionTag").textContent = currentDecision.tag;
  $("#decisionTitle").textContent = currentDecision.title;
  $("#decisionBody").textContent = currentDecision.body;
  const choices = $("#decisionChoices");
  choices.replaceChildren();
  currentDecision.choices.forEach(([label, hint, effects], index) => {
    const button = document.createElement("button");
    button.className = "choice";
    button.innerHTML = `<strong>${index + 1}. ${label}</strong><small>${hint}</small>`;
    button.addEventListener("click", () => chooseDecision(index));
    choices.append(button);
  });
  $("#decision").classList.remove("hidden");
  sound("alert");
}

function chooseDecision(index) {
  if (!currentDecision) return;
  const choice = currentDecision.choices[index] || currentDecision.choices[1];
  state = applyEffects(state, choice[2]);
  addChat("mod_moss", `Streamer chose: ${choice[0]}`);
  addChat(...chatLibrary[Math.floor(Math.random() * chatLibrary.length)]);
  if (choice[2].clips) toast("CLIP-WORTHY DECISION", "gold");
  $("#decision").classList.add("hidden");
  currentDecision = null;
  pausedForUI = false;
  nextEvent = elapsed + Math.max(22, 38 - state.chaos * .14);
  sound("success");
  updateUI(true);
}

function simulationTick(dt) {
  if (!running || state.ended) return;
  elapsed += dt;
  if (pausedForUI) return;
  const roomBonus = (state.appeal - 50) / 50;
  const excitement = (state.hype - 45) / 45;
  state.stamina = clamp(state.stamina - dt * .075);
  state.quality = clamp(state.quality - dt * (.045 + state.chaos * .0008));
  state.controversy = clamp(state.controversy - dt * .018);
  state.hype = clamp(state.hype - dt * (.055 - roomBonus * .02));
  const viewerRate = excitement * 3.3 + roomBonus * 1.2 - state.controversy * .014 - (state.quality < 30 ? 2.5 : 0);
  state.viewers = Math.max(0, Math.round(state.viewers + viewerRate * dt));
  state.peakViewers = Math.max(state.peakViewers, state.viewers);

  if (elapsed - lastChat > Math.max(2.7, 5.2 - state.hype / 45)) {
    const [user, text] = chatLibrary[Math.floor(Math.random() * chatLibrary.length)];
    addChat(user, text);
    lastChat = elapsed;
    if (Math.random() < .12 + state.hype / 500) donation();
  }
  if (elapsed >= nextEvent) showDecision();
  const ending = getEnding(state, elapsed, RUN_DURATION);
  if (ending) endGame(ending);
}

function donation() {
  const amount = [2, 3, 5, 10, 20][Math.floor(Math.random() * 5)];
  state = applyEffects(state, { money: amount, hype: 1 });
  addChat("DONATION", `$${amount} — ${["do the room tour!!", "for emotional damages", "stay awake queen", "open the door coward"][Math.floor(Math.random() * 4)]}`, true);
  sound("coin");
}

function currentZone() {
  return zones.find((zone) => zone.test(player.x, player.y));
}

function updateUI(bump = false) {
  $("#viewers").textContent = Math.round(state.viewers).toLocaleString();
  $("#hypeValue").textContent = Math.round(state.hype);
  $("#staminaValue").textContent = Math.round(state.stamina);
  $("#controversyValue").textContent = Math.round(state.controversy);
  $("#qualityValue").textContent = Math.round(state.quality);
  $("#money").textContent = `$${Math.round(state.money)}`;
  $("#hypeBar").style.width = `${state.hype}%`;
  $("#staminaBar").style.width = `${state.stamina}%`;
  $("#controversyBar").style.width = `${state.controversy}%`;
  $("#qualityBar").style.width = `${state.quality}%`;
  $("#appealBar").style.width = `${state.appeal}%`;
  $("#appealValue").textContent = `${Math.round(state.appeal)}%`;
  const zone = currentZone();
  $("#zoneLabel").textContent = zone.name;
  $("#runtime").textContent = formatTime(elapsed);
  $("#moodLabel").textContent = `MOOD: ${state.hype > 75 ? "FERAL" : state.hype > 48 ? "LOCKED IN" : state.hype > 25 ? "RESTLESS" : "BORED"}`;
  if (currentDecision) $("#decisionTimer").textContent = Math.max(0, Math.ceil(decisionDeadline - elapsed));
  if (bump) {
    document.querySelectorAll(".stat").forEach((el) => el.classList.add("bump"));
    setTimeout(() => document.querySelectorAll(".stat").forEach((el) => el.classList.remove("bump")), 220);
  }
}

function formatTime(seconds) {
  const inWorldMinutes = Math.floor(seconds * 4);
  const hours = Math.floor(inWorldMinutes / 60);
  const minutes = inWorldMinutes % 60;
  return `${String(hours).padStart(2, "0")}:${String(minutes).padStart(2, "0")}`;
}

function addChat(user, text, donationLine = false) {
  const line = document.createElement("div");
  line.className = `chat-line${donationLine ? " donation" : ""}`;
  line.innerHTML = `<b>${escapeHTML(user)}</b>${escapeHTML(text)}`;
  $("#chatFeed").append(line);
  while ($("#chatFeed").children.length > 13) $("#chatFeed").firstElementChild.remove();
  $("#chatFeed").scrollTop = $("#chatFeed").scrollHeight;
}

function escapeHTML(text) {
  const div = document.createElement("div");
  div.textContent = text;
  return div.innerHTML;
}

function toast(text, variant = "") {
  const el = document.createElement("div");
  el.className = `toast ${variant}`;
  el.textContent = text;
  $("#toastLayer").append(el);
  setTimeout(() => el.remove(), 2600);
}

function sound(type) {
  if (muted) return;
  try {
    audioContext ||= new AudioContext();
    const oscillator = audioContext.createOscillator();
    const gain = audioContext.createGain();
    oscillator.connect(gain).connect(audioContext.destination);
    const now = audioContext.currentTime;
    const notes = type === "success" ? [440, 660] : type === "coin" ? [720, 940] : [240, 180];
    oscillator.frequency.setValueAtTime(notes[0], now);
    oscillator.frequency.exponentialRampToValueAtTime(notes[1], now + .12);
    gain.gain.setValueAtTime(.06, now);
    gain.gain.exponentialRampToValueAtTime(.001, now + .18);
    oscillator.start(now);
    oscillator.stop(now + .2);
  } catch {}
}

function endGame(type) {
  if (state.ended) return;
  state.ended = true;
  running = false;
  document.exitPointerLock?.();
  const endings = {
    success: ["STREAM COMPLETE", "You made it to dawn.", "Against all odds, the apartment survived. So did your brand."],
    bored: ["STREAM ENDED: 0 VIEWERS", "Chat wandered off.", "The room got quiet. Somewhere, a cooking stream gained 1,200 viewers."],
    cancelled: ["STREAM SHUT DOWN", "The bit went too far.", "Your mod pulled the plug. The apology-notes draft is already open."],
    collapse: ["STREAM ENDED: EXHAUSTION", "You became the content.", "The final clip is eight seconds of you falling asleep into a decorative pillow."],
    offline: ["CONNECTION LOST", "The Wi-Fi gave up first.", "The router blinked one final time and chose peace."]
  };
  const [stamp, title, body] = endings[type];
  $("#endingStamp").textContent = stamp;
  $("#endingTitle").textContent = title;
  $("#endingBody").textContent = body;
  $("#peakViewers").textContent = state.peakViewers.toLocaleString();
  $("#earned").textContent = `$${Math.round(state.money)}`;
  $("#clipsMade").textContent = state.clips;
  $("#endScreen").classList.remove("hidden");
  sound(type === "success" ? "success" : "alert");
}

function resetGame() {
  state = createInitialState();
  player = { x: 4.2, y: 4.0, dir: .25, bob: 0 };
  elapsed = 0;
  lastChat = 0;
  nextEvent = 28;
  currentDecision = null;
  minigame = null;
  pausedForUI = false;
  contentHistory = [];
  props.forEach((p) => delete p.lastUsed);
  $("#chatFeed").replaceChildren();
  $("#endScreen").classList.add("hidden");
  $("#decision").classList.add("hidden");
  $("#minigame").classList.add("hidden");
  running = true;
  addChat("mod_moss", "Welcome to hour one. Be normal (optional).");
  addChat("pixelpigeon", "THE ROOM??? hello aesthetic department");
  addChat("bufferingbae", "stream quality looks suspiciously stable");
  updateUI();
  lockPointer();
}

function frame(time) {
  const dt = Math.min(.05, (time - lastTime) / 1000);
  lastTime = time;
  updateMovement(dt);
  simulationTick(dt);
  if (minigame) {
    minigame.t += minigame.direction * dt * .78;
    if (minigame.t >= .98 || minigame.t <= .02) minigame.direction *= -1;
    $("#timingMarker").style.left = `${minigame.t * 100}%`;
  }
  if (currentDecision && elapsed >= decisionDeadline) chooseDecision(1);
  updateTarget();
  renderWorld();
  updateUI();
  requestAnimationFrame(frame);
}

addEventListener("keydown", (event) => {
  keys.add(event.code);
  if (event.code === "KeyE") interact();
  if (event.code === "Space" && minigame) {
    event.preventDefault();
    resolveMinigame();
  }
  if (currentDecision && ["Digit1", "Digit2"].includes(event.code)) chooseDecision(Number(event.code.at(-1)) - 1);
  if (event.code === "KeyM") toggleMute();
});
addEventListener("keyup", (event) => keys.delete(event.code));
addEventListener("mousemove", (event) => {
  if (document.pointerLockElement === canvas && running && !pausedForUI) player.dir += event.movementX * .0023;
});
canvas.addEventListener("click", () => {
  if (running && !pausedForUI && document.pointerLockElement !== canvas) lockPointer();
});

function toggleMute() {
  muted = !muted;
  $("#muteButton").textContent = muted ? "×" : "♫";
}

$("#startButton").addEventListener("click", () => {
  $("#startScreen").classList.add("hidden");
  resetGame();
});
$("#restartButton").addEventListener("click", resetGame);
$("#muteButton").addEventListener("click", toggleMute);

renderWorld();
updateUI();
requestAnimationFrame(frame);
