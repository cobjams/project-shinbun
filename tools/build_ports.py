#!/usr/bin/env python3
"""
Build the playable ports and interactive reverse-engineering suite for
Project Shinbun ("- W A R R I O R -" KEEN FINE Edition):
  1. `output/web/index.html` + `output/web/game_bundle.js` (HTML5/Canvas playable
     RPG port + Map/Event Inspector + Database/Monster Viewer + Dialogue Search
     + WebAudio BGM sequencer).
  2. `output/godot_project/` (Godot 4.2+ project with full Play Mode parity
     plus interactive Edit Mode: Visual Tile Picker, Layer 1/2 Map Painter,
     Map Intro Event & Event Page/Condition/Bytecode Editor with JSON Save).
"""

import base64
import json
import os
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS_DIR = ROOT / "output" / "assets"
AUDIO_DIR = ROOT / "output" / "audio"
DATA_DIR = ROOT / "output" / "data"
WEB_DIR = ROOT / "output" / "web"
GODOT_DIR = ROOT / "output" / "godot_project"


def encode_png_b64(path: Path) -> str:
    if not path.exists():
        return ""
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def build_data_bundle() -> dict:
    with open(DATA_DIR / "system.json") as f:
        system_data = json.load(f)

    maps_by_id = {}
    for m_entry in system_data["map_directory"]:
        mpath = DATA_DIR / "maps" / m_entry["json_file"]
        with open(mpath) as f:
            maps_by_id[str(m_entry["map_id"])] = json.load(f)

    bgm_notes = {}
    bgm_notes_path = AUDIO_DIR / "bgm_notes.json"
    if bgm_notes_path.exists():
        with open(bgm_notes_path) as f:
            raw_bgm = json.load(f)
            for k, v in raw_bgm.items():
                bgm_notes[k] = {
                    "tempo_bpm": v.get("tempo_bpm", 120),
                    "notes": v.get("notes", [])[:250],
                }

    images = {
        "title": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_00_custom_title.png"),
        "battle_bg_1": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_01.png"),
        "battle_bg_6": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_06.png"),
        "backgrounds": {},
        "tilesets": {},
        "sprites": {},
        "monsters": {},
    }

    bg_dir = ASSETS_DIR / "backgrounds"
    if bg_dir.exists():
        for p in sorted(bg_dir.glob("background_*.png")):
            images["backgrounds"][p.name] = encode_png_b64(p)

    ts_dir = ASSETS_DIR / "tilesets"
    if ts_dir.exists():
        for pat in ("tileset_rec_*.png", "tileset_global_l2.png", "sub_tileset_*.png"):
            for p in sorted(ts_dir.glob(pat)):
                images["tilesets"][p.name] = encode_png_b64(p)

    for p in sorted((ASSETS_DIR / "sprites").glob("*.png")):
        if p.name != "map_objects_atlas.png":
            images["sprites"][p.name] = encode_png_b64(p)

    for p in sorted((ASSETS_DIR / "monsters").glob("monster_*.png")):
        images["monsters"][p.name] = encode_png_b64(p)

    return {
        "system": system_data,
        "maps": maps_by_id,
        "bgm": bgm_notes,
        "images": images,
    }


HTML_TEMPLATE = r"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>- W A R R I O R - (KEEN FINE Edition) | Project Shinbun Playable Port &amp; Explorer</title>
<style>
  :root {
    --bg-dark: #0d0f14;
    --bg-panel: #161922;
    --bg-card: #1e2330;
    --border: #2e364a;
    --accent: #e05252;
    --accent-gold: #f0c654;
    --accent-cyan: #54c6f0;
    --text: #e8ecf4;
    --text-dim: #9aa4b8;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    background: var(--bg-dark);
    color: var(--text);
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
    min-height: 100vh;
    display: flex;
    flex-direction: column;
  }
  header {
    background: linear-gradient(90deg, #161018 0%, #1c1824 50%, #141923 100%);
    border-bottom: 1px solid var(--border);
    padding: 10px 18px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 10px;
  }
  .brand { display: flex; align-items: center; gap: 12px; }
  .brand-badge {
    background: var(--accent); color: #fff; font-weight: 800; font-size: 12px;
    padding: 4px 8px; border-radius: 4px; letter-spacing: 1px;
  }
  .brand h1 { font-size: 17px; letter-spacing: 1.5px; color: var(--accent-gold); font-family: monospace; }
  .brand span { font-size: 12px; color: var(--text-dim); }
  .nav-tabs { display: flex; gap: 6px; flex-wrap: wrap; }
  .tab-btn {
    background: var(--bg-card); color: var(--text-dim); border: 1px solid var(--border);
    padding: 7px 14px; border-radius: 6px; cursor: pointer; font-size: 13px; font-weight: 600;
    transition: all 0.15s;
  }
  .tab-btn:hover { color: var(--text); border-color: #4b5675; }
  .tab-btn.active { background: var(--accent); color: #fff; border-color: var(--accent); }
  main { flex: 1; display: flex; overflow: hidden; height: calc(100vh - 54px); }
  .tab-pane { display: none; width: 100%; height: 100%; overflow: hidden; }
  .tab-pane.active { display: flex; }
  .game-layout { display: flex; width: 100%; height: 100%; }
  .viewport-col {
    flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center;
    background: #08090c; padding: 12px; position: relative; overflow: auto;
  }
  .canvas-wrap {
    position: relative; border: 2px solid #384158; border-radius: 6px;
    box-shadow: 0 12px 36px rgba(0,0,0,0.75); background: #000;
    max-width: 100%;
  }
  canvas { display: block; image-rendering: pixelated; image-rendering: crisp-edges; max-width: 100%; height: auto; }
  .controls-bar {
    margin-top: 10px; display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: center;
  }
  .btn {
    background: var(--bg-card); color: var(--text); border: 1px solid var(--border);
    padding: 6px 11px; border-radius: 5px; cursor: pointer; font-size: 12px; font-weight: 600;
  }
  .btn:hover { border-color: var(--accent-cyan); }
  .btn.primary { background: #2b4c7e; border-color: #4a78bd; }
  .btn.danger { background: #6b2424; border-color: #a83a3a; }
  select, input[type="text"] {
    background: var(--bg-card); color: var(--text); border: 1px solid var(--border);
    padding: 6px 10px; border-radius: 5px; font-size: 12px;
  }
  .sidebar-col {
    width: 350px; background: var(--bg-panel); border-left: 1px solid var(--border);
    display: flex; flex-direction: column; overflow-y: auto; padding: 14px; gap: 12px;
  }
  .panel-box {
    background: var(--bg-card); border: 1px solid var(--border); border-radius: 6px; padding: 10px 12px;
  }
  .panel-title {
    font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.8px;
    color: var(--accent-gold); margin-bottom: 8px; display: flex; justify-content: space-between; align-items: center;
  }
  .party-row {
    display: flex; align-items: center; gap: 8px; padding: 5px 0;
    border-bottom: 1px solid rgba(255,255,255,0.06); font-size: 12px;
  }
  .party-row:last-child { border-bottom: none; }
  .stat-pill {
    background: rgba(0,0,0,0.35); padding: 2px 6px; border-radius: 4px;
    font-family: monospace; font-size: 11px;
  }
  .log-list {
    max-height: 160px; overflow-y: auto; font-family: monospace; font-size: 11px;
    color: var(--text-dim); display: flex; flex-direction: column; gap: 4px;
  }
  .split-pane { display: flex; width: 100%; height: 100%; }
  .left-list {
    width: 290px; background: var(--bg-panel); border-right: 1px solid var(--border);
    overflow-y: auto; padding: 10px; display: flex; flex-direction: column; gap: 4px;
  }
  .list-item {
    padding: 8px 10px; border-radius: 5px; cursor: pointer; font-size: 12px;
    border: 1px solid transparent; display: flex; justify-content: space-between; align-items: center;
  }
  .list-item:hover { background: var(--bg-card); }
  .list-item.active { background: #23304c; border-color: var(--accent-cyan); color: #fff; }
  .center-stage { flex: 1; background: #090b0f; overflow: auto; padding: 16px; }
  .right-detail {
    width: 410px; background: var(--bg-panel); border-left: 1px solid var(--border);
    overflow-y: auto; padding: 14px; display: flex; flex-direction: column; gap: 10px;
  }
  .code-block {
    background: #0d1017; border: 1px solid var(--border); border-radius: 5px;
    padding: 8px; font-family: monospace; font-size: 11px; white-space: pre-wrap; color: #b9d2f8;
  }
  .dlg-quote {
    background: #172136; border-left: 3px solid var(--accent-gold);
    padding: 6px 10px; font-family: monospace; font-size: 12px; color: #fff;
    margin: 4px 0; white-space: pre-wrap;
  }
  .db-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 12px; }
  .db-card {
    background: var(--bg-card); border: 1px solid var(--border); border-radius: 6px;
    padding: 12px; display: flex; flex-direction: column; gap: 8px;
  }
  .db-card img { image-rendering: pixelated; align-self: center; background: rgba(0,0,0,0.4); border-radius: 4px; padding: 4px; }
  .badge {
    display: inline-block; padding: 2px 6px; border-radius: 4px; font-size: 10px;
    font-weight: 700; background: #2b354d; color: var(--accent-cyan);
  }
  .badge.custom { background: #5a2232; color: #ff98b0; }
  @media (max-width: 900px) {
    .game-layout, .split-pane { flex-direction: column; overflow-y: auto; }
    main { height: auto; overflow: visible; }
    .sidebar-col, .left-list, .right-detail { width: 100%; max-height: none; border-left: none; border-top: 1px solid var(--border); }
  }
</style>
</head>
<body>

<header>
  <div class="brand">
    <span class="brand-badge">SLUS-00640</span>
    <h1>- W A R R I O R -</h1>
    <span>KEEN FINE Edition &bull; molasses prod. (Colby Shenkle, James Coburn, Matt Olsen)</span>
  </div>
  <div class="nav-tabs">
    <button class="tab-btn active" onclick="switchTab('play')">Playable Game</button>
    <button class="tab-btn" onclick="switchTab('maps')">Map &amp; Event Inspector (33)</button>
    <button class="tab-btn" onclick="switchTab('db')">Database &amp; Monsters</button>
    <button class="tab-btn" onclick="switchTab('search')">Dialogue &amp; Script Search</button>
  </div>
</header>

<main>
  <!-- TAB 1: PLAYABLE RPG PORT -->
  <section id="tab-play" class="tab-pane active">
    <div class="game-layout">
      <div class="viewport-col">
        <div class="canvas-wrap">
          <canvas id="gameCanvas" width="576" height="416"></canvas>
        </div>
        <div class="controls-bar">
          <button class="btn primary" onclick="gameAction()">Action / Confirm (Space/Enter)</button>
          <button class="btn" onclick="moveStep(0,-1)">&#9650; Up</button>
          <button class="btn" onclick="moveStep(0,1)">&#9660; Down</button>
          <button class="btn" onclick="moveStep(-1,0)">&#9664; Left</button>
          <button class="btn" onclick="moveStep(1,0)">&#9654; Right</button>
          <label style="font-size:12px; display:flex; align-items:center; gap:4px;">
            <input type="checkbox" id="chkNoclip" onchange="state.noclip=this.checked"> Walk Through Walls
          </label>
          <label style="font-size:12px; display:flex; align-items:center; gap:4px;">
            <input type="checkbox" id="chkEncounters" checked onchange="state.encountersEnabled=this.checked"> Random Battles
          </label>
          <button class="btn" id="btnAudio" onclick="toggleAudio()">BGM: OFF</button>
        </div>
      </div>

      <aside class="sidebar-col">
        <div class="panel-box">
          <div class="panel-title">
            <span>Location &amp; Warp</span>
            <span id="lblCoords" class="stat-pill">(18, 2)</span>
          </div>
          <div style="display:flex; gap:6px; margin-bottom:6px;">
            <select id="selWarpMap" style="flex:1;" onchange="warpToMap(parseInt(this.value))"></select>
            <button class="btn primary" onclick="startNewGame()">New Game</button>
            <button class="btn" onclick="resetToTitle()">Title</button>
          </div>
          <div style="display:flex; gap:6px;">
            <select id="selTestBattle" style="flex:1;"></select>
            <button class="btn danger" onclick="startBattleByIds([parseInt(document.getElementById('selTestBattle').value)], 1, false)">Fight!</button>
          </div>
        </div>

        <div class="panel-box">
          <div class="panel-title">
            <span>NSK Party (<span id="lblGold">0</span> Change)</span>
            <button class="btn" style="padding:2px 6px; font-size:10px;" onclick="recruitAllHeroes()">Recruit All 7</button>
          </div>
          <div id="partyContainer"></div>
        </div>

        <div class="panel-box">
          <div class="panel-title">
            <span>Stuff (Inventory)</span>
            <button class="btn" style="padding:2px 6px; font-size:10px;" onclick="giveKeyQuestItems()">+Key Items</button>
          </div>
          <div id="invContainer" style="font-size:12px; color:var(--text-dim); max-height:110px; overflow-y:auto;"></div>
        </div>

        <div class="panel-box" style="flex:1; display:flex; flex-direction:column;">
          <div class="panel-title">
            <span>Event &amp; Bytecode Log</span>
            <span id="lblSwitchCount" class="stat-pill">0 Switches ON</span>
          </div>
          <div id="gameLog" class="log-list"></div>
        </div>
      </aside>
    </div>
  </section>

  <!-- TAB 2: MAP & EVENT INSPECTOR -->
  <section id="tab-maps" class="tab-pane">
    <div class="split-pane">
      <div class="left-list" id="inspectorMapList"></div>
      <div class="center-stage">
        <div style="margin-bottom:10px; display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
          <strong id="inspMapTitle" style="color:var(--accent-gold); font-size:15px;">Map 01</strong>
          <label style="font-size:12px;"><input type="checkbox" id="chkInspL1" checked onchange="renderInspectorMap()"> Layer 1</label>
          <label style="font-size:12px;"><input type="checkbox" id="chkInspL2" checked onchange="renderInspectorMap()"> Layer 2</label>
          <label style="font-size:12px;"><input type="checkbox" id="chkInspEv" checked onchange="renderInspectorMap()"> Events &amp; IDs</label>
          <label style="font-size:12px;"><input type="checkbox" id="chkInspPass" onchange="renderInspectorMap()"> Collision Overlay</label>
          <button class="btn" onclick="inspectIntroEvent()">Inspect Intro Event</button>
          <button class="btn primary" onclick="warpFromInspector()">Play From This Map</button>
        </div>
        <div class="canvas-wrap" style="display:inline-block;">
          <canvas id="inspectorCanvas" onclick="onInspectorCanvasClick(event)"></canvas>
        </div>
      </div>
      <div class="right-detail" id="inspectorEventDetail">
        <div class="panel-title">Event &amp; Page Inspector</div>
        <p style="font-size:12px; color:var(--text-dim);">Click any event marker on the map or click "Inspect Intro Event" to inspect pages, conditions, sprite graphics, and disassembled bytecode.</p>
      </div>
    </div>
  </section>

  <!-- TAB 3: DATABASE & MONSTERS -->
  <section id="tab-db" class="tab-pane">
    <div class="split-pane">
      <div class="left-list">
        <div class="list-item active" id="dbNav-monsters" onclick="showDbSection('monsters')"><span>Monsters</span><span class="badge">45</span></div>
        <div class="list-item" id="dbNav-heroes" onclick="showDbSection('heroes')"><span>Heroes (Party)</span><span class="badge">7</span></div>
        <div class="list-item" id="dbNav-items" onclick="showDbSection('items')"><span>Stuff (Items)</span><span class="badge">142</span></div>
        <div class="list-item" id="dbNav-magics" onclick="showDbSection('magics')"><span>Jukes (Skills/Magic)</span><span class="badge">62</span></div>
        <div class="list-item" id="dbNav-classes" onclick="showDbSection('classes')"><span>Ranks / Classes</span><span class="badge">11</span></div>
      </div>
      <div class="center-stage" id="dbContentArea"></div>
    </div>
  </section>

  <!-- TAB 4: DIALOGUE & SCRIPT SEARCH -->
  <section id="tab-search" class="tab-pane">
    <div class="center-stage" style="max-width:1100px; margin:0 auto; width:100%;">
      <div style="display:flex; gap:10px; margin-bottom:14px;">
        <input type="text" id="txtSearch" style="flex:1; font-size:14px; padding:9px 12px;" placeholder="Search all events &amp; intro dialogues (e.g. Jim, Duane, mop, Colby, Steve, horror, password, loose change)..." oninput="runDialogueSearch()">
        <button class="btn primary" onclick="runDialogueSearch()">Search</button>
      </div>
      <div id="searchResults" style="display:flex; flex-direction:column; gap:8px;"></div>
    </div>
  </section>
</main>

<!-- BUNDLE_SCRIPT_PLACEHOLDER -->
<script>
const SYS = GAME_BUNDLE.system;
const MAPS = GAME_BUNDLE.maps;
const BGM_DATA = GAME_BUNDLE.bgm;
const IMGS = GAME_BUNDLE.images;

const loadedImages = {};
function getImg(uri) {
  if (!uri) return null;
  if (!loadedImages[uri]) {
    const img = new Image();
    img.src = uri;
    loadedImages[uri] = img;
  }
  return loadedImages[uri];
}

if (typeof Image !== "undefined") {
  Object.values(IMGS.tilesets || {}).forEach(getImg);
  Object.values(IMGS.sprites || {}).forEach(getImg);
  Object.values(IMGS.monsters || {}).forEach(getImg);
  Object.values(IMGS.backgrounds || {}).forEach(getImg);
  getImg(IMGS.title);
  getImg(IMGS.battle_bg_1);
  getImg(IMGS.battle_bg_6);
}

// PS1 facing convention: 0=Up (0,-1), 1=Right (1,0), 2=Down (0,1), 3=Left (-1,0)
const PS1_DIRS = [[0, -1], [1, 0], [0, 1], [-1, 0]];

const state = {
  screen: "title", // "title" | "map" | "battle" | "shop" | "save" | "credits" | "gameover"
  mapId: 1,
  x: 18,
  y: 2,
  facing: 2,
  heroVisible: true,
  heroGfxOverride: {},
  animFrame: 0,
  gold: 0,
  noclip: false,
  encountersEnabled: true,
  stepCount: 0,
  switches: {},
  inventory: {},
  party: [],
  evRuntime: {},
  scriptStack: [],
  dialogueQueue: [],
  waitUntil: 0,
  tint: { r: 128, g: 128, b: 128 },
  flashColor: "#ffffff",
  flashUntil: 0,
  battle: null,
  shop: null,
  credits: null,
  audioEnabled: false,
  currentBgmId: 0,
  bgmTimer: null,
  inspMapId: 1,
  inspSelectedEvIdx: -2, // -2 means intro_event selected by default
  uiChoiceCursor: 0,
};

function createHeroInstance(heroId) {
  const h = SYS.heroes.find(x => x.id === heroId) || SYS.heroes[0];
  return {
    id: h.id,
    name: h.name,
    class_name: h.class_name,
    level: h.initial_level || 1,
    sprite_file: h.sprite_file,
    hp: h.base_stats.hp,
    maxHp: h.base_stats.hp,
    mp: h.base_stats.mp,
    maxMp: h.base_stats.mp,
    str: h.base_stats.str,
    def: h.base_stats.def,
    agi: h.base_stats.agi,
    exp: 0,
    magics: [],
  };
}

function logMsg(msg) {
  const el = typeof document !== "undefined" ? document.getElementById("gameLog") : null;
  if (!el) return;
  const div = document.createElement("div");
  div.textContent = "> " + msg;
  el.prepend(div);
  while (el.children.length > 80) el.removeChild(el.lastChild);
}

// --- CONDITION & STRICT P0..P(N-1) PAGE EVALUATOR ---
function evalPageConditions(pg, env) {
  const ctxEnv = env || state;
  const conds = pg.conditions || [];
  for (const c of conds) {
    const t = c.type;
    if (t === "switch_on") {
      if (!ctxEnv.switches[c.switch_id]) return false;
    } else if (t === "switch_off") {
      if (ctxEnv.switches[c.switch_id]) return false;
    } else if (t === "has_item") {
      if (!((ctxEnv.inventory[c.item_id] || 0) > 0)) return false;
    } else if (t === "not_has_item") {
      if ((ctxEnv.inventory[c.item_id] || 0) > 0) return false;
    } else if (t === "hero_in_party") {
      if (!(ctxEnv.party || []).some(p => p.id === c.hero_id)) return false;
    } else if (t === "hero_not_in_party") {
      if ((ctxEnv.party || []).some(p => p.id === c.hero_id)) return false;
    } else if (t === "gold_gte") {
      if ((ctxEnv.gold || 0) < (c.amount || 0)) return false;
    } else if (t === "gold_lt") {
      if ((ctxEnv.gold || 0) >= (c.amount || 0)) return false;
    }
  }
  return true;
}

function getActivePage(ev, env) {
  const pages = ev.pages || [];
  for (let i = 0; i < pages.length; i++) {
    if (evalPageConditions(pages[i], env)) return pages[i];
  }
  return null;
}

function getFirstMatchingIntroPage(m, env) {
  const pages = m.intro_event || [];
  for (let i = 0; i < pages.length; i++) {
    if (evalPageConditions(pages[i], env)) return pages[i];
  }
  return null;
}

function getEventCoords(ev, idx) {
  const m = MAPS[String(state.mapId)];
  const evIdx = typeof idx === "number" ? idx : (m ? m.events.indexOf(ev) : -1);
  const rt = evIdx >= 0 ? state.evRuntime[evIdx] : null;
  return rt ? { x: rt.x, y: rt.y } : { x: ev.x, y: ev.y };
}

function isBlockingEvent(ev, idx) {
  const m = MAPS[String(state.mapId)];
  const evIdx = typeof idx === "number" ? idx : (m ? m.events.indexOf(ev) : -1);
  const rt = evIdx >= 0 ? state.evRuntime[evIdx] : null;
  if (rt && rt.hidden) return false;
  const pg = getActivePage(ev);
  if (!pg) return false;
  if ((pg.trigger_byte & 7) === 4) return false; // Below Hero / passable step-on trigger
  const st = (rt && rt.spriteType) ? rt.spriteType : pg.sprite_type;
  if (!st || st === "none") return false;
  return st === "builtin_char" || st === "custom_char" || st === "map_object";
}

function findEventAt(m, tx, ty) {
  // Prefer visible/active events with interactive triggers at (tx, ty)
  let fallback = null;
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    const pos = getEventCoords(ev, idx);
    if (pos.x === tx && pos.y === ty) {
      const pg = getActivePage(ev);
      if (pg) {
        if ((pg.trigger_byte & 7) > 0 || (pg.commands && pg.commands.length > 0)) return ev;
        if (!fallback) fallback = ev;
      }
    }
  }
  return fallback;
}

// --- MAP LOADING, NEW GAME & INTRO EXECUTION ---
function startNewGame(skipPump) {
  const su = SYS.startup || { map_id: 1, x: 18, y: 2, facing: 2, initial_party_hero_ids: [1], initial_gold: 0 };
  state.switches = {};
  state.inventory = {};
  state.heroVisible = true;
  state.heroGfxOverride = {};
  state.gold = typeof su.initial_gold === "number" ? su.initial_gold : 0;
  state.stepCount = 0;
  state.tint = { r: 128, g: 128, b: 128 };
  state.flashUntil = 0;
  state.dialogueQueue = [];
  state.scriptStack = [];
  state.battle = null;
  state.shop = null;
  state.credits = null;
  state.waitUntil = 0;
  const heroIds = (su.initial_party_hero_ids && su.initial_party_hero_ids.length) ? su.initial_party_hero_ids : [1];
  state.party = heroIds.map(createHeroInstance);
  warpToMap(su.map_id, su.x, su.y, su.facing, true, skipPump);
}

function warpToMap(mapId, tx, ty, tdir, runIntro = true, skipPump = false) {
  const m = MAPS[String(mapId)];
  if (!m) return;
  state.screen = "map";
  state.mapId = mapId;
  state.scriptStack = [];
  state.dialogueQueue = [];
  state.waitUntil = 0;
  state.evRuntime = m.events.map(ev => ({
    x: ev.x, y: ev.y, facing: 2, gfxFile: null, spriteType: null, hidden: false
  }));

  if (typeof tx === "number" && typeof ty === "number") {
    state.x = Math.max(0, Math.min(m.width - 1, tx));
    state.y = Math.max(0, Math.min(m.height - 1, ty));
  } else {
    if (mapId === 1) { state.x = 18; state.y = 21; }
    else if (mapId === 2) { state.x = 59; state.y = 51; }
    else {
      const ev0 = m.events.find(e => e.x > 0 && e.x < m.width - 1 && e.y > 0 && e.y < m.height - 1);
      state.x = ev0 ? ev0.x : Math.floor(m.width / 2);
      state.y = ev0 ? Math.min(m.height - 2, ev0.y + 1) : Math.floor(m.height / 2);
    }
  }
  if (typeof tdir === "number" && tdir >= 0 && tdir <= 3) {
    state.facing = tdir;
  }

  if (typeof document !== "undefined") {
    const sel = document.getElementById("selWarpMap");
    if (sel) sel.value = String(mapId);
  }
  logMsg(`Entered Map ${mapId}: ${m.name} (${state.x}, ${state.y})`);
  if (state.audioEnabled && m.bgm_id > 0) playBgmTrack(m.bgm_id);

  if (runIntro) {
    const introPg = getFirstMatchingIntroPage(m);
    if (introPg && introPg.commands && introPg.commands.length > 0) {
      logMsg(`Map ${mapId} Intro Event Page ${introPg.page_index} running`);
      state.scriptStack.push({ cmds: introPg.commands, pc: 0, event: null, page: introPg, isIntro: true });
      if (!skipPump) pumpScript();
    }
  }
  updateSidebarUI();
}

function resetToTitle() {
  state.screen = "title";
  state.dialogueQueue = [];
  state.scriptStack = [];
  state.battle = null;
  state.shop = null;
  state.credits = null;
  state.waitUntil = 0;
  state.tint = { r: 128, g: 128, b: 128 };
}

function isTilePassable(m, tx, ty) {
  if (tx < 0 || ty < 0 || tx >= m.width || ty >= m.height) return false;
  if (state.noclip) return true;
  if (m.passable && m.passable[ty] && m.passable[ty][tx] === 0) return false;
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    const pos = getEventCoords(ev, idx);
    if (pos.x === tx && pos.y === ty && isBlockingEvent(ev, idx)) {
      return false;
    }
  }
  return true;
}

function isScriptBusy() {
  return state.scriptStack.length > 0 || state.dialogueQueue.length > 0 || state.screen !== "map";
}

function moveStep(dx, dy) {
  if (state.screen === "title") {
    startNewGame();
    return;
  }
  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    if (cur.choices) {
      if (dy < 0 || dx < 0) state.uiChoiceCursor = (state.uiChoiceCursor - 1 + cur.choices.length) % cur.choices.length;
      else if (dy > 0 || dx > 0) state.uiChoiceCursor = (state.uiChoiceCursor + 1) % cur.choices.length;
    } else {
      advanceDialogue(0);
    }
    return;
  }
  if (state.screen === "shop") return;
  if (state.screen !== "map" || state.scriptStack.length > 0) return;

  if (dy < 0) state.facing = 0;
  else if (dx > 0) state.facing = 1;
  else if (dy > 0) state.facing = 2;
  else if (dx < 0) state.facing = 3;

  state.animFrame = (state.animFrame + 1) % 3;
  const m = MAPS[String(state.mapId)];
  const nx = state.x + dx;
  const ny = state.y + dy;

  // Player touch event check on target tile (trigger_byte & 7 === 2)
  const touchEv = findEventAt(m, nx, ny);
  if (touchEv && !state.noclip) {
    const tpg = getActivePage(touchEv);
    if (tpg && (tpg.trigger_byte & 7) === 2 && (!isTilePassable(m, nx, ny) || isBlockingEvent(touchEv))) {
      updateSidebarUI();
      executeEvent(touchEv, "touch");
      return;
    }
  }

  if (isTilePassable(m, nx, ny)) {
    state.x = nx;
    state.y = ny;
    state.stepCount++;
    updateSidebarUI();

    const stepEv = findEventAt(m, nx, ny);
    if (stepEv) {
      const spg = getActivePage(stepEv);
      if (spg && ((spg.trigger_byte & 7) === 2 || (spg.trigger_byte & 7) === 4)) {
        executeEvent(stepEv, "step");
        return;
      }
    }

    if (state.encountersEnabled && state.mapId >= 3 && state.stepCount % 18 === 0) {
      const ez = m.encounter_zone;
      if (ez && ez.monster_ids && ez.monster_ids.length > 0) {
        const mid = ez.monster_ids[Math.floor(Math.random() * ez.monster_ids.length)];
        startBattleByIds([mid], ez.battle_bg_id || 2, false);
      }
    }
  }
}

function gameAction() {
  if (state.screen === "title") {
    startNewGame();
    return;
  }
  if (state.screen === "credits" || state.screen === "gameover") {
    resetToTitle();
    return;
  }
  if (state.screen === "save") {
    performSaveSlot();
    return;
  }
  if (state.screen === "battle" || state.screen === "shop") return;

  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    advanceDialogue(cur.choices ? state.uiChoiceCursor : 0);
    return;
  }
  if (state.scriptStack.length > 0) {
    // Allow Space/Enter to fast-finish active WAIT
    if (state.waitUntil > 0) {
      state.waitUntil = 0;
      pumpScript();
    }
    return;
  }

  const m = MAPS[String(state.mapId)];
  const [dx, dy] = PS1_DIRS[state.facing] || [0, 1];
  const tx = state.x + dx;
  const ty = state.y + dy;

  const checkTriggerable = (ev) => {
    if (!ev) return false;
    const pg = getActivePage(ev);
    if (!pg) return false;
    const trig = pg.trigger_byte & 7;
    return trig === 1 || trig === 2;
  };

  let ev = findEventAt(m, tx, ty);
  if (!checkTriggerable(ev)) ev = null;
  if (!ev) {
    const standing = findEventAt(m, state.x, state.y);
    if (checkTriggerable(standing)) ev = standing;
  }
  if (ev) {
    executeEvent(ev, "action");
  } else {
    logMsg(`Nothing to interact with at (${tx}, ${ty}).`);
  }
}

function executeEvent(ev, mode) {
  const pg = getActivePage(ev);
  if (!pg) return;
  logMsg(`Event #${ev.event_id} (${ev.x},${ev.y}) P${pg.page_index} [${mode}]`);
  if (!pg.commands || !pg.commands.length) return;
  state.scriptStack.push({ cmds: pg.commands, pc: 0, event: ev, page: pg, isIntro: false });
  pumpScript();
}

// --- ASYNC STACK-BASED SCRIPT VM ---
function pumpScript(opts) {
  const instantWait = opts && opts.instantWait;
  const m = MAPS[String(state.mapId)];
  let guard = 0;

  while (state.scriptStack.length > 0 && state.dialogueQueue.length === 0 && state.screen === "map") {
    if (state.waitUntil > 0) {
      if (instantWait || Date.now() >= state.waitUntil) {
        state.waitUntil = 0;
      } else {
        break;
      }
    }
    if (++guard > 2000) {
      logMsg("Script guard limit reached; pausing VM.");
      break;
    }

    const frame = state.scriptStack[state.scriptStack.length - 1];
    if (frame.pc >= frame.cmds.length) {
      state.scriptStack.pop();
      continue;
    }

    const cmd = frame.cmds[frame.pc++];
    const op = cmd.op;

    if (op === "END_BRANCH" || op === "ELSE_BRANCH" || op === "OP_0x00") {
      state.scriptStack.pop();
      continue;
    } else if (op === "MESSAGE") {
      state.dialogueQueue.push({ text: cmd.text || "", style: cmd.style || 0 });
      state.uiChoiceCursor = 0;
      break;
    } else if (op === "CHOICE_YES_NO") {
      state.uiChoiceCursor = 0;
      state.dialogueQueue.push({
        choices: ["Yes", "No"],
        isYesNo: true,
        branchIndices: cmd.branch_indices || [],
        frame,
      });
      break;
    } else if (op === "CHOICE" || op === "CHOICE_CONT" || op === "CHOICE_KEY") {
      const chList = (cmd.choices && cmd.choices.length) ? cmd.choices : ["Option 1", "Option 2"];
      state.uiChoiceCursor = 0;
      state.dialogueQueue.push({
        choices: chList,
        branchIndices: cmd.branch_indices || [],
        frame,
      });
      break;
    } else if (op === "RAND_BRANCH_2") {
      const b = cmd.branch_indices || [];
      const roll = Math.random() * 100;
      const tgt = roll < (cmd.chance || 50) ? b[0] : b[1];
      if (typeof tgt === "number") frame.pc = tgt;
    } else if (op === "RAND_BRANCH_3") {
      const b = cmd.branch_indices || [];
      const c1 = cmd.chance1 || 33;
      const c2 = cmd.chance2 || 33;
      const roll = Math.random() * 100;
      const tgt = roll < c1 ? b[0] : (roll < c1 + c2 ? b[1] : b[2]);
      if (typeof tgt === "number") frame.pc = tgt;
    } else if (op === "CALL_EVENT") {
      const targetEv = m ? m.events.find(e => e.event_id === cmd.event_id) : null;
      if (targetEv && targetEv.pages && targetEv.pages.length > 0) {
        const pnum = cmd.page_num || 1;
        let idx = targetEv.pages.length - pnum;
        if (idx < 0 || idx >= targetEv.pages.length) idx = 0;
        const targetPg = targetEv.pages[idx];
        if (targetPg && targetPg.commands && targetPg.commands.length) {
          state.scriptStack.push({ cmds: targetPg.commands, pc: 0, event: targetEv, page: targetPg, isIntro: false });
        }
      }
    } else if (op === "TELEPORT") {
      if (cmd.map_id > 0 && MAPS[String(cmd.map_id)]) {
        warpToMap(cmd.map_id, cmd.x, cmd.y, cmd.dir, true, instantWait);
        return;
      }
    } else if (op === "WAIT") {
      if (!instantWait && (cmd.frames || 0) > 0) {
        state.waitUntil = Date.now() + Math.min(1800, cmd.frames * 32);
        break;
      }
    } else if (op === "SET_SWITCH") {
      state.switches[cmd.switch_id] = (cmd.value !== undefined ? cmd.value > 0 : true);
      logMsg(`Switch[${cmd.switch_id}] = ON`);
    } else if (op === "CLEAR_SWITCH") {
      state.switches[cmd.switch_id] = false;
      logMsg(`Switch[${cmd.switch_id}] = OFF`);
    } else if (op === "CLEAR_SWITCH_RANGE") {
      for (let sid = cmd.start_id; sid <= cmd.end_id; sid++) state.switches[sid] = false;
      logMsg(`Switches[${cmd.start_id}..${cmd.end_id}] = OFF`);
    } else if (op === "GIVE_ITEM") {
      state.inventory[cmd.item_id] = (state.inventory[cmd.item_id] || 0) + 1;
      logMsg(`Got Stuff: ${cmd.item_name || ("#" + cmd.item_id)}`);
    } else if (op === "TAKE_ITEM") {
      const curQ = state.inventory[cmd.item_id] || 0;
      if (curQ > 0) state.inventory[cmd.item_id] = curQ - 1;
    } else if (op === "CHANGE_GOLD") {
      state.gold = Math.max(0, state.gold + (cmd.amount || 0));
    } else if (op === "CHANGE_HP") {
      state.party.forEach(p => { p.hp = Math.max(1, Math.min(p.maxHp, p.hp + (cmd.amount || 0))); });
    } else if (op === "CHANGE_MP") {
      state.party.forEach(p => { p.mp = Math.max(0, Math.min(p.maxMp, p.mp + (cmd.amount || 0))); });
    } else if (op === "GIVE_EXP") {
      state.party.forEach(p => { p.exp += (cmd.amount || 0); });
    } else if (op === "REVIVE_ALL" || op === "INN_RESTORE" || op === "CURE_STATUS") {
      state.party.forEach(p => { p.hp = p.maxHp; p.mp = p.maxMp; });
    } else if (op === "LEARN_MAGIC") {
      const h = state.party.find(p => p.id === cmd.hero_id) || state.party[0];
      if (h && !h.magics.includes(cmd.magic_id)) h.magics.push(cmd.magic_id);
    } else if (op === "FORGET_MAGIC") {
      const h = state.party.find(p => p.id === cmd.hero_id) || state.party[0];
      if (h) h.magics = h.magics.filter(id => id !== cmd.magic_id);
    } else if (op === "ADD_PARTY") {
      if (!state.party.some(p => p.id === cmd.hero_id)) {
        state.party.push(createHeroInstance(cmd.hero_id));
      }
    } else if (op === "REMOVE_PARTY") {
      if (state.party.length > 1) state.party = state.party.filter(p => p.id !== cmd.hero_id);
    } else if (op === "SET_PARTY") {
      const ids = (cmd.hero_ids || []).filter(id => id > 0);
      if (ids.length) state.party = ids.map(createHeroInstance);
    } else if (op === "SET_LEADER") {
      const idx = state.party.findIndex(p => p.id === cmd.hero_id);
      if (idx > 0) {
        const [picked] = state.party.splice(idx, 1);
        state.party.unshift(picked);
      }
    } else if (op === "SET_HERO_GFX") {
      const sp = SYS.heroes.find(h => h.sprite_id === cmd.sprite_id);
      if (sp) state.heroGfxOverride[cmd.hero_id] = sp.sprite_file;
      if (typeof cmd.facing === "number" && cmd.facing <= 3) state.facing = cmd.facing;
    } else if (op === "HIDE_HERO") {
      state.heroVisible = false;
    } else if (op === "SHOW_HERO") {
      state.heroVisible = true;
    } else if (op === "TOGGLE_HERO") {
      state.heroVisible = !state.heroVisible;
    } else if (op === "SET_HERO_FACING") {
      if (typeof cmd.facing === "number" && cmd.facing <= 3) state.facing = cmd.facing;
    } else if (op === "STEP_HERO") {
      const [dx, dy] = PS1_DIRS[cmd.dir] || [0, 0];
      const steps = cmd.steps || 1;
      if (m) {
        state.x = Math.max(0, Math.min(m.width - 1, state.x + dx * steps));
        state.y = Math.max(0, Math.min(m.height - 1, state.y + dy * steps));
      }
      state.facing = cmd.dir;
    } else if (op === "MOVE_PARTY_TO") {
      if (m) {
        state.x = Math.max(0, Math.min(m.width - 1, cmd.x));
        state.y = Math.max(0, Math.min(m.height - 1, cmd.y));
      }
    } else if (op === "MOVE_SELF") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        const [dx, dy] = PS1_DIRS[cmd.dir] || [0, 0];
        if (rt) {
          rt.x += dx * (cmd.steps || 1);
          rt.y += dy * (cmd.steps || 1);
          rt.facing = cmd.dir;
        }
      }
    } else if (op === "MOVE_EVENT_TO") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) { rt.x = cmd.x; rt.y = cmd.y; }
      }
    } else if (op === "SET_EVENT_GFX") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) {
          rt.gfxFile = cmd.sprite_file || null;
          rt.spriteType = cmd.sprite_type || "none";
          if (typeof cmd.facing === "number") rt.facing = cmd.facing;
        }
      }
    } else if (op === "SET_SCREEN_TINT" || op === "FADE_SCREEN_TINT") {
      state.tint = { r: cmd.r ?? 128, g: cmd.g ?? 128, b: cmd.b ?? 128 };
    } else if (op === "FADE_OUT") {
      state.tint = { r: 0, g: 0, b: 0 };
    } else if (op === "RESTORE_SCREEN") {
      state.tint = { r: 128, g: 128, b: 128 };
    } else if (op === "SCREEN_FLASH" || op === "FLASH_BRIEF") {
      state.flashColor = (cmd.color === 2 || op === "FLASH_BRIEF") ? "#ffffff" : "#ff6644";
      state.flashUntil = Date.now() + 180;
    } else if (op === "PLAY_BGM") {
      if (state.audioEnabled) {
        if (cmd.bgm_id > 0) playBgmTrack(cmd.bgm_id);
        else if (state.bgmTimer) clearInterval(state.bgmTimer);
      }
    } else if (op === "PLAY_SFX" || op === "SFX_TRIGGER") {
      playSfxBeep(420 + ((cmd.sfx_id || 1) % 16) * 35, 0.08);
    } else if (op === "PLAY_ME") {
      playSfxBeep(660, 0.16);
    } else if (op === "BATTLE" || op === "BOSS_BATTLE") {
      const mids = (cmd.monster_ids && cmd.monster_ids.length) ? cmd.monster_ids : [1];
      startBattleByIds(mids, cmd.bg_id || 1, !!cmd.no_flee);
      break;
    } else if (op === "SHOP" || op === "EQUIP_SHOP") {
      state.screen = "shop";
      state.shop = { itemIds: cmd.item_ids || [], isEquip: op === "EQUIP_SHOP", cursor: 0 };
      break;
    } else if (op === "OPEN_SAVE_MENU") {
      state.screen = "save";
      break;
    } else if (op === "PLAY_CREDITS") {
      state.screen = "credits";
      state.credits = { scrollY: 420 };
      break;
    } else if (op === "GAME_OVER") {
      state.screen = "gameover";
      break;
    }
  }
  updateSidebarUI();
}

function advanceDialogue(choiceIdx, opts) {
  if (state.dialogueQueue.length === 0) return;
  const cur = state.dialogueQueue.shift();
  playSfxBeep(660, 0.04);

  if (cur.choices && cur.frame) {
    const idx = typeof choiceIdx === "number" ? choiceIdx : state.uiChoiceCursor;
    const b = cur.branchIndices || [];
    if (typeof b[idx] === "number") {
      cur.frame.pc = b[idx];
    }
  }
  pumpScript(opts);
}

// --- SAVE & SHOP ---
function performSaveSlot() {
  try {
    const payload = {
      mapId: state.mapId, x: state.x, y: state.y, facing: state.facing,
      heroVisible: state.heroVisible, gold: state.gold,
      switches: state.switches, inventory: state.inventory, party: state.party, tint: state.tint,
    };
    if (typeof localStorage !== "undefined") {
      localStorage.setItem("shinbun_warrior_save_0", JSON.stringify(payload));
    }
    logMsg(`Saved game at Map ${state.mapId} (${state.x}, ${state.y})!`);
  } catch (err) {}
  state.screen = "map";
  pumpScript();
}

function loadSaveSlot() {
  try {
    const raw = typeof localStorage !== "undefined" ? localStorage.getItem("shinbun_warrior_save_0") : null;
    if (!raw) return false;
    const s = JSON.parse(raw);
    state.switches = s.switches || {};
    state.inventory = s.inventory || {};
    state.party = s.party && s.party.length ? s.party : [createHeroInstance(1)];
    state.gold = s.gold || 0;
    state.heroVisible = s.heroVisible !== false;
    state.tint = s.tint || { r: 128, g: 128, b: 128 };
    warpToMap(s.mapId || 1, s.x || 18, s.y || 21, s.facing ?? 2, false);
    logMsg("Loaded saved game!");
    return true;
  } catch (err) { return false; }
}

function buyShopItem(itemId) {
  const it = SYS.items.find(x => x.id === itemId);
  if (!it) return;
  if (state.gold < it.price) {
    logMsg(`Need ${it.price} Change for ${it.name}!`);
    playSfxBeep(200, 0.08);
    return;
  }
  state.gold -= it.price;
  state.inventory[itemId] = (state.inventory[itemId] || 0) + 1;
  playSfxBeep(740, 0.07);
  logMsg(`Bought ${it.name} (-${it.price} Change)`);
  updateSidebarUI();
}

function closeShop() {
  state.screen = "map";
  state.shop = null;
  pumpScript();
}

// --- TURN-BASED BATTLE ENGINE ---
function startBattleByIds(monsterIds, bgId, noFlee) {
  const mons = (monsterIds || [1]).map(mid => {
    const mon = SYS.monsters.find(m => m.id === mid) || SYS.monsters[0];
    return { mon, hp: mon.hp, maxHp: mon.hp };
  });
  state.screen = "battle";
  state.battle = {
    enemies: mons,
    targetIdx: 0,
    bgId: bgId || 1,
    noFlee: !!noFlee,
    log: [`${mons.map(e => e.mon.name).join(", ")} block your path!`],
    victory: false,
  };
  playSfxBeep(220, 0.16);
  logMsg(`Battle started vs ${mons.map(e => e.mon.name).join(", ")}`);
}

function battleAction(kind) {
  const b = state.battle;
  if (!b) return;
  if (b.victory) {
    state.screen = "map";
    state.battle = null;
    pumpScript();
    return;
  }
  if (kind === "flee") {
    if (b.noFlee) {
      b.log.push("Can't flee from this fight!");
      return;
    }
    logMsg("Fled from battle.");
    state.screen = "map";
    state.battle = null;
    pumpScript();
    return;
  }

  let alive = b.enemies.filter(e => e.hp > 0);
  if (!alive.length) { b.victory = true; return; }
  const tgt = alive[0];
  const leader = state.party[0];

  if (kind === "attack") {
    let totalDmg = 0;
    state.party.forEach(p => {
      totalDmg += Math.max(4, Math.floor(p.str * 1.6 - tgt.mon.def * 0.35 + Math.random() * 8));
    });
    tgt.hp = Math.max(0, tgt.hp - totalDmg);
    b.log.push(`Party strikes ${tgt.mon.name} for ${totalDmg} damage!`);
    playSfxBeep(520, 0.08);
  } else if (kind === "juke") {
    const dmg = Math.max(18, Math.floor(leader.str * 2.4 + 20));
    tgt.hp = Math.max(0, tgt.hp - dmg);
    b.log.push(`${leader.name} uses Juke! ${dmg} damage to ${tgt.mon.name}!`);
    playSfxBeep(780, 0.12);
  } else if (kind === "heal") {
    state.party.forEach(p => { p.hp = p.maxHp; });
    b.log.push("Party drinks Smurf Urine / Coffee! HP restored!");
    playSfxBeep(880, 0.10);
  }

  alive = b.enemies.filter(e => e.hp > 0);
  if (!alive.length) {
    b.victory = true;
    let totalExp = 0, totalGold = 0;
    b.enemies.forEach(e => {
      totalExp += e.mon.exp;
      totalGold += e.mon.gold;
      if (e.mon.drop_item_id > 0) {
        state.inventory[e.mon.drop_item_id] = (state.inventory[e.mon.drop_item_id] || 0) + 1;
      }
    });
    state.gold += totalGold;
    state.party.forEach(p => { p.exp += totalExp; });
    b.log.push(`Victory! +${totalExp} EXP & +${totalGold} Change!`);
    updateSidebarUI();
    return;
  }

  const attacker = alive[Math.floor(Math.random() * alive.length)];
  const pTarget = state.party[Math.floor(Math.random() * state.party.length)];
  const mdmg = Math.max(1, Math.floor(attacker.mon.atk * 0.6 - pTarget.def * 0.3 + Math.random() * 5));
  pTarget.hp = Math.max(1, pTarget.hp - mdmg);
  b.log.push(`${attacker.mon.name} hits ${pTarget.name} for ${mdmg}!`);
  while (b.log.length > 4) b.log.shift();
  updateSidebarUI();
}

// --- CANVAS RENDERER ---
const canvas = typeof document !== "undefined" ? document.getElementById("gameCanvas") : null;
const ctx = canvas ? canvas.getContext("2d") : null;

function drawTileFromAtlas(targetCtx, atlasImg, tid, dx, dy) {
  if (!atlasImg || !atlasImg.complete || tid < 0) return;
  const sx = (tid % 10) * 24;
  const sy = Math.floor(tid / 10) * 24;
  if (sy + 24 <= atlasImg.height) {
    targetCtx.drawImage(atlasImg, sx, sy, 24, 24, dx, dy, 24, 24);
  }
}

function drawCharSprite(targetCtx, simg, fcol, facing, px, py) {
  if (!simg || !simg.complete) return;
  // 72x96 sheet: Row 0=Down, Row 1=Left, Row 2=Up; Right flips Row 1
  if (facing === 1) {
    targetCtx.save();
    targetCtx.translate(px + 24, py);
    targetCtx.scale(-1, 1);
    targetCtx.drawImage(simg, (fcol % 3) * 24, 32, 24, 32, 0, 0, 24, 32);
    targetCtx.restore();
  } else {
    const frow = facing === 0 ? 2 : (facing === 3 ? 1 : 0);
    targetCtx.drawImage(simg, (fcol % 3) * 24, frow * 32, 24, 32, px, py, 24, 32);
  }
}

function drawMapCellLayers(targetCtx, m, mx, my, dx, dy, atlas, gl2Atlas, subAtlas) {
  if (subAtlas && m.sub_mode === 1 && m.sub_tile_map) {
    const stid = m.sub_tile_map[(mx % 13) + (my % 10) * 13];
    drawTileFromAtlas(targetCtx, subAtlas, stid, dx, dy);
  }
  const tid1 = m.layer1[my][mx];
  if (m.sub_mode !== 1 || tid1 !== 0) {
    drawTileFromAtlas(targetCtx, atlas, tid1, dx, dy);
  }
  const tid2 = m.layer2[my][mx];
  if (tid2 >= 0) {
    drawTileFromAtlas(targetCtx, tid2 < 200 ? gl2Atlas : atlas, tid2, dx, dy);
  }
}

function wrapText(str, maxChars) {
  const out = [];
  for (const rawLine of String(str || "").split("\n")) {
    if (rawLine.length <= maxChars) { out.push(rawLine); continue; }
    let cur = rawLine;
    while (cur.length > maxChars) {
      let sp = cur.lastIndexOf(" ", maxChars);
      if (sp <= 0) sp = maxChars;
      out.push(cur.slice(0, sp));
      cur = cur.slice(sp).trimStart();
    }
    if (cur.length) out.push(cur);
  }
  return out;
}

function renderGameFrame() {
  if (!ctx) return;

  // Pump active WAIT timers cleanly during animation loop
  if (state.screen === "map" && state.waitUntil > 0 && Date.now() >= state.waitUntil) {
    pumpScript();
  }

  ctx.fillStyle = "#000";
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  if (state.screen === "title") {
    const timg = getImg(IMGS.title);
    if (timg && timg.complete) ctx.drawImage(timg, 0, 0, canvas.width, canvas.height);
    ctx.fillStyle = "rgba(0, 0, 0, 0.72)";
    ctx.fillRect(100, 268, 376, 132);
    ctx.strokeStyle = "#e05252";
    ctx.lineWidth = 2;
    ctx.strokeRect(100, 268, 376, 132);

    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 18px monospace";
    ctx.textAlign = "center";
    ctx.fillText("- W A R R I O R -", canvas.width / 2, 296);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "13px monospace";
    ctx.fillText("KEEN FINE Edition • molasses prod.", canvas.width / 2, 318);
    ctx.fillStyle = "#54c6f0";
    ctx.fillText("[ Press ENTER / SPACE or Click to Start ]", canvas.width / 2, 348);
    ctx.fillStyle = "#9aa4b8";
    ctx.font = "11px monospace";
    ctx.fillText("Colby Shenkle • James Coburn • Matt Olsen", canvas.width / 2, 378);
    ctx.textAlign = "left";
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "credits") {
    ctx.fillStyle = "#05060a";
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    const lines = [
      "- W A R R I O R -",
      "KEEN FINE EDITION",
      "",
      "A molasses prod. Game",
      "",
      "Game Concept: Colby Shenkle",
      "Programming & Events: James Coburn",
      "Special Thanks: Matt Olsen",
      "",
      "Recovered via Project Shinbun",
      "",
      "[ Press ENTER / Click to Return to Title ]"
    ];
    ctx.textAlign = "center";
    lines.forEach((ln, idx) => {
      ctx.fillStyle = idx === 0 ? "#f0c654" : (idx === lines.length - 1 ? "#54c6f0" : "#e8ecf4");
      ctx.font = idx < 2 ? "bold 18px monospace" : "14px monospace";
      ctx.fillText(ln, canvas.width / 2, 70 + idx * 26);
    });
    ctx.textAlign = "left";
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "gameover") {
    ctx.fillStyle = "#180406";
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.textAlign = "center";
    ctx.fillStyle = "#e05252";
    ctx.font = "bold 28px monospace";
    ctx.fillText("GAME OVER", canvas.width / 2, 180);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "13px monospace";
    ctx.fillText("[ Press ENTER / Click to Return to Title ]", canvas.width / 2, 230);
    ctx.textAlign = "left";
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "battle" && state.battle) {
    const b = state.battle;
    const bgName = `background_${String(b.bgId).padStart(2, "0")}.png`;
    const bgImg = getImg((IMGS.backgrounds && IMGS.backgrounds[bgName]) || (b.enemies[0].mon.is_custom ? IMGS.battle_bg_6 : IMGS.battle_bg_1));
    if (bgImg && bgImg.complete) ctx.drawImage(bgImg, 0, 0, canvas.width, 280);

    const alive = b.enemies.filter(e => e.hp > 0);
    const drawList = alive.length ? alive : [b.enemies[0]];
    const slotW = canvas.width / drawList.length;
    drawList.forEach((en, idx) => {
      const mImg = getImg(IMGS.monsters[en.mon.sprite_file]);
      if (mImg && mImg.complete) {
        const mw = Math.min(slotW - 12, mImg.width * 1.4);
        const mh = mImg.height * (mw / mImg.width);
        ctx.drawImage(mImg, slotW * idx + (slotW - mw) / 2, 145 - mh / 2, mw, mh);
      }
    });

    ctx.fillStyle = "#101420";
    ctx.fillRect(0, 280, canvas.width, 136);
    ctx.strokeStyle = "#54c6f0";
    ctx.lineWidth = 2;
    ctx.strokeRect(2, 282, canvas.width - 4, 132);

    const leadEn = alive[0] || b.enemies[0];
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 14px monospace";
    ctx.fillText(`${leadEn.mon.name} (${alive.length} left • HP: ${leadEn.hp}/${leadEn.maxHp})`, 16, 304);

    ctx.fillStyle = "#e8ecf4";
    ctx.font = "12px monospace";
    b.log.forEach((ln, idx) => ctx.fillText(ln, 16, 326 + idx * 16));

    const btns = b.victory
      ? [["Continue (Space/Click)", "done"]]
      : [["1. Attack", "attack"], ["2. Juke (Skill)", "juke"], ["3. Heal", "heal"], ["4. Flee", "flee"]];
    btns.forEach(([label, act], idx) => {
      const bx = 16 + idx * 136;
      const by = 384;
      ctx.fillStyle = "#233252";
      ctx.fillRect(bx, by, 128, 24);
      ctx.strokeStyle = "#7aa2f7";
      ctx.strokeRect(bx, by, 128, 24);
      ctx.fillStyle = "#fff";
      ctx.font = "bold 11px monospace";
      ctx.fillText(label, bx + 10, by + 16);
    });

    requestAnimationFrame(renderGameFrame);
    return;
  }

  // Render Map (24x17 viewport at 24px/tile)
  const m = MAPS[String(state.mapId)];
  if (m) {
    const atlas = getImg(IMGS.tilesets[m.tileset_atlas]);
    const gl2Atlas = getImg(IMGS.tilesets[SYS.global_l2_atlas || "tileset_global_l2.png"]);
    const subAtlas = m.sub_tileset_file ? getImg(IMGS.tilesets[m.sub_tileset_file]) : null;
    const viewCols = 24;
    const viewRows = 17;
    const camX = Math.max(0, Math.min(m.width - viewCols, state.x - Math.floor(viewCols / 2)));
    const camY = Math.max(0, Math.min(m.height - viewRows, state.y - Math.floor(viewRows / 2)));

    for (let ry = 0; ry < viewRows; ry++) {
      const my = camY + ry;
      if (my >= m.height) continue;
      for (let rx = 0; rx < viewCols; rx++) {
        const mx = camX + rx;
        if (mx >= m.width) continue;
        drawMapCellLayers(ctx, m, mx, my, rx * 24, ry * 24, atlas, gl2Atlas, subAtlas);
      }
    }

    // Active events
    for (let idx = 0; idx < m.events.length; idx++) {
      const ev = m.events[idx];
      const rt = state.evRuntime[idx];
      if (rt && rt.hidden) continue;
      const ex = rt ? rt.x : ev.x;
      const ey = rt ? rt.y : ev.y;
      if (ex < camX - 2 || ex >= camX + viewCols + 2 || ey < camY - 2 || ey >= camY + viewRows + 2) continue;
      const pg = getActivePage(ev);
      if (!pg) continue;
      const stype = (rt && rt.spriteType) ? rt.spriteType : pg.sprite_type;
      const sfile = (rt && rt.gfxFile !== null && rt.spriteType !== null) ? rt.gfxFile : pg.sprite_file;
      if (!sfile || stype === "none") continue;
      const simg = getImg(IMGS.sprites[sfile]);
      if (!simg || !simg.complete) continue;
      const sxScreen = (ex - camX) * 24;
      const syScreen = (ey - camY) * 24;
      if (stype === "builtin_char" || stype === "custom_char") {
        drawCharSprite(ctx, simg, 1, rt ? rt.facing : 2, sxScreen, syScreen - 8);
      } else {
        ctx.drawImage(simg, sxScreen, syScreen - (simg.height - 24));
      }
    }

    // Hero sprite (only if heroVisible)
    const leader = state.party[0];
    if (leader && state.heroVisible) {
      const gfxName = state.heroGfxOverride[leader.id] || leader.sprite_file;
      const pimg = getImg(IMGS.sprites[gfxName]);
      const pxScreen = (state.x - camX) * 24;
      const pyScreen = (state.y - camY) * 24 - 8;
      drawCharSprite(ctx, pimg, state.animFrame % 3, state.facing, pxScreen, pyScreen);
    }

    // Screen Tint overlay (128,128,128 = neutral; 0,0,0 = full blackout; other = multiply tint)
    const t = state.tint;
    if (t.r === 0 && t.g === 0 && t.b === 0) {
      ctx.fillStyle = "#000000";
      ctx.fillRect(0, 0, canvas.width, 408);
    } else if (t.r !== 128 || t.g !== 128 || t.b !== 128) {
      ctx.save();
      ctx.globalCompositeOperation = "multiply";
      ctx.fillStyle = `rgb(${Math.min(255, t.r * 2)}, ${Math.min(255, t.g * 2)}, ${Math.min(255, t.b * 2)})`;
      ctx.fillRect(0, 0, canvas.width, 408);
      ctx.restore();
    }

    // Flash overlay
    if (state.flashUntil > Date.now()) {
      ctx.fillStyle = "rgba(255, 255, 255, 0.7)";
      ctx.fillRect(0, 0, canvas.width, 408);
    }

    // HUD Map banner (hide when blackout title card active)
    if (!(t.r === 0 && t.g === 0 && t.b === 0)) {
      ctx.fillStyle = "rgba(12, 16, 24, 0.82)";
      ctx.fillRect(8, 8, 250, 24);
      ctx.strokeStyle = "#3b4664";
      ctx.lineWidth = 1;
      ctx.strokeRect(8, 8, 250, 24);
      ctx.fillStyle = "#f0c654";
      ctx.font = "bold 12px monospace";
      ctx.fillText(`${m.name} (${state.x},${state.y})`, 16, 24);
    }
  }

  // Shop / Save modal overlays
  if (state.screen === "shop" && state.shop) {
    ctx.fillStyle = "rgba(10, 14, 26, 0.96)";
    ctx.fillRect(48, 36, canvas.width - 96, 336);
    ctx.strokeStyle = "#f0c654";
    ctx.lineWidth = 2;
    ctx.strokeRect(48, 36, canvas.width - 96, 336);
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 14px monospace";
    ctx.fillText(`SHOP (Change: ${state.gold}) — Click item to buy, or Exit:`, 68, 62);
    state.shop.itemIds.slice(0, 8).forEach((iid, idx) => {
      const it = SYS.items.find(x => x.id === iid);
      const ry = 80 + idx * 30;
      ctx.fillStyle = "#233252";
      ctx.fillRect(68, ry, canvas.width - 136, 24);
      ctx.strokeStyle = "#54c6f0";
      ctx.lineWidth = 1;
      ctx.strokeRect(68, ry, canvas.width - 136, 24);
      ctx.fillStyle = "#fff";
      ctx.font = "12px monospace";
      ctx.fillText(`${idx + 1}. ${it ? it.name : ("Item #" + iid)} — ${it ? it.price : 0} Change`, 78, ry + 16);
    });
    ctx.fillStyle = "#6b2424";
    ctx.fillRect(68, 332, 140, 26);
    ctx.strokeStyle = "#e05252";
    ctx.strokeRect(68, 332, 140, 26);
    ctx.fillStyle = "#fff";
    ctx.fillText("Exit Shop (Esc)", 82, 349);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "save") {
    ctx.fillStyle = "rgba(10, 14, 26, 0.95)";
    ctx.fillRect(100, 120, canvas.width - 200, 160);
    ctx.strokeStyle = "#54c6f0";
    ctx.lineWidth = 2;
    ctx.strokeRect(100, 120, canvas.width - 200, 160);
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 15px monospace";
    ctx.fillText("SAVE PROGRESS TO BROWSER", 130, 155);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "12px monospace";
    ctx.fillText(`Map ${state.mapId} (${state.x}, ${state.y}) • Change: ${state.gold}`, 130, 185);
    ctx.fillStyle = "#2b4c7e";
    ctx.fillRect(130, 220, 140, 28);
    ctx.strokeRect(130, 220, 140, 28);
    ctx.fillStyle = "#fff";
    ctx.fillText("Confirm Save", 150, 238);
    ctx.fillStyle = "#384158";
    ctx.fillRect(290, 220, 140, 28);
    ctx.strokeRect(290, 220, 140, 28);
    ctx.fillStyle = "#fff";
    ctx.fillText("Cancel (Esc)", 315, 238);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  // Dialogue / Choice overlay
  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    const isCenterTitle = cur.style === 4 && state.tint.r === 0 && state.tint.g === 0 && state.tint.b === 0;
    const boxY = isCenterTitle ? 140 : 244;
    const boxH = isCenterTitle ? 120 : 158;
    ctx.fillStyle = isCenterTitle ? "rgba(0, 0, 0, 0.95)" : "rgba(10, 14, 26, 0.94)";
    ctx.fillRect(18, boxY, canvas.width - 36, boxH);
    ctx.strokeStyle = isCenterTitle ? "#555" : "#d0d8e8";
    ctx.lineWidth = 2;
    ctx.strokeRect(18, boxY, canvas.width - 36, boxH);

    ctx.fillStyle = "#fff";
    ctx.font = "13px monospace";
    if (typeof cur.text === "string") {
      const lines = wrapText(cur.text, 58);
      lines.slice(0, 6).forEach((ln, idx) => ctx.fillText(ln, 32, boxY + 26 + idx * 19));
      ctx.fillStyle = "#54c6f0";
      ctx.font = "11px monospace";
      ctx.fillText("[Press SPACE / ENTER or Click ▼]", 32, boxY + boxH - 12);
    } else if (cur.choices) {
      ctx.fillStyle = "#f0c654";
      ctx.fillText("Select an option:", 32, boxY + 24);
      cur.choices.forEach((ch, idx) => {
        const cy = boxY + 36 + idx * 24;
        const selected = idx === state.uiChoiceCursor;
        ctx.fillStyle = selected ? "#355388" : "#233252";
        ctx.fillRect(32, cy, 280, 20);
        ctx.strokeStyle = selected ? "#f0c654" : "#54c6f0";
        ctx.lineWidth = selected ? 2 : 1;
        ctx.strokeRect(32, cy, 280, 20);
        ctx.fillStyle = "#fff";
        ctx.fillText(`${selected ? "▶ " : "  "}${idx + 1}. ${ch}`, 40, cy + 14);
      });
    }
  }

  requestAnimationFrame(renderGameFrame);
}

if (canvas) {
  canvas.addEventListener("click", (e) => {
    const rect = canvas.getBoundingClientRect();
    const cx = (e.clientX - rect.left) * (canvas.width / rect.width);
    const cy = (e.clientY - rect.top) * (canvas.height / rect.height);

    if (state.screen === "title") { startNewGame(); return; }
    if (state.screen === "credits" || state.screen === "gameover") { resetToTitle(); return; }
    if (state.screen === "save") {
      if (cx >= 130 && cx <= 270 && cy >= 220 && cy <= 248) performSaveSlot();
      else if (cx >= 290 && cx <= 430 && cy >= 220 && cy <= 248) { state.screen = "map"; pumpScript(); }
      return;
    }
    if (state.screen === "shop" && state.shop) {
      if (cy >= 332 && cy <= 358 && cx >= 68 && cx <= 208) { closeShop(); return; }
      const idx = Math.floor((cy - 80) / 30);
      if (idx >= 0 && idx < state.shop.itemIds.length && idx < 8) {
        buyShopItem(state.shop.itemIds[idx]);
      }
      return;
    }
    if (state.screen === "battle" && state.battle) {
      if (state.battle.victory) { battleAction("done"); return; }
      if (cy >= 375) {
        const idx = Math.floor((cx - 16) / 136);
        const acts = ["attack", "juke", "heal", "flee"];
        if (acts[idx]) battleAction(acts[idx]);
      }
      return;
    }
    if (state.dialogueQueue.length > 0) {
      const cur = state.dialogueQueue[0];
      if (cur.choices) {
        const idx = Math.floor((cy - 280) / 24);
        if (idx >= 0 && idx < cur.choices.length) { advanceDialogue(idx); return; }
      }
      advanceDialogue(cur.choices ? state.uiChoiceCursor : 0);
      return;
    }
    const dx = cx - canvas.width / 2;
    const dy = cy - canvas.height / 2;
    if (Math.abs(dx) < 36 && Math.abs(dy) < 36) gameAction();
    else if (Math.abs(dx) > Math.abs(dy)) moveStep(dx > 0 ? 1 : -1, 0);
    else moveStep(0, dy > 0 ? 1 : -1);
  });
}

if (typeof window !== "undefined") {
  window.addEventListener("keydown", (e) => {
    if (document.activeElement && document.activeElement.tagName === "INPUT") return;
    if (state.screen === "shop" && state.shop) {
      if (e.key === "Escape") { closeShop(); e.preventDefault(); }
      else if (/^[1-8]$/.test(e.key)) {
        const iid = state.shop.itemIds[parseInt(e.key) - 1];
        if (iid) buyShopItem(iid);
      }
      return;
    }
    if (state.screen === "save") {
      if (e.key === "Enter" || e.key === " ") { performSaveSlot(); e.preventDefault(); }
      else if (e.key === "Escape") { state.screen = "map"; pumpScript(); e.preventDefault(); }
      return;
    }
    if (state.screen === "battle" && state.battle) {
      if (e.key === "1" || e.key === "Enter" || e.key === " ") { battleAction(state.battle.victory ? "done" : "attack"); e.preventDefault(); }
      else if (e.key === "2") { battleAction("juke"); e.preventDefault(); }
      else if (e.key === "3") { battleAction("heal"); e.preventDefault(); }
      else if (e.key === "4" || e.key === "Escape") { battleAction("flee"); e.preventDefault(); }
      return;
    }
    if (state.dialogueQueue.length > 0 && state.dialogueQueue[0].choices && /^[1-9]$/.test(e.key)) {
      const idx = parseInt(e.key) - 1;
      if (idx < state.dialogueQueue[0].choices.length) {
        advanceDialogue(idx);
        e.preventDefault();
        return;
      }
    }
    if (e.key === "ArrowUp" || e.key === "w" || e.key === "W") { moveStep(0, -1); e.preventDefault(); }
    else if (e.key === "ArrowDown" || e.key === "s" || e.key === "S") { moveStep(0, 1); e.preventDefault(); }
    else if (e.key === "ArrowLeft" || e.key === "a" || e.key === "A") { moveStep(-1, 0); e.preventDefault(); }
    else if (e.key === "ArrowRight" || e.key === "d" || e.key === "D") { moveStep(1, 0); e.preventDefault(); }
    else if (e.key === " " || e.key === "Enter" || e.key === "z" || e.key === "Z") { gameAction(); e.preventDefault(); }
  });
}

function updateSidebarUI() {
  if (typeof document === "undefined") return;
  const lblGold = document.getElementById("lblGold");
  if (!lblGold) return;
  lblGold.textContent = state.gold;
  document.getElementById("lblCoords").textContent = `(${state.x}, ${state.y})`;
  const swOn = Object.values(state.switches).filter(Boolean).length;
  document.getElementById("lblSwitchCount").textContent = `${swOn} Switches ON`;

  const pCont = document.getElementById("partyContainer");
  pCont.innerHTML = state.party.map(p => `
    <div class="party-row">
      <div style="flex:1;">
        <strong>${p.name}</strong> <span style="color:var(--text-dim);">Lv.${p.level} ${p.class_name}</span>
      </div>
      <span class="stat-pill">HP ${p.hp}/${p.maxHp}</span>
      <span class="stat-pill">MP ${p.mp}/${p.maxMp}</span>
    </div>
  `).join("");

  const invCont = document.getElementById("invContainer");
  const itemEntries = Object.entries(state.inventory).filter(([k, v]) => v > 0);
  if (!itemEntries.length) {
    invCont.textContent = "No items.";
  } else {
    invCont.innerHTML = itemEntries.map(([id, qty]) => {
      const it = SYS.items.find(x => x.id === parseInt(id));
      const name = it ? it.name : `Item #${id}`;
      return `<div style="display:flex; justify-content:space-between; padding:2px 0;"><span>${name}</span><span>x${qty}</span></div>`;
    }).join("");
  }
}

function recruitAllHeroes() {
  state.party = SYS.heroes.map(h => createHeroInstance(h.id));
  logMsg("Recruited all 7 NSK Heroes!");
  updateSidebarUI();
}

function giveKeyQuestItems() {
  [0x19, 0x1A, 0x1B, 0x1C, 0x21, 1, 2].forEach(id => { state.inventory[id] = 1; });
  logMsg("Added Jim's janitor weapons & Key Items to Stuff!");
  updateSidebarUI();
}

// --- WEBAUDIO SEQUENCER ---
let audioCtx = null;
function initAudio() {
  if (!audioCtx && typeof window !== "undefined") {
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
  }
}

function playSfxBeep(freq, dur) {
  if (!state.audioEnabled || typeof window === "undefined") return;
  initAudio();
  if (!audioCtx) return;
  const osc = audioCtx.createOscillator();
  const gain = audioCtx.createGain();
  osc.type = "square";
  osc.frequency.value = freq;
  gain.gain.setValueAtTime(0.05, audioCtx.currentTime);
  gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + dur);
  osc.connect(gain);
  gain.connect(audioCtx.destination);
  osc.start();
  osc.stop(audioCtx.currentTime + dur);
}

function toggleAudio() {
  initAudio();
  state.audioEnabled = !state.audioEnabled;
  const btn = document.getElementById("btnAudio");
  if (state.audioEnabled) {
    btn.textContent = "BGM: ON";
    const m = MAPS[String(state.mapId)];
    playBgmTrack((m && m.bgm_id > 0) ? m.bgm_id : 4);
  } else {
    btn.textContent = "BGM: OFF";
    if (state.bgmTimer) clearInterval(state.bgmTimer);
  }
}

function playBgmTrack(bgmId) {
  if (state.bgmTimer) clearInterval(state.bgmTimer);
  if (!state.audioEnabled) return;
  const track = BGM_DATA[String(bgmId)] || BGM_DATA["4"];
  if (!track || !track.notes || !track.notes.length) return;
  let idx = 0;
  state.bgmTimer = setInterval(() => {
    if (!state.audioEnabled) return;
    const n = track.notes[idx % track.notes.length];
    idx++;
    const freq = 440 * Math.pow(2, (n[2] - 69) / 12);
    playSfxBeep(freq, 0.11);
  }, 160);
}

// --- TAB 2: MAP & EVENT INSPECTOR ---
function initInspector() {
  const listEl = document.getElementById("inspectorMapList");
  listEl.innerHTML = SYS.map_directory.map(m => `
    <div class="list-item ${m.map_id === state.inspMapId ? 'active' : ''}" id="inspMapItem-${m.map_id}" onclick="selectInspectorMap(${m.map_id})">
      <span><strong>#${String(m.map_id).padStart(2,'0')}</strong> ${m.name}</span>
      <span class="badge">${m.event_count} ev / ${m.intro_pages || 0} intro</span>
    </div>
  `).join("");
  selectInspectorMap(1);
}

function selectInspectorMap(mapId) {
  state.inspMapId = mapId;
  state.inspSelectedEvIdx = -2;
  document.querySelectorAll("#inspectorMapList .list-item").forEach(el => el.classList.remove("active"));
  const activeEl = document.getElementById(`inspMapItem-${mapId}`);
  if (activeEl) activeEl.classList.add("active");
  renderInspectorMap();
  const m = MAPS[String(mapId)];
  if (m && m.intro_event && m.intro_event.length > 0) inspectIntroEvent();
  else if (m && m.events.length > 0) inspectEvent(0);
}

function renderInspectorMap() {
  const m = MAPS[String(state.inspMapId)];
  if (!m) return;
  document.getElementById("inspMapTitle").textContent =
    `Map ${String(m.map_id).padStart(2,'0')}: ${m.name} (${m.width}x${m.height} • BGM ${m.bgm_id} • ${(m.intro_event||[]).length} Intro Pages • ${m.events.length} Events)`;
  const ic = document.getElementById("inspectorCanvas");
  ic.width = m.width * 24;
  ic.height = m.height * 24;
  const ictx = ic.getContext("2d");
  ictx.fillStyle = "#000";
  ictx.fillRect(0, 0, ic.width, ic.height);

  const atlas = getImg(IMGS.tilesets[m.tileset_atlas]);
  const gl2Atlas = getImg(IMGS.tilesets[SYS.global_l2_atlas || "tileset_global_l2.png"]);
  const subAtlas = m.sub_tileset_file ? getImg(IMGS.tilesets[m.sub_tileset_file]) : null;
  const showL1 = document.getElementById("chkInspL1").checked;
  const showL2 = document.getElementById("chkInspL2").checked;
  const showEv = document.getElementById("chkInspEv").checked;
  const showPass = document.getElementById("chkInspPass").checked;

  const initEnv = { switches: {}, inventory: {}, party: [{ id: 1 }], gold: 0 };

  for (let y = 0; y < m.height; y++) {
    for (let x = 0; x < m.width; x++) {
      if (subAtlas && m.sub_mode === 1 && m.sub_tile_map) {
        const stid = m.sub_tile_map[(x % 13) + (y % 10) * 13];
        drawTileFromAtlas(ictx, subAtlas, stid, x * 24, y * 24);
      }
      if (showL1 && (m.sub_mode !== 1 || m.layer1[y][x] !== 0)) {
        drawTileFromAtlas(ictx, atlas, m.layer1[y][x], x * 24, y * 24);
      }
      if (showL2 && m.layer2[y][x] >= 0) {
        const tid2 = m.layer2[y][x];
        drawTileFromAtlas(ictx, tid2 < 200 ? gl2Atlas : atlas, tid2, x * 24, y * 24);
      }
      if (showPass && m.passable && m.passable[y] && m.passable[y][x] === 0) {
        ictx.fillStyle = "rgba(224, 82, 82, 0.38)";
        ictx.fillRect(x * 24, y * 24, 24, 24);
      }
    }
  }

  if (showEv) {
    m.events.forEach((ev, idx) => {
      const pg = getActivePage(ev, initEnv);
      if (pg && pg.sprite_file && pg.sprite_type !== "none") {
        const simg = getImg(IMGS.sprites[pg.sprite_file]);
        if (simg && simg.complete) {
          if (pg.sprite_type === "builtin_char" || pg.sprite_type === "custom_char") {
            ictx.drawImage(simg, 24, 0, 24, 32, ev.x * 24, ev.y * 24 - 8, 24, 32);
          } else {
            ictx.drawImage(simg, ev.x * 24, ev.y * 24 - (simg.height - 24));
          }
        }
      }
      ictx.strokeStyle = idx === state.inspSelectedEvIdx ? "#54c6f0" : "#f0c654";
      ictx.lineWidth = idx === state.inspSelectedEvIdx ? 2.5 : 1.2;
      ictx.strokeRect(ev.x * 24 + 1, ev.y * 24 + 1, 22, 22);
      ictx.fillStyle = "rgba(0,0,0,0.75)";
      ictx.fillRect(ev.x * 24 + 1, ev.y * 24 + 1, 18, 10);
      ictx.fillStyle = "#f0c654";
      ictx.font = "9px monospace";
      ictx.fillText(String(ev.event_id), ev.x * 24 + 2, ev.y * 24 + 9);
    });
  }
}

function formatCmdLine(c) {
  if (c.op === "MESSAGE") return `[MESSAGE] (${(c.lines || []).length} lines)`;
  if (c.op === "TELEPORT") return `[TELEPORT] -> Map ${c.map_id} (${c.map_name}) @ (${c.x}, ${c.y})`;
  if (c.op === "SET_SWITCH") return `[SET_SWITCH] Switch[${c.switch_id}] = ON`;
  if (c.op === "CLEAR_SWITCH") return `[CLEAR_SWITCH] Switch[${c.switch_id}] = OFF`;
  if (c.op === "CALL_EVENT") return `[CALL_EVENT] Ev#${c.event_id} page_num=${c.page_num}`;
  if (c.op === "CHANGE_GOLD") return `[CHANGE_GOLD] ${c.amount >= 0 ? "+" : ""}${c.amount} Change`;
  if (c.op === "GIVE_ITEM" || c.op === "TAKE_ITEM") return `[${c.op}] ${c.item_name || c.item_id}`;
  if (c.op === "CHOICE" || c.op === "CHOICE_CONT") return `[${c.op}] ${(c.choices || []).join(" / ")} -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "CHOICE_YES_NO") return `[CHOICE_YES_NO] -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "RAND_BRANCH_2" || c.op === "RAND_BRANCH_3") return `[${c.op}] -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "BATTLE" || c.op === "BOSS_BATTLE") return `[${c.op}] ${(c.monster_names || []).join(", ")}`;
  return `[${c.op}]`;
}

function renderPagesHtml(pages) {
  return (pages || []).map(pg => {
    const conds = (pg.conditions || []).map(c => `<span class="badge">${c.desc}</span>`).join(" ") || `<span class="badge">Unconditional (Default)</span>`;
    const dlgs = (pg.dialogues || []).map(d => `<div class="dlg-quote">${d.replace(/</g,'&lt;')}</div>`).join("");
    const ops = (pg.commands || []).slice(0, 40).map(formatCmdLine).join("\n");
    return `
      <div class="panel-box" style="margin-bottom:8px;">
        <div class="panel-title">
          <span>Page ${pg.page_index} (${pg.sprite_type}: 0x${pg.gfx_byte.toString(16).toUpperCase()} • trig 0x${pg.trigger_byte.toString(16)})</span>
        </div>
        <div style="margin-bottom:6px; display:flex; flex-wrap:wrap; gap:4px;">${conds}</div>
        ${dlgs}
        <div class="code-block">${ops || "No script ops"}</div>
      </div>
    `;
  }).join("");
}

function inspectIntroEvent() {
  const m = MAPS[String(state.inspMapId)];
  if (!m) return;
  state.inspSelectedEvIdx = -2;
  renderInspectorMap();
  const detailEl = document.getElementById("inspectorEventDetail");
  const pages = m.intro_event || [];
  detailEl.innerHTML = `
    <div class="panel-title">
      <span>Map ${m.map_id} Intro Event (pt_records)</span>
      <span class="badge custom">${pages.length} Pages (P0..P${Math.max(0, pages.length - 1)})</span>
    </div>
    ${pages.length ? renderPagesHtml(pages) : '<p style="font-size:12px; color:var(--text-dim);">No intro pages on this map.</p>'}
  `;
}

function onInspectorCanvasClick(e) {
  const m = MAPS[String(state.inspMapId)];
  if (!m) return;
  const ic = document.getElementById("inspectorCanvas");
  const rect = ic.getBoundingClientRect();
  const tx = Math.floor(((e.clientX - rect.left) * (ic.width / rect.width)) / 24);
  const ty = Math.floor(((e.clientY - rect.top) * (ic.height / rect.height)) / 24);
  const idx = m.events.findIndex(ev => ev.x === tx && ev.y === ty);
  if (idx >= 0) inspectEvent(idx);
}

function inspectEvent(evIdx) {
  const m = MAPS[String(state.inspMapId)];
  const ev = m.events[evIdx];
  if (!ev) return;
  state.inspSelectedEvIdx = evIdx;
  renderInspectorMap();
  const detailEl = document.getElementById("inspectorEventDetail");
  detailEl.innerHTML = `
    <div class="panel-title">
      <span>Event #${ev.event_id} @ (${ev.x}, ${ev.y})</span>
      <span class="badge">${ev.is_clone ? 'Cloned Ref #' + ev.ref_id : ev.pages.length + ' Pages'}</span>
    </div>
    ${renderPagesHtml(ev.pages)}
  `;
}

function warpFromInspector() {
  switchTab("play");
  warpToMap(state.inspMapId);
}

// --- TAB 3: DATABASE VIEWER ---
function showDbSection(sec) {
  document.querySelectorAll("#tab-db .list-item").forEach(el => el.classList.remove("active"));
  document.getElementById(`dbNav-${sec}`).classList.add("active");
  const area = document.getElementById("dbContentArea");

  if (sec === "monsters") {
    area.innerHTML = `<div class="db-grid">` + SYS.monsters.map(m => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <strong>#${String(m.id).padStart(2,'0')} ${m.name}</strong>
          <span class="badge ${m.is_custom ? 'custom' : ''}">${m.is_custom ? 'Custom Anime Maker' : 'Pal ' + m.palette_idx}</span>
        </div>
        <img src="${IMGS.monsters[m.sprite_file] || ''}" style="height:96px; object-fit:contain;">
        <div style="font-size:11px; color:var(--text-dim); display:grid; grid-template-columns:1fr 1fr; gap:3px;">
          <span>HP: <strong>${m.hp}</strong></span><span>MP: <strong>${m.mp}</strong></span>
          <span>ATK: <strong>${m.atk}</strong></span><span>DEF: <strong>${m.def}</strong></span>
          <span>AGI: <strong>${m.agi}</strong></span><span>MDEF: <strong>${m.mdef}</strong></span>
          <span>EXP: <strong>${m.exp}</strong></span><span>Change: <strong>${m.gold}</strong></span>
        </div>
        <div style="font-size:11px;">Drop: <span class="badge">${m.drop_item_name}</span></div>
        <button class="btn danger" onclick="switchTab('play'); startBattleByIds([${m.id}], 1, false);">Fight in Battle Engine</button>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "heroes") {
    area.innerHTML = `<div class="db-grid">` + SYS.heroes.map(h => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between;">
          <strong>Hero #${h.id}: ${h.name}</strong>
          <span class="badge custom">${h.class_name}</span>
        </div>
        <img src="${IMGS.sprites[h.sprite_file] || ''}" style="width:72px; height:96px;">
        <div style="font-size:11px; color:var(--text-dim);">
          Initial Level: ${h.initial_level} • Equip: ${h.initial_equip_names.join(", ") || "None"}
        </div>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "items") {
    area.innerHTML = `<div class="db-grid">` + SYS.items.map(it => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between;">
          <strong>#${String(it.id).padStart(3,'0')} ${it.name}</strong>
          <span class="badge">${it.price} Change</span>
        </div>
        <div style="font-size:11px; color:var(--text-dim);">Power/Mod: ${it.power} • Type: 0x${it.type.toString(16)}</div>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "magics") {
    area.innerHTML = `<div class="db-grid">` + SYS.magics.map(mg => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between;">
          <strong>#${String(mg.id).padStart(2,'0')} ${mg.name}</strong>
          <span class="badge">MP ${mg.mp_cost}</span>
        </div>
        <div style="font-size:11px; color:var(--text-dim);">Power: ${mg.power} • Effect: 0x${mg.effect_type.toString(16)}</div>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "classes") {
    area.innerHTML = `<div class="db-grid">` + SYS.classes.map(c => `
      <div class="db-card"><strong>Class #${c.id}: ${c.name}</strong></div>
    `).join("") + `</div>`;
  }
}

// --- TAB 4: DIALOGUE & SCRIPT SEARCH ---
function runDialogueSearch() {
  const q = (document.getElementById("txtSearch").value || "").trim().toLowerCase();
  const resEl = document.getElementById("searchResults");
  const hits = [];

  for (const mDir of SYS.map_directory) {
    const m = MAPS[String(mDir.map_id)];
    if (!m) continue;
    (m.intro_event || []).forEach(pg => {
      (pg.dialogues || []).forEach(dlg => {
        if (!q || dlg.toLowerCase().includes(q) || m.name.toLowerCase().includes(q)) {
          hits.push({ mapId: m.map_id, mapName: m.name, evIdx: -2, evId: "INTRO", x: 0, y: 0, pageIdx: pg.page_index, dlg });
        }
      });
    });
    m.events.forEach((ev, evIdx) => {
      if (ev.is_clone) return;
      (ev.pages || []).forEach(pg => {
        (pg.dialogues || []).forEach(dlg => {
          if (!q || dlg.toLowerCase().includes(q) || m.name.toLowerCase().includes(q)) {
            hits.push({ mapId: m.map_id, mapName: m.name, evIdx, evId: ev.event_id, x: ev.x, y: ev.y, pageIdx: pg.page_index, dlg });
          }
        });
      });
    });
  }

  resEl.innerHTML = hits.slice(0, 80).map(h => `
    <div class="panel-box" style="display:flex; justify-content:space-between; align-items:flex-start; gap:12px;">
      <div style="flex:1;">
        <div style="font-size:12px; color:var(--accent-gold); font-weight:700;">
          Map ${String(h.mapId).padStart(2,'0')}: ${h.mapName} • ${h.evId === 'INTRO' ? 'Intro Event' : ('Event #' + h.evId + ' (' + h.x + ',' + h.y + ')')} • Page ${h.pageIdx}
        </div>
        <div class="dlg-quote">${h.dlg.replace(/</g,'&lt;')}</div>
      </div>
      <div style="display:flex; flex-direction:column; gap:4px;">
        <button class="btn" onclick="switchTab('maps'); selectInspectorMap(${h.mapId}); ${h.evId === 'INTRO' ? 'inspectIntroEvent()' : ('inspectEvent(' + h.evIdx + ')')};">Inspect</button>
        <button class="btn primary" onclick="switchTab('play'); warpToMap(${h.mapId}, ${h.x}, Math.min(64, ${h.y}+1));">Warp Here</button>
      </div>
    </div>
  `).join("");
}

function switchTab(tabName) {
  document.querySelectorAll(".tab-pane").forEach(el => el.classList.remove("active"));
  document.querySelectorAll(".tab-btn").forEach(el => el.classList.remove("active"));
  document.getElementById(`tab-${tabName}`).classList.add("active");
  const idx = { play: 0, maps: 1, db: 2, search: 3 }[tabName] || 0;
  document.querySelectorAll(".tab-btn")[idx].classList.add("active");
  if (tabName === "maps") renderInspectorMap();
}

function boot() {
  const su = SYS.startup || { map_id: 1, x: 18, y: 2, facing: 2, initial_party_hero_ids: [1], initial_gold: 0 };
  state.party = (su.initial_party_hero_ids || [1]).map(createHeroInstance);
  state.gold = su.initial_gold || 0;
  state.x = su.x;
  state.y = su.y;
  state.facing = su.facing;

  if (typeof document !== "undefined") {
    const selWarp = document.getElementById("selWarpMap");
    selWarp.innerHTML = SYS.map_directory.map(m => `<option value="${m.map_id}">Map ${String(m.map_id).padStart(2,'0')}: ${m.name}</option>`).join("");
    const selBattle = document.getElementById("selTestBattle");
    selBattle.innerHTML = SYS.monsters.map(m => `<option value="${m.id}">#${String(m.id).padStart(2,'0')} ${m.name} (HP ${m.hp})</option>`).join("");
    const cutBox = SYS.monsters.find(m => m.is_custom);
    if (cutBox) selBattle.value = String(cutBox.id);

    updateSidebarUI();
    initInspector();
    showDbSection("monsters");
    runDialogueSearch();
    logMsg("Loaded - W A R R I O R - (KEEN FINE Edition). Click Title Screen or press Enter to start!");
    requestAnimationFrame(renderGameFrame);
  }
}

if (typeof window !== "undefined") {
  window.__SHINBUN__ = {
    state, SYS, MAPS, startNewGame, warpToMap, moveStep, gameAction,
    advanceDialogue, pumpScript, getActivePage, evalPageConditions, getFirstMatchingIntroPage
  };
}

boot();
</script>
</body>
</html>
"""


GODOT_GAMEMAIN_GD = r'''extends Node2D
## Godot 4 Playable RPG & Live Map/Tile/Event Editor for Project Shinbun ("- W A R R I O R -")
## Supports:
##   - Play Mode: Title Screen, SYS["startup"], automatic per-map intro_event execution,
##     strict P0..P(N-1) page evaluation (switches, items, heroes, gold), async script_stack VM,
##     sub_mode==1 backdrops, Global L2 (<200) + Primary L2 (>=200) rendering & passability,
##     PS1 directional hero/NPC sprites, Shop, Save, Battle, and Credits.
##   - Edit Mode (F5 / Toolbar toggle): Visual Tile Picker (Primary Tileset + Global L2),
##     L1/L2 painting & live passability recomputation, Map Intro Event & Map Events Page
##     reordering, Condition Editor, Bytecode Command Editor, and Save Map JSON back to res://data/maps/.

const PS1_DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const VIEW_W := 576
const VIEW_H := 408
const VIEW_COLS := 24
const VIEW_ROWS := 17

# --- GAME DATA & ASSETS ---
var system_data: Dictionary = {}
var maps_cache: Dictionary = {}
var map_file_by_id: Dictionary = {}
var tex_cache: Dictionary = {}

# --- RUNTIME STATE ---
var editor_mode: bool = false
var screen_mode: String = "title" # title | map | battle | shop | save | credits | gameover
var current_map: Dictionary = {}
var current_map_id: int = 1
var player_pos: Vector2i = Vector2i(18, 2)
var player_facing: int = 2
var hero_visible: bool = true
var hero_gfx_override: Dictionary = {}
var anim_frame: int = 0
var party: Array = []
var gold: int = 0
var switches: Dictionary = {}
var inventory: Dictionary = {}
var ev_runtime: Dictionary = {}
var script_stack: Array = []
var dialogue_queue: Array = []
var choice_cursor: int = 0
var wait_timer: float = 0.0
var screen_tint: Color = Color(0.5, 0.5, 0.5, 1.0)
var flash_timer: float = 0.0
var battle_state: Dictionary = {}
var shop_state: Dictionary = {}
var step_count: int = 0
var noclip: bool = false

# --- EDITOR STATE ---
var edit_cam: Vector2i = Vector2i(0, 0)
var edit_tool: String = "paint_l1" # paint_l1 | paint_l2 | erase_l2 | pick | select_ev
var edit_picker_source: String = "primary" # primary | global_l2
var edit_selected_tid: int = 214
var edit_hover_tid: int = -1
var edit_show_collision: bool = true
var edit_is_dragging: bool = false
var edit_target_mode: String = "intro" # intro | event
var edit_event_idx: int = -1
var edit_page_idx: int = 0
var edit_cmd_idx: int = -1

# --- UI NODES ---
var ui_layer: CanvasLayer
var top_bar: PanelContainer
var btn_mode_toggle: Button
var opt_map_select: OptionButton
var opt_tool_select: OptionButton
var chk_collision: CheckBox
var btn_save_map: Button
var lbl_status: Label

var right_dock: PanelContainer
var dock_tabs: TabContainer
var opt_picker_src: OptionButton
var lbl_tile_info: Label
var picker_scroll: ScrollContainer
var picker_ctrl: Control

var opt_ev_target: OptionButton
var btn_new_ev: Button
var btn_del_ev: Button
var spin_ev_x: SpinBox
var spin_ev_y: SpinBox
var page_list: ItemList
var btn_pg_up: Button
var btn_pg_dn: Button
var btn_pg_add: Button
var btn_pg_del: Button
var opt_spr_type: OptionButton
var spin_spr_id: SpinBox
var opt_trig: OptionButton
var cond_list: ItemList
var opt_cond_type: OptionButton
var spin_cond_val: SpinBox
var cmd_list: ItemList
var opt_cmd_op: OptionButton
var txt_cmd_msg: TextEdit
var spin_arg1: SpinBox
var spin_arg2: SpinBox
var spin_arg3: SpinBox

func _ready() -> void:
    _load_system()
    _build_ui()
    _reset_to_title()
    _sync_editor_ui_visibility()
    queue_redraw()

func _load_system() -> void:
    var f := FileAccess.open("res://data/system.json", FileAccess.READ)
    if f:
        var parsed: Variant = JSON.parse_string(f.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            system_data = parsed
    for m in system_data.get("map_directory", []):
        map_file_by_id[int(m["map_id"])] = String(m["json_file"])

func _get_tex(rel_path: String) -> Texture2D:
    if rel_path == "":
        return null
    if not tex_cache.has(rel_path):
        var full := "res://assets/" + rel_path
        if ResourceLoader.exists(full):
            tex_cache[rel_path] = load(full)
        else:
            tex_cache[rel_path] = null
    return tex_cache[rel_path]

func _get_map_dict(map_id: int) -> Dictionary:
    if maps_cache.has(map_id):
        return maps_cache[map_id]
    if not map_file_by_id.has(map_id):
        return {}
    var mf := FileAccess.open("res://data/maps/" + map_file_by_id[map_id], FileAccess.READ)
    if not mf:
        return {}
    var parsed: Variant = JSON.parse_string(mf.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        maps_cache[map_id] = parsed
        return parsed
    return {}

func _create_hero(hero_id: int) -> Dictionary:
    for h in system_data.get("heroes", []):
        if int(h["id"]) == hero_id:
            var bs: Dictionary = h["base_stats"]
            return {
                "id": int(h["id"]), "name": String(h["name"]), "class_name": String(h["class_name"]),
                "level": int(h.get("initial_level", 1)), "sprite_file": String(h["sprite_file"]),
                "hp": int(bs["hp"]), "maxHp": int(bs["hp"]), "mp": int(bs["mp"]), "maxMp": int(bs["mp"]),
                "str": int(bs["str"]), "def": int(bs["def"]), "agi": int(bs["agi"]), "exp": 0, "magics": []
            }
    return {"id": 1, "name": "Tim", "class_name": "Hero", "level": 1, "sprite_file": "char_custom_45_Tim.png", "hp": 30, "maxHp": 30, "mp": 10, "maxMp": 10, "str": 10, "def": 10, "agi": 10, "exp": 0, "magics": []}

func _reset_to_title() -> void:
    screen_mode = "title"
    dialogue_queue.clear()
    script_stack.clear()
    wait_timer = 0.0
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    queue_redraw()

func start_new_game() -> void:
    var su: Dictionary = system_data.get("startup", {})
    switches.clear()
    inventory.clear()
    hero_visible = true
    hero_gfx_override.clear()
    gold = int(su.get("initial_gold", 0))
    step_count = 0
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    flash_timer = 0.0
    dialogue_queue.clear()
    script_stack.clear()
    party.clear()
    for hid in su.get("initial_party_hero_ids", [1]):
        party.append(_create_hero(int(hid)))
    load_map(int(su.get("map_id", 1)), Vector2i(int(su.get("x", 18)), int(su.get("y", 2))), int(su.get("facing", 2)), true)

func load_map(map_id: int, spawn: Vector2i, facing: int = -1, run_intro: bool = true) -> void:
    var md := _get_map_dict(map_id)
    if md.is_empty():
        return
    current_map = md
    current_map_id = map_id
    screen_mode = "map"
    script_stack.clear()
    dialogue_queue.clear()
    wait_timer = 0.0
    ev_runtime.clear()
    var map_evs: Array = current_map.get("events", [])
    for idx in range(map_evs.size()):
        var ev: Dictionary = map_evs[idx]
        ev_runtime[idx] = {
            "x": int(ev["x"]), "y": int(ev["y"]), "facing": 2,
            "gfx_file": "", "sprite_type": "", "hidden": false
        }
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    player_pos = Vector2i(clampi(spawn.x, 0, w - 1), clampi(spawn.y, 0, h - 1))
    if facing >= 0 and facing <= 3:
        player_facing = facing
    if opt_map_select:
        for i in range(opt_map_select.item_count):
            if opt_map_select.get_item_id(i) == map_id:
                opt_map_select.select(i)
                break
    _refresh_editor_for_map()
    if run_intro and not editor_mode:
        var intro_pg := _get_first_intro_page(current_map)
        if not intro_pg.is_empty():
            var cmds: Array = intro_pg.get("commands", [])
            if not cmds.is_empty():
                script_stack.append({"cmds": cmds, "pc": 0, "event": {}, "page": intro_pg, "is_intro": true})
                _pump_script()
    queue_redraw()

# --- STRICT P0..P(N-1) CONDITION EVALUATOR ---
func _eval_page_conditions(pg: Dictionary) -> bool:
    for c in pg.get("conditions", []):
        var ct := String(c.get("type", ""))
        if ct == "switch_on":
            if not bool(switches.get(int(c["switch_id"]), false)): return false
        elif ct == "switch_off":
            if bool(switches.get(int(c["switch_id"]), false)): return false
        elif ct == "has_item":
            if int(inventory.get(int(c["item_id"]), 0)) <= 0: return false
        elif ct == "not_has_item":
            if int(inventory.get(int(c["item_id"]), 0)) > 0: return false
        elif ct == "hero_in_party":
            var found := false
            for p in party:
                if int(p["id"]) == int(c["hero_id"]): found = true
            if not found: return false
        elif ct == "hero_not_in_party":
            for p in party:
                if int(p["id"]) == int(c["hero_id"]): return false
        elif ct == "gold_gte":
            if gold < int(c.get("amount", 0)): return false
        elif ct == "gold_lt":
            if gold >= int(c.get("amount", 0)): return false
    return true

func _get_active_page(ev: Dictionary) -> Dictionary:
    for pg in ev.get("pages", []):
        if _eval_page_conditions(pg):
            return pg
    return {}

func _get_first_intro_page(m: Dictionary) -> Dictionary:
    for pg in m.get("intro_event", []):
        if _eval_page_conditions(pg):
            return pg
    return {}

func _get_ev_idx(ev: Dictionary) -> int:
    return current_map.get("events", []).find(ev)

func _get_ev_pos(ev: Dictionary, idx: int = -1) -> Vector2i:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    if ev_runtime.has(ev_idx):
        return Vector2i(int(ev_runtime[ev_idx]["x"]), int(ev_runtime[ev_idx]["y"]))
    return Vector2i(int(ev["x"]), int(ev["y"]))

func _is_ev_blocking(ev: Dictionary, idx: int = -1) -> bool:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    if ev_runtime.has(ev_idx) and bool(ev_runtime[ev_idx]["hidden"]):
        return false
    var pg := _get_active_page(ev)
    if pg.is_empty(): return false
    if (int(pg.get("trigger_byte", 0)) & 7) == 4: return false
    var st := String(ev_runtime.get(ev_idx, {}).get("sprite_type", ""))
    if st == "": st = String(pg.get("sprite_type", "none"))
    return st == "builtin_char" or st == "custom_char" or st == "map_object"

func _find_ev_at(pos: Vector2i) -> Dictionary:
    var evs: Array = current_map.get("events", [])
    var fallback: Dictionary = {}
    for idx in range(evs.size()):
        var ev: Dictionary = evs[idx]
        if _get_ev_pos(ev, idx) == pos:
            var pg := _get_active_page(ev)
            if not pg.is_empty():
                if (int(pg.get("trigger_byte", 0)) & 7) > 0 or not pg.get("commands", []).is_empty():
                    return ev
                if fallback.is_empty():
                    fallback = ev
    return fallback

func _is_tile_passable(pos: Vector2i) -> bool:
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if pos.x < 0 or pos.y < 0 or pos.x >= w or pos.y >= h:
        return false
    if noclip:
        return true
    var pass_grid: Array = current_map.get("passable", [])
    if pos.y < pass_grid.size() and pos.x < pass_grid[pos.y].size():
        if int(pass_grid[pos.y][pos.x]) == 0:
            return false
    var evs: Array = current_map.get("events", [])
    for idx in range(evs.size()):
        var ev: Dictionary = evs[idx]
        if _get_ev_pos(ev, idx) == pos and _is_ev_blocking(ev, idx):
            return false
    return true

func _process(delta: float) -> void:
    if flash_timer > 0.0:
        flash_timer = maxf(0.0, flash_timer - delta)
        queue_redraw()
    if not editor_mode and screen_mode == "map" and wait_timer > 0.0:
        wait_timer -= delta
        if wait_timer <= 0.0:
            wait_timer = 0.0
            _pump_script()
            queue_redraw()

# --- INPUT HANDLING (PLAY & EDIT MODES) ---
func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F5:
        _toggle_editor_mode()
        get_viewport().set_input_as_handled()
        return

    if editor_mode:
        _handle_editor_input(event)
        return

    if screen_mode == "title":
        if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.position.y > 44):
            start_new_game()
            get_viewport().set_input_as_handled()
        return

    if screen_mode == "credits" or screen_mode == "gameover":
        if event.is_action_pressed("ui_accept"):
            _reset_to_title()
        return

    if screen_mode == "save":
        if event.is_action_pressed("ui_accept"):
            _perform_save()
        elif event.is_action_pressed("ui_cancel"):
            screen_mode = "map"
            _pump_script()
            queue_redraw()
        return

    if screen_mode == "shop":
        if event.is_action_pressed("ui_cancel"):
            screen_mode = "map"
            _pump_script()
            queue_redraw()
        elif event.is_action_pressed("ui_up"):
            shop_state["cursor"] = maxi(0, int(shop_state.get("cursor", 0)) - 1)
            queue_redraw()
        elif event.is_action_pressed("ui_down"):
            var sz: int = shop_state.get("item_ids", []).size()
            if sz > 0: shop_state["cursor"] = mini(sz - 1, int(shop_state.get("cursor", 0)) + 1)
            queue_redraw()
        elif event.is_action_pressed("ui_accept"):
            _buy_selected_shop_item()
        return

    if screen_mode == "battle":
        if event is InputEventKey and event.pressed:
            if bool(battle_state.get("victory", false)):
                if event.keycode in [KEY_ENTER, KEY_SPACE, KEY_Z, KEY_1]:
                    _battle_action("done")
            elif event.keycode == KEY_1 or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
                _battle_action("attack")
            elif event.keycode == KEY_2: _battle_action("juke")
            elif event.keycode == KEY_3: _battle_action("heal")
            elif event.keycode == KEY_4 or event.keycode == KEY_ESCAPE: _battle_action("flee")
        return

    if not dialogue_queue.is_empty():
        var cur: Dictionary = dialogue_queue[0]
        if cur.has("choices"):
            var chs: Array = cur["choices"]
            if event.is_action_pressed("ui_up"):
                choice_cursor = (choice_cursor - 1 + chs.size()) % chs.size()
                queue_redraw()
                return
            elif event.is_action_pressed("ui_down"):
                choice_cursor = (choice_cursor + 1) % chs.size()
                queue_redraw()
                return
        if event.is_action_pressed("ui_accept"):
            _advance_dialogue(choice_cursor)
            get_viewport().set_input_as_handled()
        return

    if event.is_action_pressed("ui_accept"):
        if wait_timer > 0.0:
            wait_timer = 0.0
            _pump_script()
            queue_redraw()
            return
        if script_stack.is_empty():
            _interact()
        return

    if not script_stack.is_empty():
        return

    var move_dir := Vector2i.ZERO
    var next_facing := -1
    if event.is_action_pressed("ui_up"): move_dir = Vector2i(0, -1); next_facing = 0
    elif event.is_action_pressed("ui_right"): move_dir = Vector2i(1, 0); next_facing = 1
    elif event.is_action_pressed("ui_down"): move_dir = Vector2i(0, 1); next_facing = 2
    elif event.is_action_pressed("ui_left"): move_dir = Vector2i(-1, 0); next_facing = 3

    if move_dir != Vector2i.ZERO:
        player_facing = next_facing
        anim_frame = (anim_frame + 1) % 3
        var np := player_pos + move_dir
        var touch_ev := _find_ev_at(np)
        if not touch_ev.is_empty() and not noclip:
            var tpg := _get_active_page(touch_ev)
            if (int(tpg.get("trigger_byte", 0)) & 7) == 2 and (not _is_tile_passable(np) or _is_ev_blocking(touch_ev)):
                _execute_event(touch_ev)
                queue_redraw()
                return
        if _is_tile_passable(np):
            player_pos = np
            step_count += 1
            var step_ev := _find_ev_at(np)
            if not step_ev.is_empty():
                var spg := _get_active_page(step_ev)
                var st := int(spg.get("trigger_byte", 0)) & 7
                if st == 2 or st == 4:
                    _execute_event(step_ev)
                    queue_redraw()
                    return
            if current_map_id >= 3 and step_count % 18 == 0:
                var ez: Variant = current_map.get("encounter_zone", null)
                if typeof(ez) == TYPE_DICTIONARY and not ez.get("monster_ids", []).is_empty():
                    var mids: Array = ez["monster_ids"]
                    var mid := int(mids[randi() % mids.size()])
                    _start_battle([mid], int(ez.get("battle_bg_id", 2)), false)
        queue_redraw()

func _interact() -> void:
    var target := player_pos + PS1_DIRS[player_facing]
    var ev := _find_ev_at(target)
    if not ev.is_empty():
        var t := int(_get_active_page(ev).get("trigger_byte", 0)) & 7
        if t == 1 or t == 2:
            _execute_event(ev)
            return
    var stand_ev := _find_ev_at(player_pos)
    if not stand_ev.is_empty():
        var t2 := int(_get_active_page(stand_ev).get("trigger_byte", 0)) & 7
        if t2 == 1 or t2 == 2:
            _execute_event(stand_ev)

func _execute_event(ev: Dictionary) -> void:
    var pg := _get_active_page(ev)
    if pg.is_empty(): return
    var cmds: Array = pg.get("commands", [])
    if cmds.is_empty(): return
    script_stack.append({"cmds": cmds, "pc": 0, "event": ev, "page": pg, "is_intro": false})
    _pump_script()

# --- ASYNC BYTECODE SCRIPT VM ---
func _pump_script() -> void:
    var guard := 0
    while not script_stack.is_empty() and dialogue_queue.is_empty() and screen_mode == "map" and wait_timer <= 0.0:
        guard += 1
        if guard > 2000:
            break
        var frame: Dictionary = script_stack[script_stack.size() - 1]
        var cmds: Array = frame["cmds"]
        var pc: int = int(frame["pc"])
        if pc >= cmds.size():
            script_stack.pop_back()
            continue
        frame["pc"] = pc + 1
        var cmd: Dictionary = cmds[pc]
        var op := String(cmd.get("op", ""))

        if op == "END_BRANCH" or op == "ELSE_BRANCH" or op == "OP_0x00":
            script_stack.pop_back()
            continue
        elif op == "MESSAGE":
            dialogue_queue.append({"text": String(cmd.get("text", "")), "style": int(cmd.get("style", 0))})
            choice_cursor = 0
            break
        elif op == "CHOICE_YES_NO":
            choice_cursor = 0
            dialogue_queue.append({"choices": ["Yes", "No"], "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "CHOICE" or op == "CHOICE_CONT" or op == "CHOICE_KEY":
            choice_cursor = 0
            var chs: Array = cmd.get("choices", ["Option 1", "Option 2"])
            dialogue_queue.append({"choices": chs, "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "RAND_BRANCH_2":
            var bi: Array = cmd.get("branch_indices", [])
            if bi.size() >= 2:
                frame["pc"] = int(bi[0]) if (randf() * 100.0 < float(cmd.get("chance", 50))) else int(bi[1])
        elif op == "RAND_BRANCH_3":
            var bi3: Array = cmd.get("branch_indices", [])
            if bi3.size() >= 3:
                var r := randf() * 100.0
                var c1 := float(cmd.get("chance1", 33))
                var c2 := float(cmd.get("chance2", 33))
                frame["pc"] = int(bi3[0]) if r < c1 else (int(bi3[1]) if r < c1 + c2 else int(bi3[2]))
        elif op == "CALL_EVENT":
            var tid := int(cmd.get("event_id", -1))
            var pnum := int(cmd.get("page_num", 1))
            for tev in current_map.get("events", []):
                if int(tev["event_id"]) == tid:
                    var tpages: Array = tev.get("pages", [])
                    if not tpages.is_empty():
                        var idx := clampi(tpages.size() - pnum, 0, tpages.size() - 1)
                        var tpg: Dictionary = tpages[idx]
                        var tcmds: Array = tpg.get("commands", [])
                        if not tcmds.is_empty():
                            script_stack.append({"cmds": tcmds, "pc": 0, "event": tev, "page": tpg, "is_intro": false})
                    break
        elif op == "TELEPORT":
            var dst_map := int(cmd.get("map_id", 0))
            if dst_map > 0 and map_file_by_id.has(dst_map):
                load_map(dst_map, Vector2i(int(cmd.get("x", 0)), int(cmd.get("y", 0))), int(cmd.get("dir", -1)), true)
                return
        elif op == "WAIT":
            var fr := int(cmd.get("frames", 0))
            if fr > 0:
                wait_timer = minf(1.8, float(fr) * 0.032)
                break
        elif op == "SET_SWITCH":
            switches[int(cmd["switch_id"])] = int(cmd.get("value", 1)) > 0
        elif op == "CLEAR_SWITCH":
            switches[int(cmd["switch_id"])] = false
        elif op == "CLEAR_SWITCH_RANGE":
            for sid in range(int(cmd["start_id"]), int(cmd["end_id"]) + 1):
                switches[sid] = false
        elif op == "GIVE_ITEM":
            var iid := int(cmd["item_id"])
            inventory[iid] = int(inventory.get(iid, 0)) + 1
        elif op == "TAKE_ITEM":
            var iid2 := int(cmd["item_id"])
            inventory[iid2] = maxi(0, int(inventory.get(iid2, 0)) - 1)
        elif op == "CHANGE_GOLD":
            gold = maxi(0, gold + int(cmd.get("amount", 0)))
        elif op == "CHANGE_HP":
            for p in party:
                p["hp"] = clampi(int(p["hp"]) + int(cmd.get("amount", 0)), 1, int(p["maxHp"]))
        elif op == "CHANGE_MP":
            for p in party:
                p["mp"] = clampi(int(p["mp"]) + int(cmd.get("amount", 0)), 0, int(p["maxMp"]))
        elif op == "GIVE_EXP":
            for p in party:
                p["exp"] = int(p["exp"]) + int(cmd.get("amount", 0))
        elif op == "REVIVE_ALL" or op == "INN_RESTORE" or op == "CURE_STATUS":
            for p in party:
                p["hp"] = p["maxHp"]; p["mp"] = p["maxMp"]
        elif op == "LEARN_MAGIC":
            var mhid := int(cmd.get("hero_id", 1))
            var mid_learn := int(cmd.get("magic_id", 0))
            for p in party:
                if int(p["id"]) == mhid:
                    var mgs: Array = p["magics"]
                    if not mgs.has(mid_learn): mgs.append(mid_learn)
        elif op == "FORGET_MAGIC":
            var fhid := int(cmd.get("hero_id", 1))
            var mid_fgt := int(cmd.get("magic_id", 0))
            for p in party:
                if int(p["id"]) == fhid:
                    p["magics"].erase(mid_fgt)
        elif op == "ADD_PARTY":
            var hid := int(cmd["hero_id"])
            var exists := false
            for p in party:
                if int(p["id"]) == hid: exists = true
            if not exists: party.append(_create_hero(hid))
        elif op == "REMOVE_PARTY":
            if party.size() > 1:
                var next_p: Array = []
                for p in party:
                    if int(p["id"]) != int(cmd["hero_id"]): next_p.append(p)
                party = next_p
        elif op == "SET_PARTY":
            var new_p: Array = []
            for hid in cmd.get("hero_ids", []):
                if int(hid) > 0: new_p.append(_create_hero(int(hid)))
            if not new_p.is_empty(): party = new_p
        elif op == "SET_LEADER":
            var lid := int(cmd["hero_id"])
            for i in range(party.size()):
                if int(party[i]["id"]) == lid and i > 0:
                    var h: Dictionary = party[i]
                    party.remove_at(i)
                    party.push_front(h)
                    break
        elif op == "SET_HERO_GFX":
            var shid := int(cmd.get("hero_id", 1))
            var spid := int(cmd.get("sprite_id", 0))
            for h in system_data.get("heroes", []):
                if int(h["sprite_id"]) == spid:
                    hero_gfx_override[shid] = String(h["sprite_file"])
                    break
            var sfc := int(cmd.get("facing", 255))
            if sfc <= 3: player_facing = sfc
        elif op == "HIDE_HERO":
            hero_visible = false
        elif op == "SHOW_HERO":
            hero_visible = true
        elif op == "TOGGLE_HERO":
            hero_visible = not hero_visible
        elif op == "SET_HERO_FACING":
            var fc := int(cmd.get("facing", 2))
            if fc <= 3: player_facing = fc
        elif op == "STEP_HERO":
            var sd := int(cmd.get("dir", 2))
            var steps := int(cmd.get("steps", 1))
            if sd >= 0 and sd <= 3:
                player_facing = sd
                player_pos += PS1_DIRS[sd] * steps
        elif op == "MOVE_PARTY_TO":
            player_pos = Vector2i(int(cmd["x"]), int(cmd["y"]))
        elif op == "MOVE_SELF":
            var ev_obj: Dictionary = frame.get("event", {})
            if not ev_obj.is_empty():
                var eidx := _get_ev_idx(ev_obj)
                var d := int(cmd.get("dir", 2))
                var stp := int(cmd.get("steps", 1))
                if ev_runtime.has(eidx) and d >= 0 and d <= 3:
                    ev_runtime[eidx]["x"] = int(ev_runtime[eidx]["x"]) + PS1_DIRS[d].x * stp
                    ev_runtime[eidx]["y"] = int(ev_runtime[eidx]["y"]) + PS1_DIRS[d].y * stp
                    ev_runtime[eidx]["facing"] = d
        elif op == "MOVE_EVENT_TO":
            var ev_obj2: Dictionary = frame.get("event", {})
            if not ev_obj2.is_empty():
                var eidx2 := _get_ev_idx(ev_obj2)
                if ev_runtime.has(eidx2):
                    ev_runtime[eidx2]["x"] = int(cmd["x"])
                    ev_runtime[eidx2]["y"] = int(cmd["y"])
        elif op == "SET_EVENT_GFX":
            var ev_obj3: Dictionary = frame.get("event", {})
            if not ev_obj3.is_empty():
                var eidx3 := _get_ev_idx(ev_obj3)
                if ev_runtime.has(eidx3):
                    ev_runtime[eidx3]["gfx_file"] = String(cmd.get("sprite_file", ""))
                    ev_runtime[eidx3]["sprite_type"] = String(cmd.get("sprite_type", "none"))
                    ev_runtime[eidx3]["facing"] = int(cmd.get("facing", 2))
        elif op == "SET_SCREEN_TINT" or op == "FADE_SCREEN_TINT":
            screen_tint = Color(float(cmd.get("r", 128)) / 255.0, float(cmd.get("g", 128)) / 255.0, float(cmd.get("b", 128)) / 255.0, 1.0)
        elif op == "FADE_OUT":
            screen_tint = Color(0, 0, 0, 1)
        elif op == "RESTORE_SCREEN":
            screen_tint = Color(0.5, 0.5, 0.5, 1)
        elif op == "SCREEN_FLASH" or op == "FLASH_BRIEF":
            flash_timer = 0.18
        elif op == "BATTLE" or op == "BOSS_BATTLE":
            _start_battle(cmd.get("monster_ids", [1]), int(cmd.get("bg_id", 1)), bool(cmd.get("no_flee", false)))
            break
        elif op == "SHOP" or op == "EQUIP_SHOP":
            shop_state = {"item_ids": cmd.get("item_ids", []), "cursor": 0}
            screen_mode = "shop"
            break
        elif op == "OPEN_SAVE_MENU":
            screen_mode = "save"
            break
        elif op == "PLAY_CREDITS":
            screen_mode = "credits"
            break
        elif op == "GAME_OVER":
            screen_mode = "gameover"
            break
    queue_redraw()

func _advance_dialogue(idx: int) -> void:
    if dialogue_queue.is_empty(): return
    var cur: Dictionary = dialogue_queue.pop_front()
    if cur.has("choices") and cur.has("frame"):
        var bi: Array = cur.get("branch_indices", [])
        if idx >= 0 and idx < bi.size():
            cur["frame"]["pc"] = int(bi[idx])
    _pump_script()
    queue_redraw()

func _perform_save() -> void:
    var sf := FileAccess.open("user://save_slot_0.json", FileAccess.WRITE)
    if sf:
        sf.store_string(JSON.stringify({"map_id": current_map_id, "x": player_pos.x, "y": player_pos.y, "facing": player_facing, "gold": gold, "switches": switches, "inventory": inventory}))
    screen_mode = "map"
    _pump_script()
    queue_redraw()

func _buy_selected_shop_item() -> void:
    var ids: Array = shop_state.get("item_ids", [])
    var cur := int(shop_state.get("cursor", 0))
    if cur >= 0 and cur < ids.size():
        var iid := int(ids[cur])
        for it in system_data.get("items", []):
            if int(it["id"]) == iid and gold >= int(it["price"]):
                gold -= int(it["price"])
                inventory[iid] = int(inventory.get(iid, 0)) + 1
                break
    queue_redraw()

func _start_battle(mids: Array, bg_id: int, no_flee: bool) -> void:
    var enemies: Array = []
    for mid in mids:
        for m in system_data.get("monsters", []):
            if int(m["id"]) == int(mid):
                enemies.append({"mon": m, "hp": int(m["hp"]), "maxHp": int(m["hp"])})
                break
    if enemies.is_empty(): return
    battle_state = {"enemies": enemies, "bg_id": bg_id, "no_flee": no_flee, "victory": false, "log": ["Enemy blocks your path!"]}
    screen_mode = "battle"
    queue_redraw()

func _battle_action(kind: String) -> void:
    if bool(battle_state.get("victory", false)) or kind == "done":
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    if kind == "flee" and not bool(battle_state.get("no_flee", false)):
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    var enemies: Array = battle_state.get("enemies", [])
    var target: Dictionary = {}
    for e in enemies:
        if int(e["hp"]) > 0:
            target = e; break
    if not target.is_empty():
        if kind == "attack" or kind == "juke":
            var dmg := 24 if kind == "juke" else 16
            target["hp"] = maxi(0, int(target["hp"]) - dmg)
            battle_state["log"] = ["Dealt %d damage to %s!" % [dmg, target["mon"]["name"]]]
        elif kind == "heal":
            for p in party: p["hp"] = p["maxHp"]
            battle_state["log"] = ["Party HP restored!"]
    var any_alive := false
    for e in enemies:
        if int(e["hp"]) > 0: any_alive = true
    if not any_alive:
        battle_state["victory"] = true
        for e in enemies: gold += int(e["mon"]["gold"])
        battle_state["log"] = ["Victory! Press Enter/Space to continue."]
    queue_redraw()

# --- RENDERING ---
func _draw() -> void:
    var view_off := Vector2(16, 52) if editor_mode else Vector2(20, 56)
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.05, 0.06, 0.08, 1.0))

    if not editor_mode and screen_mode == "title":
        var tt := _get_tex("backgrounds/background_00_custom_title.png")
        if tt: draw_texture_rect(tt, Rect2(view_off, Vector2(VIEW_W, VIEW_H)), false)
        draw_rect(Rect2(view_off + Vector2(96, 260), Vector2(384, 120)), Color(0, 0, 0, 0.78))
        var font := ThemeDB.fallback_font
        draw_string(font, view_off + Vector2(180, 295), "- W A R R I O R -", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.GOLD)
        draw_string(font, view_off + Vector2(120, 330), "Press ENTER / Click to Start  |  F5 = Map & Event Editor", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.CYAN)
        return

    if not editor_mode and screen_mode == "credits":
        draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(0.02, 0.02, 0.04, 1))
        var f := ThemeDB.fallback_font
        draw_string(f, view_off + Vector2(160, 140), "- W A R R I O R -  CREDITS", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.GOLD)
        draw_string(f, view_off + Vector2(110, 190), "molasses prod. • Colby Shenkle • James Coburn • Matt Olsen", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
        draw_string(f, view_off + Vector2(170, 250), "[Press ENTER to Return to Title]", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.CYAN)
        return

    if not editor_mode and screen_mode == "battle":
        var bg_id := int(battle_state.get("bg_id", 1))
        var bgt := _get_tex("backgrounds/background_%02d.png" % clampi(bg_id, 1, 10))
        if bgt: draw_texture_rect(bgt, Rect2(view_off, Vector2(VIEW_W, 280)), false)
        for e in battle_state.get("enemies", []):
            if int(e["hp"]) > 0:
                var mt := _get_tex("monsters/" + String(e["mon"]["sprite_file"]))
                if mt: draw_texture_rect(mt, Rect2(view_off + Vector2(220, 80), mt.get_size() * 1.4), false)
                break
        draw_rect(Rect2(view_off + Vector2(0, 280), Vector2(VIEW_W, 128)), Color(0.06, 0.08, 0.14, 1))
        var f := ThemeDB.fallback_font
        var logs: Array = battle_state.get("log", [])
        if not logs.is_empty():
            draw_string(f, view_off + Vector2(20, 320), String(logs[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
        draw_string(f, view_off + Vector2(20, 370), "[1] Attack   [2] Juke   [3] Heal   [4] Flee", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
        return

    if current_map.is_empty():
        return

    var w := int(current_map["width"])
    var h := int(current_map["height"])
    var l1: Array = current_map["layer1"]
    var l2: Array = current_map["layer2"]
    var pass_grid: Array = current_map.get("passable", [])
    var atlas := _get_tex("tilesets/" + String(current_map["tileset_atlas"]))
    var gl2_atlas := _get_tex("tilesets/" + String(system_data.get("global_l2_atlas", "tileset_global_l2.png")))
    var sub_atlas: Texture2D = null
    if int(current_map.get("sub_mode", 0)) == 1 and current_map.get("sub_tileset_file") != null:
        sub_atlas = _get_tex("tilesets/" + String(current_map["sub_tileset_file"]))
    var sub_map: Variant = current_map.get("sub_tile_map", null)

    var cam := edit_cam if editor_mode else Vector2i(
        clampi(player_pos.x - VIEW_COLS / 2, 0, maxi(0, w - VIEW_COLS)),
        clampi(player_pos.y - VIEW_ROWS / 2, 0, maxi(0, h - VIEW_ROWS))
    )

    for ry in range(VIEW_ROWS):
        var my := cam.y + ry
        if my >= h: continue
        for rx in range(VIEW_COLS):
            var mx := cam.x + rx
            if mx >= w: continue
            var dp := view_off + Vector2(rx * 24, ry * 24)
            if sub_atlas != null and typeof(sub_map) == TYPE_ARRAY:
                var stid := int(sub_map[(mx % 13) + (my % 10) * 13])
                _draw_atlas_tile(sub_atlas, stid, dp)
            var t1 := int(l1[my][mx])
            if int(current_map.get("sub_mode", 0)) != 1 or t1 != 0:
                _draw_atlas_tile(atlas, t1, dp)
            var t2 := int(l2[my][mx])
            if t2 >= 0:
                _draw_atlas_tile(gl2_atlas if t2 < 200 else atlas, t2, dp)
            if editor_mode and edit_show_collision and my < pass_grid.size() and int(pass_grid[my][mx]) == 0:
                draw_rect(Rect2(dp, Vector2(24, 24)), Color(0.9, 0.2, 0.2, 0.35))

    # Draw Events
    var events: Array = current_map.get("events", [])
    for idx in range(events.size()):
        var ev: Dictionary = events[idx]
        var epos := Vector2i(int(ev["x"]), int(ev["y"])) if editor_mode else _get_ev_pos(ev, idx)
        if epos.x < cam.x or epos.x >= cam.x + VIEW_COLS or epos.y < cam.y or epos.y >= cam.y + VIEW_ROWS:
            continue
        var dp := view_off + Vector2((epos.x - cam.x) * 24, (epos.y - cam.y) * 24)
        if not editor_mode and ev_runtime.has(idx) and bool(ev_runtime[idx]["hidden"]):
            continue
        var pg := _get_active_page(ev)
        if pg.is_empty() and editor_mode and not ev.get("pages", []).is_empty():
            pg = ev["pages"][ev["pages"].size() - 1]
        if not pg.is_empty():
            var stype := String(pg.get("sprite_type", "none"))
            var sfile := String(pg.get("sprite_file", "")) if pg.get("sprite_file") != null else ""
            if not editor_mode and ev_runtime.has(idx) and String(ev_runtime[idx]["sprite_type"]) != "":
                stype = String(ev_runtime[idx]["sprite_type"])
                sfile = String(ev_runtime[idx]["gfx_file"])
            if stype != "none" and sfile != "":
                var stex := _get_tex("sprites/" + sfile)
                if stex:
                    if stype == "builtin_char" or stype == "custom_char":
                        _draw_char(stex, 1, int(ev_runtime.get(idx, {}).get("facing", 2)), dp + Vector2(0, -8))
                    else:
                        draw_texture(stex, dp + Vector2(0, -(stex.get_height() - 24)))
        if editor_mode:
            var sel := (edit_target_mode == "event" and idx == edit_event_idx)
            draw_rect(Rect2(dp + Vector2(1, 1), Vector2(22, 22)), Color.CYAN if sel else Color(1, 0.82, 0.25, 0.9), false, 2.0 if sel else 1.0)

    # Draw Player
    if not editor_mode and hero_visible and not party.is_empty():
        var lead_id := int(party[0]["id"])
        var pfile := String(hero_gfx_override.get(lead_id, party[0]["sprite_file"]))
        var ptex := _get_tex("sprites/" + pfile)
        var pp := view_off + Vector2((player_pos.x - cam.x) * 24, (player_pos.y - cam.y) * 24 - 8)
        if ptex:
            _draw_char(ptex, anim_frame % 3, player_facing, pp)

    # Tint & flash
    if not editor_mode:
        if screen_tint.r == 0.0 and screen_tint.g == 0.0 and screen_tint.b == 0.0:
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color.BLACK)
        elif not is_equal_approx(screen_tint.r, 0.5) or not is_equal_approx(screen_tint.g, 0.5) or not is_equal_approx(screen_tint.b, 0.5):
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(screen_tint.r, screen_tint.g, screen_tint.b, 0.45))
        if flash_timer > 0.0:
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(1, 1, 1, 0.65))

    # Play mode dialogue / shop / save HUD & Right Status Panel
    var f := ThemeDB.fallback_font
    if not editor_mode:
        # Right-side status HUD (x=612..1260)
        var hud_pos := Vector2(612, 56)
        draw_rect(Rect2(hud_pos, Vector2(648, 408)), Color(0.08, 0.10, 0.15, 0.94))
        draw_rect(Rect2(hud_pos, Vector2(648, 408)), Color(0.24, 0.29, 0.40, 1.0), false, 1.5)
        draw_string(f, hud_pos + Vector2(14, 24), "MAP #%02d: %s   Pos (%d, %d)   Change: %d" % [current_map_id, String(current_map.get("name", "")), player_pos.x, player_pos.y, gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
        var py := 54
        for p in party:
            draw_string(f, hud_pos + Vector2(14, py), "%s (%s) Lv.%d   HP %d/%d   MP %d/%d   EXP %d" % [String(p["name"]), String(p["class_name"]), int(p["level"]), int(p["hp"]), int(p["maxHp"]), int(p["mp"]), int(p["maxMp"]), int(p["exp"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
            py += 20
        var inv_items: Array[String] = []
        for k in inventory.keys():
            if int(inventory[k]) > 0:
                inv_items.append("#%d x%d" % [int(k), int(inventory[k])])
        draw_string(f, hud_pos + Vector2(14, 160), "Stuff: %s" % (", ".join(inv_items.slice(0, 8)) if not inv_items.is_empty() else "Empty"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.85, 0.98))
        var active_sw: Array[String] = []
        for sk in switches.keys():
            if bool(switches[sk]): active_sw.append(str(sk))
        draw_string(f, hud_pos + Vector2(14, 186), "Active Switches: %s" % (", ".join(active_sw.slice(0, 16)) if not active_sw.is_empty() else "None"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.88, 0.72))
        draw_string(f, hud_pos + Vector2(14, 224), "Controls: Arrows/WASD = Move  |  Enter/Space = Action  |  F5 = Map & Event Editor", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.65, 0.72, 0.84))

        if screen_mode == "shop":
            draw_rect(Rect2(view_off + Vector2(36, 36), Vector2(VIEW_W - 72, 330)), Color(0.05, 0.07, 0.14, 0.95))
            draw_string(f, view_off + Vector2(54, 64), "SHOP (Change: %d) — Up/Down + Enter, Esc Exit:" % gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
            var ids: Array = shop_state.get("item_ids", [])
            for i in range(mini(8, ids.size())):
                var iid := int(ids[i])
                var iname := "Item #%d" % iid
                var iprice := 0
                for it in system_data.get("items", []):
                    if int(it["id"]) == iid: iname = String(it["name"]); iprice = int(it["price"]); break
                var ccol := Color.CYAN if i == int(shop_state.get("cursor", 0)) else Color.WHITE
                draw_string(f, view_off + Vector2(64, 94 + i * 28), "%s%s (%d)" % [("▶ " if i == int(shop_state.get("cursor", 0)) else "  "), iname, iprice], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ccol)
        elif screen_mode == "save":
            draw_rect(Rect2(view_off + Vector2(96, 120), Vector2(384, 140)), Color(0.05, 0.08, 0.16, 0.95))
            draw_string(f, view_off + Vector2(130, 175), "Save Progress? [Enter = Save, Esc = Cancel]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.GOLD)
        elif not dialogue_queue.is_empty():
            var cur: Dictionary = dialogue_queue[0]
            var by := 140 if (int(cur.get("style", 0)) == 4 and screen_tint.r == 0.0) else 252
            draw_rect(Rect2(view_off + Vector2(18, by), Vector2(VIEW_W - 36, 146)), Color(0.04, 0.06, 0.12, 0.94))
            draw_rect(Rect2(view_off + Vector2(18, by), Vector2(VIEW_W - 36, 146)), Color(0.82, 0.85, 0.92), false, 2.0)
            if cur.has("text"):
                var lines := String(cur["text"]).split("\n")
                for i in range(mini(6, lines.size())):
                    draw_string(f, view_off + Vector2(32, by + 26 + i * 19), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
            elif cur.has("choices"):
                var chs: Array = cur["choices"]
                for i in range(chs.size()):
                    var col := Color.GOLD if i == choice_cursor else Color.WHITE
                    draw_string(f, view_off + Vector2(40, by + 34 + i * 24), "%s%d. %s" % [("▶ " if i == choice_cursor else "  "), i + 1, String(chs[i])], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)
    else:
        draw_string(f, view_off + Vector2(8, VIEW_H + 22), "Map #%d %s (%dx%d) • Camera (%d,%d) • Arrows/WASD = Pan Viewport • Left-Click = Apply Tool" % [current_map_id, String(current_map.get("name", "")), w, h, cam.x, cam.y], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.7, 0.85, 1.0))

func _draw_atlas_tile(tex: Texture2D, tid: int, pos: Vector2) -> void:
    if tex == null or tid < 0: return
    var sx := (tid % 10) * 24
    var sy := (tid / 10) * 24
    if sy + 24 <= int(tex.get_height()):
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 24)), Rect2(sx, sy, 24, 24))

func _draw_char(tex: Texture2D, fcol: int, facing: int, pos: Vector2) -> void:
    var sx := (fcol % 3) * 24
    if facing == 1:
        draw_set_transform(pos + Vector2(24, 0), 0.0, Vector2(-1.0, 1.0))
        draw_texture_rect_region(tex, Rect2(Vector2.ZERO, Vector2(24, 32)), Rect2(sx, 32, 24, 32))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    else:
        var sy := 64 if facing == 0 else (32 if facing == 3 else 0)
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 32)), Rect2(sx, sy, 24, 32))

# ==============================================================================
# VISUAL EDITOR UI & HANDLERS (TILE PICKER, MAP PAINTER, EVENT & INTRO EDITOR)
# ==============================================================================
func _build_ui() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)

    top_bar = PanelContainer.new()
    top_bar.position = Vector2(8, 6)
    top_bar.size = Vector2(1264, 40)
    ui_layer.add_child(top_bar)
    var hbox := HBoxContainer.new()
    hbox.add_theme_constant_override("separation", 8)
    top_bar.add_child(hbox)

    btn_mode_toggle = Button.new()
    btn_mode_toggle.text = "Edit Mode (F5)"
    btn_mode_toggle.pressed.connect(_toggle_editor_mode)
    hbox.add_child(btn_mode_toggle)

    opt_map_select = OptionButton.new()
    for m in system_data.get("map_directory", []):
        opt_map_select.add_item("#%02d %s" % [int(m["map_id"]), String(m["name"])], int(m["map_id"]))
    opt_map_select.item_selected.connect(_on_map_selected)
    hbox.add_child(opt_map_select)

    opt_tool_select = OptionButton.new()
    opt_tool_select.add_item("Paint L1", 0)
    opt_tool_select.add_item("Paint L2", 1)
    opt_tool_select.add_item("Erase L2", 2)
    opt_tool_select.add_item("Pick Tile", 3)
    opt_tool_select.add_item("Select Event", 4)
    opt_tool_select.item_selected.connect(func(i): edit_tool = ["paint_l1", "paint_l2", "erase_l2", "pick", "select_ev"][i])
    hbox.add_child(opt_tool_select)

    chk_collision = CheckBox.new()
    chk_collision.text = "Show Collision"
    chk_collision.button_pressed = true
    chk_collision.toggled.connect(func(v): edit_show_collision = v; queue_redraw())
    hbox.add_child(chk_collision)

    btn_save_map = Button.new()
    btn_save_map.text = "Save Map JSON"
    btn_save_map.pressed.connect(_save_current_map_json)
    hbox.add_child(btn_save_map)

    lbl_status = Label.new()
    lbl_status.text = "Play Mode • F5 switches between Play & Editor"
    hbox.add_child(lbl_status)

    # Right Dock for Editor
    right_dock = PanelContainer.new()
    right_dock.position = Vector2(604, 52)
    right_dock.size = Vector2(668, 696)
    ui_layer.add_child(right_dock)

    dock_tabs = TabContainer.new()
    right_dock.add_child(dock_tabs)

    # TAB 1: TILE PICKER
    var tp_box := VBoxContainer.new()
    tp_box.name = "Tile Picker"
    dock_tabs.add_child(tp_box)

    var tp_top := HBoxContainer.new()
    tp_box.add_child(tp_top)
    opt_picker_src = OptionButton.new()
    opt_picker_src.add_item("Primary Tileset (L1 & L2 >= 200)", 0)
    opt_picker_src.add_item("Global L2 Objects (1..193)", 1)
    opt_picker_src.item_selected.connect(func(i):
        edit_picker_source = "primary" if i == 0 else "global_l2"
        if edit_picker_source == "global_l2":
            edit_tool = "paint_l2"; opt_tool_select.select(1)
        _update_picker_size()
        picker_ctrl.queue_redraw()
    )
    tp_top.add_child(opt_picker_src)
    lbl_tile_info = Label.new()
    lbl_tile_info.text = "Selected Tile: 214"
    tp_top.add_child(lbl_tile_info)

    picker_scroll = ScrollContainer.new()
    picker_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    picker_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tp_box.add_child(picker_scroll)
    picker_ctrl = Control.new()
    picker_ctrl.custom_minimum_size = Vector2(480, 1440)
    picker_ctrl.draw.connect(_on_picker_draw)
    picker_ctrl.gui_input.connect(_on_picker_gui_input)
    picker_scroll.add_child(picker_ctrl)

    # TAB 2: EVENTS & INTRO EDITOR
    var ev_scroll := ScrollContainer.new()
    ev_scroll.name = "Events & Intro"
    dock_tabs.add_child(ev_scroll)
    var ev_box := VBoxContainer.new()
    ev_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ev_box.add_theme_constant_override("separation", 6)
    ev_scroll.add_child(ev_box)

    var row_tgt := HBoxContainer.new()
    ev_box.add_child(row_tgt)
    opt_ev_target = OptionButton.new()
    opt_ev_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    opt_ev_target.item_selected.connect(_on_target_selected)
    row_tgt.add_child(opt_ev_target)
    spin_ev_x = SpinBox.new(); spin_ev_x.max_value = 255; spin_ev_x.prefix = "X:"; row_tgt.add_child(spin_ev_x)
    spin_ev_y = SpinBox.new(); spin_ev_y.max_value = 255; spin_ev_y.prefix = "Y:"; row_tgt.add_child(spin_ev_y)
    btn_new_ev = Button.new(); btn_new_ev.text = "+Event"
    btn_new_ev.pressed.connect(_add_new_event)
    row_tgt.add_child(btn_new_ev)
    btn_del_ev = Button.new(); btn_del_ev.text = "Del Event"
    btn_del_ev.pressed.connect(_delete_selected_event)
    row_tgt.add_child(btn_del_ev)

    var lbl_p := Label.new(); lbl_p.text = "Pages (Checked TOP P0 to BOTTOM — First matching page runs):"; ev_box.add_child(lbl_p)
    page_list = ItemList.new(); page_list.custom_minimum_size = Vector2(0, 96)
    page_list.item_selected.connect(func(i): edit_page_idx = i; _populate_page_fields())
    ev_box.add_child(page_list)

    var row_pbtn := HBoxContainer.new(); ev_box.add_child(row_pbtn)
    btn_pg_up = Button.new(); btn_pg_up.text = "Page Up"; btn_pg_up.pressed.connect(func(): _move_page(-1)); row_pbtn.add_child(btn_pg_up)
    btn_pg_dn = Button.new(); btn_pg_dn.text = "Page Down"; btn_pg_dn.pressed.connect(func(): _move_page(1)); row_pbtn.add_child(btn_pg_dn)
    btn_pg_add = Button.new(); btn_pg_add.text = "+Add Page"; btn_pg_add.pressed.connect(_add_page); row_pbtn.add_child(btn_pg_add)
    btn_pg_del = Button.new(); btn_pg_del.text = "Del Page"; btn_pg_del.pressed.connect(_delete_page); row_pbtn.add_child(btn_pg_del)

    var row_props := HBoxContainer.new(); ev_box.add_child(row_props)
    opt_spr_type = OptionButton.new()
    for st in ["none", "builtin_char", "custom_char", "map_object"]: opt_spr_type.add_item(st)
    row_props.add_child(opt_spr_type)
    spin_spr_id = SpinBox.new(); spin_spr_id.max_value = 255; row_props.add_child(spin_spr_id)
    opt_trig = OptionButton.new()
    opt_trig.add_item("Auto/Called (0x78)", 0x78)
    opt_trig.add_item("Action Key (0x79)", 0x79)
    opt_trig.add_item("Touch/Bump (0x7A)", 0x7A)
    opt_trig.add_item("Step Floor (0x7C)", 0x7C)
    row_props.add_child(opt_trig)
    var btn_apply_props := Button.new(); btn_apply_props.text = "Apply Props"; btn_apply_props.pressed.connect(_apply_page_props); row_props.add_child(btn_apply_props)

    var lbl_c := Label.new(); lbl_c.text = "Conditions:"; ev_box.add_child(lbl_c)
    cond_list = ItemList.new(); cond_list.custom_minimum_size = Vector2(0, 68); ev_box.add_child(cond_list)
    var row_cbtn := HBoxContainer.new(); ev_box.add_child(row_cbtn)
    opt_cond_type = OptionButton.new()
    for ct in ["switch_on", "switch_off", "has_item", "not_has_item", "hero_in_party", "hero_not_in_party", "gold_gte", "gold_lt"]:
        opt_cond_type.add_item(ct)
    row_cbtn.add_child(opt_cond_type)
    spin_cond_val = SpinBox.new(); spin_cond_val.max_value = 65535; row_cbtn.add_child(spin_cond_val)
    var btn_cadd := Button.new(); btn_cadd.text = "+Add Cond"; btn_cadd.pressed.connect(_add_condition); row_cbtn.add_child(btn_cadd)
    var btn_cdel := Button.new(); btn_cdel.text = "Del Cond"; btn_cdel.pressed.connect(_del_condition); row_cbtn.add_child(btn_cdel)

    var lbl_cmd := Label.new(); lbl_cmd.text = "Commands:"; ev_box.add_child(lbl_cmd)
    cmd_list = ItemList.new(); cmd_list.custom_minimum_size = Vector2(0, 125)
    cmd_list.item_selected.connect(_on_cmd_selected)
    ev_box.add_child(cmd_list)

    var row_cmdb := HBoxContainer.new(); ev_box.add_child(row_cmdb)
    var btn_cup := Button.new(); btn_cup.text = "Cmd Up"; btn_cup.pressed.connect(func(): _move_cmd(-1)); row_cmdb.add_child(btn_cup)
    var btn_cdn := Button.new(); btn_cdn.text = "Cmd Down"; btn_cdn.pressed.connect(func(): _move_cmd(1)); row_cmdb.add_child(btn_cdn)
    var btn_cnew := Button.new(); btn_cnew.text = "+Add Cmd"; btn_cnew.pressed.connect(_add_cmd); row_cmdb.add_child(btn_cnew)
    var btn_cdl := Button.new(); btn_cdl.text = "Del Cmd"; btn_cdl.pressed.connect(_del_cmd); row_cmdb.add_child(btn_cdl)
    var btn_capply := Button.new(); btn_capply.text = "Apply Cmd Edit"; btn_capply.pressed.connect(_apply_cmd_edit); row_cmdb.add_child(btn_capply)

    var row_ce := HBoxContainer.new(); ev_box.add_child(row_ce)
    opt_cmd_op = OptionButton.new()
    for opname in ["MESSAGE", "CHOICE_YES_NO", "SET_SWITCH", "CLEAR_SWITCH", "TELEPORT", "CALL_EVENT", "GIVE_ITEM", "TAKE_ITEM", "CHANGE_GOLD", "SHOW_HERO", "HIDE_HERO", "SET_HERO_FACING", "STEP_HERO", "MOVE_PARTY_TO", "SET_SCREEN_TINT", "FADE_SCREEN_TINT", "WAIT", "BATTLE", "PLAY_BGM", "PLAY_SFX", "PLAY_CREDITS", "OPEN_SAVE_MENU", "END_BRANCH", "ELSE_BRANCH"]:
        opt_cmd_op.add_item(opname)
    row_ce.add_child(opt_cmd_op)
    spin_arg1 = SpinBox.new(); spin_arg1.max_value = 9999; spin_arg1.prefix = "A1:"; row_ce.add_child(spin_arg1)
    spin_arg2 = SpinBox.new(); spin_arg2.max_value = 9999; spin_arg2.prefix = "A2:"; row_ce.add_child(spin_arg2)
    spin_arg3 = SpinBox.new(); spin_arg3.max_value = 9999; spin_arg3.prefix = "A3:"; row_ce.add_child(spin_arg3)

    txt_cmd_msg = TextEdit.new(); txt_cmd_msg.custom_minimum_size = Vector2(0, 62); ev_box.add_child(txt_cmd_msg)

func _sync_editor_ui_visibility() -> void:
    btn_mode_toggle.text = "Play Mode (F5)" if editor_mode else "Edit Mode (F5)"
    opt_tool_select.visible = editor_mode
    chk_collision.visible = editor_mode
    btn_save_map.visible = editor_mode
    right_dock.visible = editor_mode
    lbl_status.text = ("EDIT MODE • Drag/Click Map or Pick Tiles/Events" if editor_mode else "PLAY MODE • F5 opens Map/Tile/Event Editor")

func _toggle_editor_mode() -> void:
    editor_mode = not editor_mode
    _sync_editor_ui_visibility()
    if editor_mode:
        var w := int(current_map.get("width", 24))
        var h := int(current_map.get("height", 20))
        edit_cam = Vector2i(clampi(player_pos.x - VIEW_COLS / 2, 0, maxi(0, w - VIEW_COLS)), clampi(player_pos.y - VIEW_ROWS / 2, 0, maxi(0, h - VIEW_ROWS)))
        _refresh_editor_for_map()
    queue_redraw()

func _on_map_selected(idx: int) -> void:
    var mid := opt_map_select.get_item_id(idx)
    var md := _get_map_dict(mid)
    var mw := int(md.get("width", 24))
    var mh := int(md.get("height", 20))
    var sp := Vector2i(18, 21) if mid == 1 else (Vector2i(59, 51) if mid == 2 else Vector2i(mw / 2, mh / 2))
    load_map(mid, sp, 2, not editor_mode)
    if editor_mode:
        edit_cam = Vector2i(clampi(sp.x - VIEW_COLS / 2, 0, maxi(0, mw - VIEW_COLS)), clampi(sp.y - VIEW_ROWS / 2, 0, maxi(0, mh - VIEW_ROWS)))
        queue_redraw()

func _refresh_editor_for_map() -> void:
    if not opt_ev_target: return
    opt_ev_target.clear()
    opt_ev_target.add_item("Map Intro Event (pt_records)", 0)
    for ev in current_map.get("events", []):
        opt_ev_target.add_item("Event #%d @ (%d,%d)" % [int(ev["event_id"]), int(ev["x"]), int(ev["y"])], int(ev["event_id"]) + 100)
    edit_target_mode = "intro"
    edit_event_idx = -1
    edit_page_idx = 0
    _update_picker_size()
    if picker_ctrl: picker_ctrl.queue_redraw()
    _populate_pages_list()

func _update_picker_size() -> void:
    if not picker_ctrl or current_map.is_empty(): return
    var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if edit_picker_source == "global_l2" else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
    var tex := _get_tex("tilesets/" + tpath)
    var th := int(tex.get_height()) if tex else 480
    picker_ctrl.custom_minimum_size = Vector2(480, th * 2)

func _on_picker_draw() -> void:
    if current_map.is_empty(): return
    var is_gl2 := (edit_picker_source == "global_l2")
    var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if is_gl2 else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
    var tex := _get_tex("tilesets/" + tpath)
    if tex == null: return
    picker_ctrl.draw_rect(Rect2(Vector2.ZERO, picker_ctrl.size), Color(0.08, 0.09, 0.12, 1))
    picker_ctrl.draw_texture_rect(tex, Rect2(Vector2.ZERO, tex.get_size() * 2.0), false)
    var rows := int(tex.get_height()) / 24
    var font := ThemeDB.fallback_font
    var pm: Array = system_data.get("global_l2_pass_meta", []) if is_gl2 else current_map.get("pass_meta", [])
    var c1 := int(current_map.get("c1", 200))
    var c2 := int(current_map.get("c2", 200))
    for r in range(rows):
        for c in range(10):
            var tid := r * 10 + c
            if is_gl2 and tid >= pm.size(): continue
            var rect := Rect2(c * 48, r * 48, 48, 48)
            picker_ctrl.draw_rect(rect, Color(1, 1, 1, 0.14), false, 1.0)
            var pidx := tid if (is_gl2 or tid < c1) else (c1 + (tid - c2))
            var pbyte := int(pm[pidx]) if (pidx >= 0 and pidx < pm.size()) else 0
            if (pbyte & 0x80) != 0:
                picker_ctrl.draw_string(font, rect.position + Vector2(35, 13), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 0.35, 0.35, 0.85))
            picker_ctrl.draw_string(font, rect.position + Vector2(2, 44), str(tid), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.9, 0.5, 0.8))
            if tid == edit_selected_tid:
                picker_ctrl.draw_rect(rect, Color.CYAN, false, 3.0)

func _on_picker_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var col := int(event.position.x / 48.0)
        var row := int(event.position.y / 48.0)
        if col < 0 or col >= 10 or row < 0: return
        var is_gl2 := (edit_picker_source == "global_l2")
        var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if is_gl2 else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
        var tex := _get_tex("tilesets/" + tpath)
        var max_rows := (int(tex.get_height()) / 24) if tex else 60
        if row >= max_rows: return
        var tid := row * 10 + col
        var gl2_pm: Array = system_data.get("global_l2_pass_meta", [])
        if is_gl2 and tid >= gl2_pm.size(): return
        edit_selected_tid = tid
        var c1 := int(current_map.get("c1", 200))
        if is_gl2 or tid >= 200:
            edit_tool = "paint_l2"; opt_tool_select.select(1)
        elif tid < c1:
            edit_tool = "paint_l1"; opt_tool_select.select(0)
        lbl_tile_info.text = "Tile #%d (%s)" % [tid, ("Global L2" if is_gl2 else ("Primary L2" if tid >= 200 else "Primary L1"))]
        picker_ctrl.queue_redraw()

func _handle_editor_input(event: InputEvent) -> void:
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if event.is_action_pressed("ui_up"): edit_cam.y = maxi(0, edit_cam.y - 2); queue_redraw(); return
    elif event.is_action_pressed("ui_down"): edit_cam.y = mini(maxi(0, h - VIEW_ROWS), edit_cam.y + 2); queue_redraw(); return
    elif event.is_action_pressed("ui_left"): edit_cam.x = maxi(0, edit_cam.x - 2); queue_redraw(); return
    elif event.is_action_pressed("ui_right"): edit_cam.x = mini(maxi(0, w - VIEW_COLS), edit_cam.x + 2); queue_redraw(); return

    var view_rect := Rect2(Vector2(16, 52), Vector2(VIEW_W, VIEW_H))
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        edit_is_dragging = event.pressed and view_rect.has_point(event.position)
        if edit_is_dragging:
            _apply_map_tool_at(event.position)
    elif event is InputEventMouseMotion and edit_is_dragging and view_rect.has_point(event.position):
        _apply_map_tool_at(event.position)

func _apply_map_tool_at(mpos: Vector2) -> void:
    var tx := edit_cam.x + int((mpos.x - 16.0) / 24.0)
    var ty := edit_cam.y + int((mpos.y - 52.0) / 24.0)
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if tx < 0 or ty < 0 or tx >= w or ty >= h: return

    if edit_tool == "paint_l1":
        current_map["layer1"][ty][tx] = edit_selected_tid
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Painted L1 (%d,%d) = %d" % [tx, ty, edit_selected_tid]
    elif edit_tool == "paint_l2":
        current_map["layer2"][ty][tx] = edit_selected_tid
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Painted L2 (%d,%d) = %d" % [tx, ty, edit_selected_tid]
    elif edit_tool == "erase_l2":
        current_map["layer2"][ty][tx] = -1
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Erased L2 @ (%d,%d)" % [tx, ty]
    elif edit_tool == "pick":
        var t2 := int(current_map["layer2"][ty][tx])
        if t2 >= 0:
            edit_selected_tid = t2
            edit_picker_source = "global_l2" if t2 < 200 else "primary"
            opt_picker_src.select(1 if t2 < 200 else 0)
        else:
            edit_selected_tid = int(current_map["layer1"][ty][tx])
            edit_picker_source = "primary"
            opt_picker_src.select(0)
        lbl_tile_info.text = "Picked Tile #%d" % edit_selected_tid
        _update_picker_size()
        picker_ctrl.queue_redraw()
    elif edit_tool == "select_ev":
        var evs: Array = current_map.get("events", [])
        for i in range(evs.size()):
            if int(evs[i]["x"]) == tx and int(evs[i]["y"]) == ty:
                edit_target_mode = "event"; edit_event_idx = i; edit_page_idx = 0
                opt_ev_target.select(i + 1)
                dock_tabs.current_tab = 1
                _populate_pages_list()
                lbl_status.text = "Selected Event #%d @ (%d,%d)" % [int(evs[i]["event_id"]), tx, ty]
                break
    queue_redraw()

func _recompute_cell_passable(tx: int, ty: int) -> void:
    var pm: Array = current_map.get("pass_meta", [])
    var gl2_pm: Array = system_data.get("global_l2_pass_meta", [])
    var c1 := int(current_map.get("c1", 200))
    var c2 := int(current_map.get("c2", 200))
    var t1 := int(current_map["layer1"][ty][tx])
    var p1 := int(pm[t1]) if (t1 >= 0 and t1 < pm.size()) else 0
    var t2 := int(current_map["layer2"][ty][tx])
    var pass_val := 1 if (p1 & 0x80) == 0 else 0
    if t2 >= 0:
        var p2 := 0
        if t2 < 200:
            p2 = int(gl2_pm[t2]) if t2 < gl2_pm.size() else 0
        else:
            var m2 := c1 + (t2 - c2)
            p2 = int(pm[m2]) if (m2 >= 0 and m2 < pm.size()) else 0
        pass_val = 1 if (((p2 & 0x40) != 0 and (p2 & 0x80) == 0) or ((p1 & 0x80) == 0 and (p2 & 0x80) == 0)) else 0
    current_map["passable"][ty][tx] = pass_val

func _get_active_edit_pages() -> Array:
    if edit_target_mode == "intro":
        if not current_map.has("intro_event"): current_map["intro_event"] = []
        return current_map["intro_event"]
    var evs: Array = current_map.get("events", [])
    if edit_event_idx >= 0 and edit_event_idx < evs.size():
        return evs[edit_event_idx].get("pages", [])
    return []

func _on_target_selected(idx: int) -> void:
    if idx == 0:
        edit_target_mode = "intro"; edit_event_idx = -1
    else:
        edit_target_mode = "event"; edit_event_idx = idx - 1
    edit_page_idx = 0
    _populate_pages_list()

func _populate_pages_list() -> void:
    page_list.clear()
    var is_ev := (edit_target_mode == "event")
    spin_ev_x.visible = is_ev
    spin_ev_y.visible = is_ev
    if is_ev:
        var evs: Array = current_map.get("events", [])
        if edit_event_idx >= 0 and edit_event_idx < evs.size():
            spin_ev_x.value = int(evs[edit_event_idx]["x"])
            spin_ev_y.value = int(evs[edit_event_idx]["y"])
    var pages := _get_active_edit_pages()
    for i in range(pages.size()):
        var pg: Dictionary = pages[i]
        var csum := "%d conds" % pg.get("conditions", []).size() if not pg.get("conditions", []).is_empty() else "Default"
        page_list.add_item("P%d: %s | %s (%d cmds)" % [i, csum, String(pg.get("sprite_type", "none")), pg.get("commands", []).size()])
    if not pages.is_empty():
        edit_page_idx = clampi(edit_page_idx, 0, pages.size() - 1)
        page_list.select(edit_page_idx)
    _populate_page_fields()

func _reindex_pages(pages: Array) -> void:
    for i in range(pages.size()):
        pages[i]["page_index"] = i

func _move_page(delta: int) -> void:
    var pages := _get_active_edit_pages()
    var ni := edit_page_idx + delta
    if ni < 0 or ni >= pages.size(): return
    var tmp: Dictionary = pages[edit_page_idx]
    pages[edit_page_idx] = pages[ni]
    pages[ni] = tmp
    _reindex_pages(pages)
    edit_page_idx = ni
    _populate_pages_list()
    queue_redraw()

func _add_page() -> void:
    var pages := _get_active_edit_pages()
    pages.append({
        "page_index": pages.size(), "gfx_byte": 0x80, "sprite_type": "none", "sprite_id": 0, "sprite_file": null,
        "move_byte": 0, "trigger_byte": 0x79, "extra_byte": 0, "cond_header": 0, "conditions": [],
        "commands": [{"offset": 0, "op": "MESSAGE", "opcode": 16, "style": 0, "lines": ["New event dialogue."], "text": "New event dialogue."}],
        "dialogues": ["New event dialogue."], "bytecode_hex": ""
    })
    edit_page_idx = pages.size() - 1
    _populate_pages_list()

func _delete_page() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx >= 0 and edit_page_idx < pages.size():
        pages.remove_at(edit_page_idx)
        _reindex_pages(pages)
        _populate_pages_list()

func _add_new_event() -> void:
    var evs: Array = current_map.get("events", [])
    var max_id := 0
    for ev in evs: max_id = maxi(max_id, int(ev["event_id"]))
    var new_ev := {
        "event_id": max_id + 1, "x": edit_cam.x + 12, "y": edit_cam.y + 8, "is_clone": false, "flags": 0,
        "pages": [{"page_index": 0, "gfx_byte": 0x81, "sprite_type": "builtin_char", "sprite_id": 1, "sprite_file": "char_builtin_01.png", "move_byte": 0, "trigger_byte": 0x79, "extra_byte": 0, "cond_header": 0, "conditions": [], "commands": [], "dialogues": [], "bytecode_hex": ""}]
    }
    evs.append(new_ev)
    _refresh_editor_for_map()
    opt_ev_target.select(evs.size())
    _on_target_selected(evs.size())
    queue_redraw()

func _delete_selected_event() -> void:
    if edit_target_mode != "event": return
    var evs: Array = current_map.get("events", [])
    if edit_event_idx >= 0 and edit_event_idx < evs.size():
        evs.remove_at(edit_event_idx)
        _refresh_editor_for_map()
        queue_redraw()

func _populate_page_fields() -> void:
    cond_list.clear()
    cmd_list.clear()
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var st := String(pg.get("sprite_type", "none"))
    for i in range(opt_spr_type.item_count):
        if opt_spr_type.get_item_text(i) == st: opt_spr_type.select(i)
    spin_spr_id.value = int(pg.get("sprite_id", 0))
    var tb := int(pg.get("trigger_byte", 0x79)) & 7
    opt_trig.select(1 if tb == 1 else (2 if tb == 2 else (3 if tb == 4 else 0)))

    for c in pg.get("conditions", []):
        cond_list.add_item(String(c.get("desc", c.get("type", "cond"))))
    var cmds: Array = pg.get("commands", [])
    for i in range(cmds.size()):
        var cm: Dictionary = cmds[i]
        cmd_list.add_item("[%d] %s %s" % [i, String(cm.get("op", "?")), String(cm.get("text", "")).substr(0, 32).replace("\n", " ")])
    if not cmds.is_empty():
        edit_cmd_idx = clampi(edit_cmd_idx, 0, cmds.size() - 1)
        cmd_list.select(edit_cmd_idx)
        _on_cmd_selected(edit_cmd_idx)

func _apply_page_props() -> void:
    if edit_target_mode == "event":
        var evs: Array = current_map.get("events", [])
        if edit_event_idx >= 0 and edit_event_idx < evs.size():
            evs[edit_event_idx]["x"] = int(spin_ev_x.value)
            evs[edit_event_idx]["y"] = int(spin_ev_y.value)
            opt_ev_target.set_item_text(edit_event_idx + 1, "Event #%d @ (%d,%d)" % [int(evs[edit_event_idx]["event_id"]), int(spin_ev_x.value), int(spin_ev_y.value)])
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var st := opt_spr_type.get_item_text(opt_spr_type.selected)
    var sid := int(spin_spr_id.value)
    pg["sprite_type"] = st
    pg["sprite_id"] = sid
    if st == "builtin_char": pg["sprite_file"] = "char_builtin_%02X.png" % clampi(sid, 1, 68)
    elif st == "custom_char":
        var names := {0x45:"Tim",0x46:"James",0x47:"Vend",0x48:"740",0x49:"Jim",0x4A:"Colby",0x4B:"Craig",0x4C:"Cart",0x4D:"840"}
        pg["sprite_file"] = "char_custom_%02X_%s.png" % [clampi(sid, 0x45, 0x4D), names.get(clampi(sid, 0x45, 0x4D), "Tim")]
    elif st == "map_object": pg["sprite_file"] = "obj_%02X.png" % clampi(sid, 0, 126)
    else: pg["sprite_file"] = null
    pg["trigger_byte"] = opt_trig.get_selected_id()
    _populate_pages_list()
    queue_redraw()

func _add_condition() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var ct := opt_cond_type.get_item_text(opt_cond_type.selected)
    var val := int(spin_cond_val.value)
    var cond := {"type": ct, "desc": "%s(%d)" % [ct, val]}
    if ct.begins_with("switch"): cond["switch_id"] = val
    elif ct.ends_with("item"): cond["item_id"] = val
    elif ct.begins_with("hero"): cond["hero_id"] = val
    else: cond["amount"] = val
    pg["conditions"].append(cond)
    _populate_pages_list()

func _del_condition() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var sel := cond_list.get_selected_items()
    if not sel.is_empty():
        pages[edit_page_idx]["conditions"].remove_at(sel[0])
        _populate_pages_list()

func _on_cmd_selected(idx: int) -> void:
    edit_cmd_idx = idx
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if idx < 0 or idx >= cmds.size(): return
    var cm: Dictionary = cmds[idx]
    var op := String(cm.get("op", "MESSAGE"))
    for i in range(opt_cmd_op.item_count):
        if opt_cmd_op.get_item_text(i) == op: opt_cmd_op.select(i)
    txt_cmd_msg.text = String(cm.get("text", ""))
    spin_arg1.value = int(cm.get("switch_id", cm.get("map_id", cm.get("event_id", cm.get("item_id", cm.get("amount", cm.get("frames", cm.get("bgm_id", cm.get("sfx_id", cm.get("r", 0))))))))))
    spin_arg2.value = int(cm.get("x", cm.get("page_num", cm.get("dir", cm.get("g", cm.get("value", 0))))))
    spin_arg3.value = int(cm.get("y", cm.get("steps", cm.get("b", 0))))

func _move_cmd(delta: int) -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    var ni := edit_cmd_idx + delta
    if edit_cmd_idx < 0 or ni < 0 or ni >= cmds.size(): return
    var tmp: Dictionary = cmds[edit_cmd_idx]
    cmds[edit_cmd_idx] = cmds[ni]
    cmds[ni] = tmp
    edit_cmd_idx = ni
    _populate_page_fields()

func _add_cmd() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    cmds.append({"op": "MESSAGE", "text": "New command.", "lines": ["New command."]})
    edit_cmd_idx = cmds.size() - 1
    _populate_page_fields()

func _del_cmd() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if edit_cmd_idx >= 0 and edit_cmd_idx < cmds.size():
        cmds.remove_at(edit_cmd_idx)
        _populate_page_fields()

func _apply_cmd_edit() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if edit_cmd_idx < 0 or edit_cmd_idx >= cmds.size(): return
    var op := opt_cmd_op.get_item_text(opt_cmd_op.selected)
    var a1 := int(spin_arg1.value); var a2 := int(spin_arg2.value); var a3 := int(spin_arg3.value)
    var nc: Dictionary = {"op": op}
    if op == "MESSAGE":
        nc["text"] = txt_cmd_msg.text; nc["lines"] = txt_cmd_msg.text.split("\n")
    elif op == "SET_SWITCH": nc["switch_id"] = a1; nc["value"] = 1
    elif op == "CLEAR_SWITCH": nc["switch_id"] = a1; nc["value"] = 0
    elif op == "TELEPORT": nc["map_id"] = a1; nc["x"] = a2; nc["y"] = a3; nc["dir"] = 2
    elif op == "CALL_EVENT": nc["event_id"] = a1; nc["page_num"] = maxi(1, a2)
    elif op == "GIVE_ITEM" or op == "TAKE_ITEM": nc["item_id"] = a1
    elif op == "CHANGE_GOLD": nc["amount"] = a1
    elif op == "STEP_HERO": nc["dir"] = a2 % 4; nc["steps"] = maxi(1, a3)
    elif op == "SET_HERO_FACING": nc["facing"] = a1 % 4
    elif op == "MOVE_PARTY_TO": nc["x"] = a2; nc["y"] = a3
    elif op == "SET_SCREEN_TINT" or op == "FADE_SCREEN_TINT": nc["r"] = a1; nc["g"] = a2; nc["b"] = a3
    elif op == "WAIT": nc["frames"] = a1
    elif op == "PLAY_BGM": nc["bgm_id"] = a1
    elif op == "PLAY_SFX": nc["sfx_id"] = a1
    elif op == "BATTLE": nc["monster_ids"] = [maxi(1, a1)]; nc["bg_id"] = maxi(1, a2)
    cmds[edit_cmd_idx] = nc
    _populate_page_fields()

func _save_current_map_json() -> void:
    if not map_file_by_id.has(current_map_id): return
    var path := "res://data/maps/" + map_file_by_id[current_map_id]
    var f := FileAccess.open(path, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(current_map, "  "))
        lbl_status.text = "Saved " + path
    else:
        lbl_status.text = "Failed to save " + path
'''


def build_godot_project():
    """
    Create an upgraded Godot 4.2+ project in `output/godot_project/` that loads the
    extracted JSON data & PNG assets with full Play Mode parity plus an interactive
    Map/Tile Picker/Event & Intro Event Editor.
    """
    GODOT_DIR.mkdir(parents=True, exist_ok=True)
    (GODOT_DIR / "scenes").mkdir(parents=True, exist_ok=True)
    (GODOT_DIR / "scripts").mkdir(parents=True, exist_ok=True)

    for sub in ["assets", "data", "audio"]:
        dst = GODOT_DIR / sub
        if dst.is_symlink() or dst.exists():
            if dst.is_dir() and not dst.is_symlink():
                shutil.rmtree(dst)
            else:
                dst.unlink()
        os.symlink(f"../{sub}", dst)

    project_godot = """\
; Engine configuration file.
config_version=5

[application]

config/name="- W A R R I O R - (KEEN FINE Edition) [Project Shinbun]"
config/description="Recovered PS1 RPG Maker (SLUS-00640) game by molasses prod. (Colby Shenkle, James Coburn, Matt Olsen)"
run/main_scene="res://scenes/Main.tscn"
config/features=PackedStringArray("4.2", "Forward Plus")

[display]

window/size/viewport_width=1280
window/size/viewport_height=760
window/stretch/mode="canvas_items"

[rendering]

textures/canvas_textures/default_texture_filter=0
"""
    (GODOT_DIR / "project.godot").write_text(project_godot, encoding="utf-8")

    main_tscn = """\
[gd_scene load_steps=2 format=3 uid="uid://cshinbunmain"]

[ext_resource type="Script" path="res://scripts/GameMain.gd" id="1_main"]

[node name="Main" type="Node2D"]
script = ExtResource("1_main")
"""
    (GODOT_DIR / "scenes" / "Main.tscn").write_text(main_tscn, encoding="utf-8")
    (GODOT_DIR / "scripts" / "GameMain.gd").write_text(GODOT_GAMEMAIN_GD, encoding="utf-8")


def main():
    print("Building web data bundle from output/data/ and output/assets/...")
    bundle = build_data_bundle()
    WEB_DIR.mkdir(parents=True, exist_ok=True)

    bundle_js = "const GAME_BUNDLE = " + json.dumps(bundle, separators=(",", ":")) + ";\n"
    (WEB_DIR / "game_bundle.js").write_text(bundle_js, encoding="utf-8")

    web_html = HTML_TEMPLATE.replace(
        "<!-- BUNDLE_SCRIPT_PLACEHOLDER -->",
        '<script src="game_bundle.js"></script>',
    )
    (WEB_DIR / "index.html").write_text(web_html, encoding="utf-8")

    print("Building Godot 4 project in output/godot_project/...")
    build_godot_project()
    print("Done! Built output/web/index.html and output/godot_project/project.godot.")


if __name__ == "__main__":
    main()
