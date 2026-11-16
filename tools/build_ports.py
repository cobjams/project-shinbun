#!/usr/bin/env python3
"""
Build the playable ports and interactive reverse-engineering suite for
Project Shinbun ("- W A R R I O R -" KEEN FINE Edition):
  1. `output/web/index.html` + `output/web/game_bundle.js` (HTML5/Canvas playable
     RPG port + Map/Event Inspector + Database/Monster Viewer + Dialogue Search
     + WebAudio BGM sequencer).
  2. Self-contained single-file HTML artifact for instant preview.
  3. `output/godot_project/` (Godot 4 project with `project.godot`, `scenes/Main.tscn`,
     and `scripts/GameMain.gd` loading the extracted JSON & PNG assets).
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
            # Keep up to 250 notes per track so bundle stays compact
            for k, v in raw_bgm.items():
                bgm_notes[k] = {
                    "tempo_bpm": v.get("tempo_bpm", 120),
                    "notes": v.get("notes", [])[:250],
                }

    # Collect all referenced PNGs as base64 data URIs
    images = {
        "title": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_00_custom_title.png"),
        "battle_bg_1": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_01.png"),
        "battle_bg_6": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_06.png"),
        "tilesets": {},
        "sprites": {},
        "monsters": {},
    }

    for p in sorted((ASSETS_DIR / "tilesets").glob("tileset_rec_*.png")):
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
  .brand {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .brand-badge {
    background: var(--accent);
    color: #fff;
    font-weight: 800;
    font-size: 12px;
    padding: 4px 8px;
    border-radius: 4px;
    letter-spacing: 1px;
  }
  .brand h1 {
    font-size: 17px;
    letter-spacing: 1.5px;
    color: var(--accent-gold);
    font-family: monospace;
  }
  .brand span {
    font-size: 12px;
    color: var(--text-dim);
  }
  .nav-tabs {
    display: flex;
    gap: 6px;
  }
  .tab-btn {
    background: var(--bg-card);
    color: var(--text-dim);
    border: 1px solid var(--border);
    padding: 7px 14px;
    border-radius: 6px;
    cursor: pointer;
    font-size: 13px;
    font-weight: 600;
    transition: all 0.15s;
  }
  .tab-btn:hover { color: var(--text); border-color: #4b5675; }
  .tab-btn.active {
    background: var(--accent);
    color: #fff;
    border-color: var(--accent);
  }
  main {
    flex: 1;
    display: flex;
    overflow: hidden;
    height: calc(100vh - 54px);
  }
  .tab-pane {
    display: none;
    width: 100%;
    height: 100%;
    overflow: hidden;
  }
  .tab-pane.active {
    display: flex;
  }
  /* PLAYABLE GAME TAB */
  .game-layout {
    display: flex;
    width: 100%;
    height: 100%;
  }
  .viewport-col {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    background: #08090c;
    padding: 12px;
    position: relative;
    overflow: auto;
  }
  .canvas-wrap {
    position: relative;
    border: 2px solid #384158;
    border-radius: 6px;
    box-shadow: 0 12px 36px rgba(0,0,0,0.75);
    background: #000;
  }
  canvas {
    display: block;
    image-rendering: pixelated;
    image-rendering: crisp-edges;
  }
  .controls-bar {
    margin-top: 10px;
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    align-items: center;
    justify-content: center;
  }
  .btn {
    background: var(--bg-card);
    color: var(--text);
    border: 1px solid var(--border);
    padding: 6px 11px;
    border-radius: 5px;
    cursor: pointer;
    font-size: 12px;
    font-weight: 600;
  }
  .btn:hover { border-color: var(--accent-cyan); }
  .btn.primary { background: #2b4c7e; border-color: #4a78bd; }
  .btn.danger { background: #6b2424; border-color: #a83a3a; }
  select, input[type="text"] {
    background: var(--bg-card);
    color: var(--text);
    border: 1px solid var(--border);
    padding: 6px 10px;
    border-radius: 5px;
    font-size: 12px;
  }
  .sidebar-col {
    width: 350px;
    background: var(--bg-panel);
    border-left: 1px solid var(--border);
    display: flex;
    flex-direction: column;
    overflow-y: auto;
    padding: 14px;
    gap: 12px;
  }
  .panel-box {
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 10px 12px;
  }
  .panel-title {
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.8px;
    color: var(--accent-gold);
    margin-bottom: 8px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .party-row {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 5px 0;
    border-bottom: 1px solid rgba(255,255,255,0.06);
    font-size: 12px;
  }
  .party-row:last-child { border-bottom: none; }
  .stat-pill {
    background: rgba(0,0,0,0.35);
    padding: 2px 6px;
    border-radius: 4px;
    font-family: monospace;
    font-size: 11px;
  }
  .log-list {
    max-height: 160px;
    overflow-y: auto;
    font-family: monospace;
    font-size: 11px;
    color: var(--text-dim);
    display: flex;
    flex-direction: column;
    gap: 4px;
  }
  /* INSPECTOR & DATABASE TABS */
  .split-pane {
    display: flex;
    width: 100%;
    height: 100%;
  }
  .left-list {
    width: 290px;
    background: var(--bg-panel);
    border-right: 1px solid var(--border);
    overflow-y: auto;
    padding: 10px;
    display: flex;
    flex-direction: column;
    gap: 4px;
  }
  .list-item {
    padding: 8px 10px;
    border-radius: 5px;
    cursor: pointer;
    font-size: 12px;
    border: 1px solid transparent;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .list-item:hover { background: var(--bg-card); }
  .list-item.active {
    background: #23304c;
    border-color: var(--accent-cyan);
    color: #fff;
  }
  .center-stage {
    flex: 1;
    background: #090b0f;
    overflow: auto;
    padding: 16px;
  }
  .right-detail {
    width: 390px;
    background: var(--bg-panel);
    border-left: 1px solid var(--border);
    overflow-y: auto;
    padding: 14px;
    display: flex;
    flex-direction: column;
    gap: 10px;
  }
  .code-block {
    background: #0d1017;
    border: 1px solid var(--border);
    border-radius: 5px;
    padding: 8px;
    font-family: monospace;
    font-size: 11px;
    white-space: pre-wrap;
    color: #b9d2f8;
  }
  .dlg-quote {
    background: #172136;
    border-left: 3px solid var(--accent-gold);
    padding: 6px 10px;
    font-family: monospace;
    font-size: 12px;
    color: #fff;
    margin: 4px 0;
    white-space: pre-wrap;
  }
  .db-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
    gap: 12px;
  }
  .db-card {
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 12px;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .db-card img {
    image-rendering: pixelated;
    align-self: center;
    background: rgba(0,0,0,0.4);
    border-radius: 4px;
    padding: 4px;
  }
  .badge {
    display: inline-block;
    padding: 2px 6px;
    border-radius: 4px;
    font-size: 10px;
    font-weight: 700;
    background: #2b354d;
    color: var(--accent-cyan);
  }
  .badge.custom { background: #5a2232; color: #ff98b0; }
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
          <button class="btn primary" onclick="gameAction()">Action / Talk (Space/Enter)</button>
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
          <button class="btn" id="btnAudio" onclick="toggleAudio()">BGM: OFF (Click to Play)</button>
        </div>
      </div>

      <aside class="sidebar-col">
        <div class="panel-box">
          <div class="panel-title">
            <span>Location &amp; Warp</span>
            <span id="lblCoords" class="stat-pill">(18, 14)</span>
          </div>
          <div style="display:flex; gap:6px; margin-bottom:6px;">
            <select id="selWarpMap" style="flex:1;" onchange="warpToMap(parseInt(this.value))"></select>
            <button class="btn" onclick="resetToTitle()">Title</button>
          </div>
          <div style="display:flex; gap:6px;">
            <select id="selTestBattle" style="flex:1;"></select>
            <button class="btn danger" onclick="startBattleById(parseInt(document.getElementById('selTestBattle').value))">Fight!</button>
          </div>
        </div>

        <div class="panel-box">
          <div class="panel-title">
            <span>NSK Party (<span id="lblGold">50</span> Change)</span>
            <button class="btn" style="padding:2px 6px; font-size:10px;" onclick="recruitAllHeroes()">Recruit All 7</button>
          </div>
          <div id="partyContainer"></div>
        </div>

        <div class="panel-box">
          <div class="panel-title">
            <span>Stuff (Inventory)</span>
            <button class="btn" style="padding:2px 6px; font-size:10px;" onclick="giveKeyQuestItems()">+Jim's Quest Items</button>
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
          <button class="btn primary" onclick="warpFromInspector()">Play From This Map</button>
        </div>
        <div class="canvas-wrap" style="display:inline-block;">
          <canvas id="inspectorCanvas" onclick="onInspectorCanvasClick(event)"></canvas>
        </div>
      </div>
      <div class="right-detail" id="inspectorEventDetail">
        <div class="panel-title">Event &amp; Page Inspector</div>
        <p style="font-size:12px; color:var(--text-dim);">Click any yellow/cyan event marker on the map canvas to inspect its pages, conditions, sprite graphic, and disassembled bytecode script.</p>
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
        <input type="text" id="txtSearch" style="flex:1; font-size:14px; padding:9px 12px;" placeholder="Search all 1,380 events &amp; dialogues (e.g. Jim, Duane, mop, Colby, Steve, horror, password, loose change)..." oninput="runDialogueSearch()">
        <button class="btn primary" onclick="runDialogueSearch()">Search</button>
      </div>
      <div id="searchResults" style="display:flex; flex-direction:column; gap:8px;"></div>
    </div>
  </section>
</main>

<!-- BUNDLE_SCRIPT_PLACEHOLDER -->
<script>
// --- GLOBAL RUNTIME STATE ---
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

// Preload all embedded images
Object.values(IMGS.tilesets).forEach(getImg);
Object.values(IMGS.sprites).forEach(getImg);
Object.values(IMGS.monsters).forEach(getImg);
getImg(IMGS.title);
getImg(IMGS.battle_bg_1);
getImg(IMGS.battle_bg_6);

const state = {
  screen: "title", // "title" | "map" | "battle"
  mapId: 1,
  x: 18,
  y: 25,
  dir: 0, // 0=Down, 1=Left, 2=Right, 3=Up
  animFrame: 0,
  gold: 50,
  noclip: false,
  encountersEnabled: true,
  stepCount: 0,
  switches: {},
  inventory: { 1: 1 }, // Rusty Hook
  party: [],
  dialogueQueue: [],
  activeChoice: null,
  battle: null,
  audioEnabled: false,
  currentBgmId: 0,
  bgmTimer: null,
  inspMapId: 1,
  inspSelectedEvIdx: -1,
};

function initParty() {
  state.party = [createHeroInstance(1)]; // Tim
}

function createHeroInstance(heroId) {
  const h = SYS.heroes.find(x => x.id === heroId) || SYS.heroes[0];
  const maxHp = h.base_stats.hp;
  const maxMp = h.base_stats.mp;
  return {
    id: h.id,
    name: h.name,
    class_name: h.class_name,
    level: h.initial_level || 1,
    sprite_file: h.sprite_file,
    hp: maxHp,
    maxHp: maxHp,
    mp: maxMp,
    maxMp: maxMp,
    str: h.base_stats.str,
    def: h.base_stats.def,
    agi: h.base_stats.agi,
    exp: 0,
  };
}

function logMsg(msg) {
  const el = document.getElementById("gameLog");
  if (!el) return;
  const div = document.createElement("div");
  div.textContent = "> " + msg;
  el.prepend(div);
  while (el.children.length > 60) el.removeChild(el.lastChild);
}

// --- CONDITION & PAGE EVALUATOR ---
function evalPageConditions(pg) {
  const conds = pg.conditions || [];
  for (const c of conds) {
    if (c.type === "switch_on") {
      if (!state.switches[c.switch_id]) return false;
    } else if (c.type === "switch_off") {
      if (state.switches[c.switch_id]) return false;
    } else if (c.type === "has_item") {
      if (!state.inventory[c.item_id]) return false;
    } else if (c.type === "not_has_item") {
      if (state.inventory[c.item_id]) return false;
    } else if (c.type === "hero_in_party") {
      if (!state.party.some(p => p.id === c.hero_id)) return false;
    } else if (c.type === "hero_not_in_party") {
      if (state.party.some(p => p.id === c.hero_id)) return false;
    }
  }
  return true;
}

function getActivePage(ev) {
  const pages = ev.pages || [];
  if (!pages.length) return null;
  for (const pg of pages) {
    if (evalPageConditions(pg)) return pg;
  }
  return null;
}

// --- MAP & GAMEPLAY ENGINE ---
function warpToMap(mapId, tx, ty) {
  const m = MAPS[String(mapId)];
  if (!m) return;
  state.screen = "map";
  state.mapId = mapId;
  if (typeof tx === "number" && typeof ty === "number") {
    state.x = tx;
    state.y = ty;
  } else {
    // Pick a sensible spawn point near an entrance event or center
    if (mapId === 1) { state.x = 18; state.y = 25; }
    else if (mapId === 2) { state.x = 58; state.y = 51; }
    else {
      const ev0 = m.events.find(e => e.x > 0 && e.x < m.width - 1 && e.y > 0 && e.y < m.height - 1);
      state.x = ev0 ? ev0.x : Math.floor(m.width / 2);
      state.y = ev0 ? Math.min(m.height - 2, ev0.y + 1) : Math.floor(m.height / 2);
    }
  }
  document.getElementById("selWarpMap").value = String(mapId);
  logMsg(`Entered Map ${mapId}: ${m.name} (${state.x}, ${state.y})`);
  if (state.audioEnabled && m.bgm_id > 0) playBgmTrack(m.bgm_id);
  updateSidebarUI();
}

function resetToTitle() {
  state.screen = "title";
  state.dialogueQueue = [];
  state.activeChoice = null;
}

function isTilePassable(m, tx, ty) {
  if (tx < 0 || ty < 0 || tx >= m.width || ty >= m.height) return false;
  if (state.noclip) return true;
  // Check solid events at (tx, ty)
  for (const ev of m.events) {
    if (ev.x === tx && ev.y === ty) {
      const pg = getActivePage(ev);
      if (pg && pg.sprite_type !== "none") {
        // Character sprites and closed doors block movement; triggers on interaction
        if (pg.sprite_type === "builtin_char" || pg.sprite_type === "custom_char") return false;
      }
    }
  }
  return true;
}

function moveStep(dx, dy) {
  if (state.screen === "title") {
    warpToMap(1, 18, 25);
    return;
  }
  if (state.screen !== "map") return;
  if (state.dialogueQueue.length > 0 || state.activeChoice) {
    advanceDialogue();
    return;
  }
  if (dy > 0) state.dir = 0;
  else if (dx < 0) state.dir = 1;
  else if (dx > 0) state.dir = 2;
  else if (dy < 0) state.dir = 3;

  state.animFrame = (state.animFrame + 1) % 3;
  const m = MAPS[String(state.mapId)];
  const nx = state.x + dx;
  const ny = state.y + dy;

  // Check if an NPC/Object event is at (nx, ny) -> if blocked, trigger touch/talk
  const blockingEv = m.events.find(e => e.x === nx && e.y === ny && getActivePage(e) && getActivePage(e).sprite_type !== "none");
  if (blockingEv && !state.noclip) {
    document.getElementById("lblCoords").textContent = `(${state.x}, ${state.y})`;
    executeEvent(blockingEv, "touch");
    return;
  }

  if (isTilePassable(m, nx, ny)) {
    state.x = nx;
    state.y = ny;
    state.stepCount++;
    document.getElementById("lblCoords").textContent = `(${state.x}, ${state.y})`;

    // Check step-on event at (nx, ny)
    const stepEv = m.events.find(e => e.x === nx && e.y === ny);
    if (stepEv) {
      executeEvent(stepEv, "step");
      return;
    }

    // Random encounter check on dungeon/factory floors (skip NSK Entrance & Cafeteria unless toggled)
    if (state.encountersEnabled && state.mapId >= 3 && state.stepCount % 18 === 0) {
      const ez = m.encounter_zone;
      if (ez && ez.monster_ids && ez.monster_ids.length > 0) {
        const mid = ez.monster_ids[Math.floor(Math.random() * ez.monster_ids.length)];
        startBattleById(mid);
      }
    }
  }
}

function gameAction() {
  if (state.screen === "title") {
    warpToMap(1, 18, 25);
    return;
  }
  if (state.screen === "battle") return;
  if (state.dialogueQueue.length > 0 || state.activeChoice) {
    advanceDialogue();
    return;
  }
  const m = MAPS[String(state.mapId)];
  const dirs = [[0, 1], [-1, 0], [1, 0], [0, -1]];
  const [dx, dy] = dirs[state.dir] || [0, 1];
  const tx = state.x + dx;
  const ty = state.y + dy;

  // Check event on current tile or facing tile (also check 2x2 gate hitbox)
  let ev = m.events.find(e => e.x === tx && e.y === ty);
  if (!ev) ev = m.events.find(e => e.x === state.x && e.y === state.y);
  if (!ev) ev = m.events.find(e => Math.abs(e.x - tx) <= 1 && Math.abs(e.y - ty) <= 1 && getActivePage(e));
  if (ev) {
    executeEvent(ev, "action");
  } else {
    logMsg(`Nothing to interact with at (${tx}, ${ty}).`);
  }
}

function executeEvent(ev, mode) {
  const pg = getActivePage(ev);
  if (!pg) return;
  logMsg(`Event #${ev.event_id} (${ev.x},${ev.y}) Page ${pg.page_index} triggered [${mode}]`);

  // Walk commands in Page
  const cmds = pg.commands || [];
  let pendingTeleport = null;
  let pendingBattle = null;

  for (let i = 0; i < cmds.length; i++) {
    const cmd = cmds[i];
    if (cmd.op === "MESSAGE") {
      state.dialogueQueue.push({ text: cmd.text });
    } else if (cmd.op === "CHOICE") {
      state.dialogueQueue.push({ choices: cmd.choices, event: ev, page: pg });
    } else if (cmd.op === "CHOICE_YES_NO") {
      state.dialogueQueue.push({ choices: ["Yes", "No"], isYesNo: true, event: ev, page: pg });
    } else if (cmd.op === "SET_SWITCH") {
      state.switches[cmd.switch_id] = cmd.value > 0;
      logMsg(`Switch[${cmd.switch_id}] = ${cmd.value > 0 ? 'ON' : 'OFF'}`);
    } else if (cmd.op === "CHANGE_GOLD") {
      state.gold += cmd.amount;
      logMsg(`Change +${cmd.amount} (Total: ${state.gold})`);
    } else if (cmd.op === "TELEPORT") {
      if (!pendingTeleport && cmd.map_id > 0 && MAPS[String(cmd.map_id)]) {
        pendingTeleport = cmd;
      }
    } else if (cmd.op === "BATTLE") {
      if (!pendingBattle && cmd.monster_id > 0) {
        pendingBattle = cmd.monster_id;
      }
    } else if (cmd.op === "PLAY_SFX") {
      playSfxBeep(440 + (cmd.sfx_id % 12) * 40, 0.09);
    }
  }

  // Heuristic item rewards mentioned in dialogue (e.g. Wet Mop, Dust-Mop, Dust Pan, Broom, Cart)
  const fullText = (pg.dialogues || []).join(" ").toLowerCase();
  if (fullText.includes("wet mop") || fullText.includes("wet-mop")) state.inventory[0x19] = 1;
  if (fullText.includes("dust-mop") || fullText.includes("dust mop")) state.inventory[0x1A] = 1;
  if (fullText.includes("dust pan")) state.inventory[0x1B] = 1;
  if (fullText.includes("broom")) state.inventory[0x1C] = 1;
  if (fullText.includes("cart")) state.inventory[0x21] = 1;

  // If chest / pickup had a switch condition on P0, set that switch so chest opens
  if (ev.pages && ev.pages.length >= 2 && ev.pages[0].conditions && ev.pages[0].conditions.length === 1) {
    const c0 = ev.pages[0].conditions[0];
    if (c0.type === "switch_on") {
      state.switches[c0.switch_id] = true;
    }
  }

  if (pendingTeleport) {
    state.dialogueQueue.push({ teleport: pendingTeleport });
  }
  if (pendingBattle) {
    state.dialogueQueue.push({ battleMonsterId: pendingBattle });
  }
  updateSidebarUI();
}

function advanceDialogue(choiceIdx) {
  if (state.dialogueQueue.length === 0) return;
  const cur = state.dialogueQueue[0];
  if (cur.choices && typeof choiceIdx !== "number") {
    // Default select first option on Space/Enter
    choiceIdx = 0;
  }
  state.dialogueQueue.shift();
  playSfxBeep(660, 0.04);

  // If user selected "No" on a Yes/No prompt before a teleport, cancel the teleport
  if (cur.isYesNo && choiceIdx === 1) {
    state.dialogueQueue = state.dialogueQueue.filter(x => !x.teleport);
    return;
  }

  // Process immediate non-text actions at head of queue
  while (state.dialogueQueue.length > 0) {
    const next = state.dialogueQueue[0];
    if (next.teleport) {
      state.dialogueQueue.shift();
      warpToMap(next.teleport.map_id, next.teleport.x, next.teleport.y);
    } else if (next.battleMonsterId) {
      state.dialogueQueue.shift();
      startBattleById(next.battleMonsterId);
      break;
    } else {
      break;
    }
  }
}

// --- TURN-BASED BATTLE ENGINE ---
function startBattleById(monsterId) {
  const mon = SYS.monsters.find(m => m.id === monsterId) || SYS.monsters[0];
  state.screen = "battle";
  state.battle = {
    monster: mon,
    hp: mon.hp,
    maxHp: mon.hp,
    log: [`A wild ${mon.name} blocks your path in NSK!`],
    turn: "player",
    victory: false,
  };
  playSfxBeep(220, 0.18);
  logMsg(`Battle started vs ${mon.name} (HP: ${mon.hp}, ATK: ${mon.atk})`);
}

function battleAction(kind) {
  const b = state.battle;
  if (!b || b.victory) {
    state.screen = "map";
    state.battle = null;
    updateSidebarUI();
    return;
  }
  const leader = state.party[0];
  if (kind === "flee") {
    logMsg(`Fled from ${b.monster.name}.`);
    state.screen = "map";
    state.battle = null;
    return;
  }

  if (kind === "attack") {
    let totalDmg = 0;
    state.party.forEach(p => {
      const dmg = Math.max(4, Math.floor(p.str * 1.6 - b.monster.def * 0.35 + (Math.random() * 8)));
      totalDmg += dmg;
    });
    b.hp = Math.max(0, b.hp - totalDmg);
    b.log.push(`Party strikes ${b.monster.name} for ${totalDmg} damage!`);
    playSfxBeep(520, 0.08);
  } else if (kind === "juke") {
    const jukeName = "Simple Green";
    const dmg = Math.max(18, Math.floor(leader.str * 2.4 + 20));
    b.hp = Math.max(0, b.hp - dmg);
    b.log.push(`${leader.name} uses Juke '${jukeName}'! ${dmg} degreasing damage!`);
    playSfxBeep(780, 0.12);
  } else if (kind === "heal") {
    state.party.forEach(p => { p.hp = p.maxHp; });
    b.log.push(`Party drinks Smurf Urine / Coffee! HP fully restored!`);
    playSfxBeep(880, 0.10);
  }

  if (b.hp <= 0) {
    b.victory = true;
    state.gold += b.monster.gold;
    b.log.push(`Defeated ${b.monster.name}! Earned ${b.monster.exp} EXP & ${b.monster.gold} Change!`);
    if (b.monster.drop_item_id > 0) {
      state.inventory[b.monster.drop_item_id] = (state.inventory[b.monster.drop_item_id] || 0) + 1;
      b.log.push(`Dropped Stuff: ${b.monster.drop_item_name}!`);
    }
    logMsg(`Victory vs ${b.monster.name}! +${b.monster.gold} Change`);
    updateSidebarUI();
    return;
  }

  // Monster counterattack
  const target = state.party[Math.floor(Math.random() * state.party.length)];
  const mdmg = Math.max(1, Math.floor(b.monster.atk * 0.6 - target.def * 0.3 + Math.random() * 5));
  target.hp = Math.max(1, target.hp - mdmg);
  b.log.push(`${b.monster.name} attacks ${target.name} for ${mdmg} damage!`);
  while (b.log.length > 4) b.log.shift();
  updateSidebarUI();
}

// --- CANVAS RENDERER ---
const canvas = document.getElementById("gameCanvas");
const ctx = canvas.getContext("2d");

function drawTileFromAtlas(ctx, atlasImg, tid, dx, dy) {
  if (!atlasImg || !atlasImg.complete || tid < 0) return;
  const sx = (tid % 10) * 24;
  const sy = Math.floor(tid / 10) * 24;
  if (sy + 24 <= atlasImg.height) {
    ctx.drawImage(atlasImg, sx, sy, 24, 24, dx, dy, 24, 24);
  }
}

function renderGameFrame() {
  ctx.fillStyle = "#000";
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  if (state.screen === "title") {
    const timg = getImg(IMGS.title);
    if (timg && timg.complete) {
      ctx.drawImage(timg, 0, 0, canvas.width, canvas.height);
    }
    ctx.fillStyle = "rgba(0, 0, 0, 0.68)";
    ctx.fillRect(110, 270, 356, 126);
    ctx.strokeStyle = "#e05252";
    ctx.lineWidth = 2;
    ctx.strokeRect(110, 270, 356, 126);

    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 18px monospace";
    ctx.textAlign = "center";
    ctx.fillText("- W A R R I O R -", canvas.width / 2, 298);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "13px monospace";
    ctx.fillText("KEEN FINE Edition • molasses prod.", canvas.width / 2, 320);
    ctx.fillStyle = "#54c6f0";
    ctx.fillText("[ Press ENTER / SPACE or Click to Start at NSK ]", canvas.width / 2, 352);
    ctx.fillStyle = "#9aa4b8";
    ctx.font = "11px monospace";
    ctx.fillText("Colby Shenkle • James Coburn • Matt Olsen", canvas.width / 2, 380);
    ctx.textAlign = "left";
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "battle" && state.battle) {
    const b = state.battle;
    const bgImg = getImg(b.monster.is_custom ? IMGS.battle_bg_6 : IMGS.battle_bg_1);
    if (bgImg && bgImg.complete) {
      ctx.drawImage(bgImg, 0, 0, canvas.width, 280);
    }
    // Draw monster sprite centered
    const mImg = getImg(IMGS.monsters[b.monster.sprite_file]);
    if (mImg && mImg.complete) {
      const mw = mImg.width * 1.5;
      const mh = mImg.height * 1.5;
      ctx.drawImage(mImg, (canvas.width - mw) / 2, 145 - mh / 2, mw, mh);
    }
    // Battle UI panel
    ctx.fillStyle = "#101420";
    ctx.fillRect(0, 280, canvas.width, 136);
    ctx.strokeStyle = "#54c6f0";
    ctx.lineWidth = 2;
    ctx.strokeRect(2, 282, canvas.width - 4, 132);

    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 14px monospace";
    ctx.fillText(`${b.monster.name}  (HP: ${b.hp} / ${b.maxHp})`, 16, 304);

    ctx.fillStyle = "#e8ecf4";
    ctx.font = "12px monospace";
    b.log.forEach((ln, idx) => {
      ctx.fillText(ln, 16, 326 + idx * 16);
    });

    // Action buttons bar inside canvas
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

  // Render Map (24x17 viewport scaled 1x at 24px/tile = 576x408)
  const m = MAPS[String(state.mapId)];
  if (m) {
    const atlas = getImg(IMGS.tilesets[m.tileset_atlas]);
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
        const tid1 = m.layer1[my][mx];
        drawTileFromAtlas(ctx, atlas, tid1, rx * 24, ry * 24);
        const tid2 = m.layer2[my][mx];
        if (tid2 >= 0) {
          drawTileFromAtlas(ctx, atlas, tid2, rx * 24, ry * 24);
        }
      }
    }

    // Draw active Events in camera view
    for (const ev of m.events) {
      if (ev.x < camX - 2 || ev.x >= camX + viewCols + 2 || ev.y < camY - 2 || ev.y >= camY + viewRows + 2) continue;
      const pg = getActivePage(ev);
      if (!pg || !pg.sprite_file || pg.sprite_type === "none") continue;
      const simg = getImg(IMGS.sprites[pg.sprite_file]);
      if (!simg || !simg.complete) continue;
      const sxScreen = (ev.x - camX) * 24;
      const syScreen = (ev.y - camY) * 24;
      if (pg.sprite_type === "builtin_char" || pg.sprite_type === "custom_char") {
        ctx.drawImage(simg, 24, 0, 24, 32, sxScreen, syScreen - 8, 24, 32);
      } else {
        ctx.drawImage(simg, sxScreen, syScreen - (simg.height - 24));
      }
    }

    // Draw Player Party Leader sprite
    const leader = state.party[0];
    if (leader) {
      const pimg = getImg(IMGS.sprites[leader.sprite_file]);
      const pxScreen = (state.x - camX) * 24;
      const pyScreen = (state.y - camY) * 24 - 8;
      if (pimg && pimg.complete) {
        // 72x96 sheet: Row 0=Down, Row 1=Left, Row 2=Up; Right flips Row 1
        const fcol = state.animFrame % 3;
        if (state.dir === 2) {
          ctx.save();
          ctx.translate(pxScreen + 24, pyScreen);
          ctx.scale(-1, 1);
          ctx.drawImage(pimg, fcol * 24, 32, 24, 32, 0, 0, 24, 32);
          ctx.restore();
        } else {
          const frow = state.dir === 0 ? 0 : (state.dir === 1 ? 1 : 2);
          ctx.drawImage(pimg, fcol * 24, frow * 32, 24, 32, pxScreen, pyScreen, 24, 32);
        }
      }
    }

    // Map Banner overlay (top-left)
    ctx.fillStyle = "rgba(12, 16, 24, 0.82)";
    ctx.fillRect(8, 8, 230, 24);
    ctx.strokeStyle = "#3b4664";
    ctx.strokeRect(8, 8, 230, 24);
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 12px monospace";
    ctx.fillText(`${m.name} (${state.x},${state.y})`, 16, 24);
  }

  // Render Dialogue / Choice Window if active
  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    ctx.fillStyle = "rgba(10, 14, 26, 0.94)";
    ctx.fillRect(18, 276, canvas.width - 36, 126);
    ctx.strokeStyle = "#d0d8e8";
    ctx.lineWidth = 2;
    ctx.strokeRect(18, 276, canvas.width - 36, 126);

    ctx.fillStyle = "#fff";
    ctx.font = "13px monospace";
    if (cur.text) {
      const lines = cur.text.split("\n");
      lines.slice(0, 5).forEach((ln, idx) => {
        ctx.fillText(ln, 32, 302 + idx * 19);
      });
      ctx.fillStyle = "#54c6f0";
      ctx.font = "11px monospace";
      ctx.fillText("[Press SPACE / ENTER or Click to continue ▼]", 32, 392);
    } else if (cur.choices) {
      ctx.fillStyle = "#f0c654";
      ctx.fillText("Select an option:", 32, 302);
      cur.choices.forEach((ch, idx) => {
        const cy = 316 + idx * 24;
        ctx.fillStyle = "#233252";
        ctx.fillRect(32, cy, 240, 20);
        ctx.strokeStyle = "#54c6f0";
        ctx.strokeRect(32, cy, 240, 20);
        ctx.fillStyle = "#fff";
        ctx.fillText(`${idx + 1}. ${ch}`, 42, cy + 14);
      });
    }
  }

  requestAnimationFrame(renderGameFrame);
}

// Handle Canvas Clicks (for Title, Dialogue choices, Battle buttons, or Click-to-walk)
canvas.addEventListener("click", (e) => {
  const rect = canvas.getBoundingClientRect();
  const cx = (e.clientX - rect.left) * (canvas.width / rect.width);
  const cy = (e.clientY - rect.top) * (canvas.height / rect.height);

  if (state.screen === "title") {
    warpToMap(1, 18, 25);
    return;
  }
  if (state.screen === "battle" && state.battle) {
    if (state.battle.victory) {
      battleAction("done");
      return;
    }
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
      const idx = Math.floor((cy - 316) / 24);
      if (idx >= 0 && idx < cur.choices.length) {
        advanceDialogue(idx);
        return;
      }
    }
    advanceDialogue(0);
    return;
  }
  // Click relative to center of screen moves step
  const dx = cx - canvas.width / 2;
  const dy = cy - canvas.height / 2;
  if (Math.abs(dx) < 36 && Math.abs(dy) < 36) {
    gameAction();
  } else if (Math.abs(dx) > Math.abs(dy)) {
    moveStep(dx > 0 ? 1 : -1, 0);
  } else {
    moveStep(0, dy > 0 ? 1 : -1);
  }
});

window.addEventListener("keydown", (e) => {
  if (document.activeElement && document.activeElement.tagName === "INPUT") return;
  if (state.screen === "battle" && state.battle) {
    if (e.key === "1" || e.key === "Enter" || e.key === " ") { battleAction(state.battle.victory ? "done" : "attack"); e.preventDefault(); }
    else if (e.key === "2") { battleAction("juke"); e.preventDefault(); }
    else if (e.key === "3") { battleAction("heal"); e.preventDefault(); }
    else if (e.key === "4" || e.key === "Escape") { battleAction("flee"); e.preventDefault(); }
    return;
  }
  if (e.key === "ArrowUp" || e.key === "w" || e.key === "W") { moveStep(0, -1); e.preventDefault(); }
  else if (e.key === "ArrowDown" || e.key === "s" || e.key === "S") { moveStep(0, 1); e.preventDefault(); }
  else if (e.key === "ArrowLeft" || e.key === "a" || e.key === "A") { moveStep(-1, 0); e.preventDefault(); }
  else if (e.key === "ArrowRight" || e.key === "d" || e.key === "D") { moveStep(1, 0); e.preventDefault(); }
  else if (e.key === " " || e.key === "Enter" || e.key === "z" || e.key === "Z") { gameAction(); e.preventDefault(); }
});

// --- SIDEBAR & HELPERS ---
function updateSidebarUI() {
  document.getElementById("lblGold").textContent = state.gold;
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
  logMsg("Recruited all 7 NSK Heroes (Tim, James, Colby, half-a-Craig, Cart, Jim, Scurvy)!");
  updateSidebarUI();
}

function giveKeyQuestItems() {
  [0x19, 0x1A, 0x1B, 0x1C, 0x21, 1, 2].forEach(id => { state.inventory[id] = 1; });
  logMsg("Added Jim's WetMop, DustMop, DustPan, Broom, Cart & Keen Hook to Stuff!");
  updateSidebarUI();
}

// --- WEBAUDIO SYNTHESIZER ---
let audioCtx = null;
function initAudio() {
  if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
}

function playSfxBeep(freq, dur) {
  if (!state.audioEnabled) return;
  initAudio();
  const osc = audioCtx.createOscillator();
  const gain = audioCtx.createGain();
  osc.type = "square";
  osc.frequency.value = freq;
  gain.gain.setValueAtTime(0.06, audioCtx.currentTime);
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
    btn.textContent = "BGM: ON (Playing)";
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
      <span class="badge">${m.event_count} ev</span>
    </div>
  `).join("");
  selectInspectorMap(1);
}

function selectInspectorMap(mapId) {
  state.inspMapId = mapId;
  state.inspSelectedEvIdx = -1;
  document.querySelectorAll("#inspectorMapList .list-item").forEach(el => el.classList.remove("active"));
  const activeEl = document.getElementById(`inspMapItem-${mapId}`);
  if (activeEl) activeEl.classList.add("active");
  renderInspectorMap();
  const m = MAPS[String(mapId)];
  if (m && m.events.length > 0) {
    inspectEvent(0);
  }
}

function renderInspectorMap() {
  const m = MAPS[String(state.inspMapId)];
  if (!m) return;
  document.getElementById("inspMapTitle").textContent = `Map ${String(m.map_id).padStart(2,'0')}: ${m.name} (${m.width}×${m.height} • BGM ${m.bgm_id} • ${m.events.length} Events)`;
  const ic = document.getElementById("inspectorCanvas");
  ic.width = m.width * 24;
  ic.height = m.height * 24;
  const ictx = ic.getContext("2d");
  ictx.fillStyle = "#000";
  ictx.fillRect(0, 0, ic.width, ic.height);

  const atlas = getImg(IMGS.tilesets[m.tileset_atlas]);
  const showL1 = document.getElementById("chkInspL1").checked;
  const showL2 = document.getElementById("chkInspL2").checked;
  const showEv = document.getElementById("chkInspEv").checked;
  const showPass = document.getElementById("chkInspPass").checked;

  for (let y = 0; y < m.height; y++) {
    for (let x = 0; x < m.width; x++) {
      if (showL1) drawTileFromAtlas(ictx, atlas, m.layer1[y][x], x * 24, y * 24);
      if (showL2 && m.layer2[y][x] >= 0) drawTileFromAtlas(ictx, atlas, m.layer2[y][x], x * 24, y * 24);
      if (showPass) {
        const tid = m.layer2[y][x] >= 0 ? m.layer2[y][x] : m.layer1[y][x];
        const pm = m.pass_meta[tid] || 0;
        if ((pm & 0x0F) !== 0) {
          ictx.fillStyle = "rgba(224, 82, 82, 0.35)";
          ictx.fillRect(x * 24, y * 24, 24, 24);
        }
      }
    }
  }

  if (showEv) {
    m.events.forEach((ev, idx) => {
      const pg = ev.pages && ev.pages.length ? ev.pages[ev.pages.length - 1] : null;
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

function onInspectorCanvasClick(e) {
  const m = MAPS[String(state.inspMapId)];
  if (!m) return;
  const ic = document.getElementById("inspectorCanvas");
  const rect = ic.getBoundingClientRect();
  const tx = Math.floor(((e.clientX - rect.left) * (ic.width / rect.width)) / 24);
  const ty = Math.floor(((e.clientY - rect.top) * (ic.height / rect.height)) / 24);
  const idx = m.events.findIndex(ev => ev.x === tx && ev.y === ty);
  if (idx >= 0) {
    inspectEvent(idx);
  }
}

function inspectEvent(evIdx) {
  const m = MAPS[String(state.inspMapId)];
  const ev = m.events[evIdx];
  if (!ev) return;
  state.inspSelectedEvIdx = evIdx;
  renderInspectorMap();

  const detailEl = document.getElementById("inspectorEventDetail");
  const pagesHtml = (ev.pages || []).map(pg => {
    const conds = (pg.conditions || []).map(c => `<span class="badge">${c.desc}</span>`).join(" ") || `<span class="badge">Unconditional (Default)</span>`;
    const dlgs = (pg.dialogues || []).map(d => `<div class="dlg-quote">${d.replace(/</g,'&lt;')}</div>`).join("");
    const ops = (pg.commands || []).filter(c => c.op !== "OP_0x00").slice(0, 25).map(c => {
      if (c.op === "MESSAGE") return `[MESSAGE] (${c.lines.length} lines)`;
      if (c.op === "TELEPORT") return `[TELEPORT] -> Map ${c.map_id} (${c.map_name}) @ (${c.x}, ${c.y})`;
      if (c.op === "SET_SWITCH") return `[SET_SWITCH] Switch[${c.switch_id}] = ${c.value}`;
      if (c.op === "CHANGE_GOLD") return `[CHANGE_GOLD] +${c.amount} Change`;
      if (c.op === "CHOICE") return `[CHOICE] ${c.choices.join(" / ")}`;
      if (c.op === "BATTLE") return `[BATTLE] vs ${c.monster_name} (#${c.monster_id})`;
      return `[${c.op}]`;
    }).join("\n");
    return `
      <div class="panel-box" style="margin-bottom:8px;">
        <div class="panel-title">
          <span>Page ${pg.page_index} (${pg.sprite_type}: 0x${pg.gfx_byte.toString(16).toUpperCase()})</span>
        </div>
        <div style="margin-bottom:6px; display:flex; flex-wrap:wrap; gap:4px;">${conds}</div>
        ${dlgs}
        <div class="code-block">${ops || "No script ops"}</div>
      </div>
    `;
  }).join("");

  detailEl.innerHTML = `
    <div class="panel-title">
      <span>Event #${ev.event_id} @ (${ev.x}, ${ev.y})</span>
      <span class="badge">${ev.is_clone ? 'Cloned Ref #' + ev.ref_id : ev.pages.length + ' Pages'}</span>
    </div>
    ${pagesHtml}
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
          <span class="badge ${m.is_custom ? 'custom' : ''}">${m.is_custom ? 'Custom Anime Maker' : 'Built-in Pal ' + m.palette_idx}</span>
        </div>
        <img src="${IMGS.monsters[m.sprite_file] || ''}" style="height:96px; object-fit:contain;">
        <div style="font-size:11px; color:var(--text-dim); display:grid; grid-template-columns:1fr 1fr; gap:3px;">
          <span>HP: <strong>${m.hp}</strong></span><span>MP: <strong>${m.mp}</strong></span>
          <span>ATK: <strong>${m.atk}</strong></span><span>DEF: <strong>${m.def}</strong></span>
          <span>AGI: <strong>${m.agi}</strong></span><span>MDEF: <strong>${m.mdef}</strong></span>
          <span>EXP: <strong>${m.exp}</strong></span><span>Change: <strong>${m.gold}</strong></span>
        </div>
        <div style="font-size:11px;">Drop: <span class="badge">${m.drop_item_name}</span></div>
        <button class="btn danger" onclick="switchTab('play'); startBattleById(${m.id});">Fight in Battle Engine</button>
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
      <div class="db-card">
        <strong>Class #${c.id}: ${c.name}</strong>
      </div>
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
          Map ${String(h.mapId).padStart(2,'0')}: ${h.mapName} • Event #${h.evId} (${h.x}, ${h.y}) • Page ${h.pageIdx}
        </div>
        <div class="dlg-quote">${h.dlg.replace(/</g,'&lt;')}</div>
      </div>
      <div style="display:flex; flex-direction:column; gap:4px;">
        <button class="btn" onclick="switchTab('maps'); selectInspectorMap(${h.mapId}); inspectEvent(${h.evIdx});">Inspect</button>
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

// --- INITIALIZATION ---
function boot() {
  initParty();
  const selWarp = document.getElementById("selWarpMap");
  selWarp.innerHTML = SYS.map_directory.map(m => `<option value="${m.map_id}">Map ${String(m.map_id).padStart(2,'0')}: ${m.name}</option>`).join("");
  const selBattle = document.getElementById("selTestBattle");
  selBattle.innerHTML = SYS.monsters.map(m => `<option value="${m.id}">#${String(m.id).padStart(2,'0')} ${m.name} (HP ${m.hp})</option>`).join("");
  // Default select Cut-Box (custom monster)
  const cutBox = SYS.monsters.find(m => m.is_custom);
  if (cutBox) selBattle.value = String(cutBox.id);

  updateSidebarUI();
  initInspector();
  showDbSection("monsters");
  runDialogueSearch();
  logMsg("Loaded - W A R R I O R - (KEEN FINE Edition). Click Title Screen or press Enter to start!");
  requestAnimationFrame(renderGameFrame);
}

boot();
</script>
</body>
</html>
"""


def build_godot_project():
    """
    Create a clean Godot 4 project in `output/godot_project/` that loads the
    extracted JSON data and PNG assets.
    """
    GODOT_DIR.mkdir(parents=True, exist_ok=True)
    (GODOT_DIR / "scenes").mkdir(parents=True, exist_ok=True)
    (GODOT_DIR / "scripts").mkdir(parents=True, exist_ok=True)

    # Symlink ../assets, ../data, ../audio into output/godot_project/ so `res://assets` and `res://data` work without duplicating files in git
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
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.

config_version=5

[application]

config/name="- W A R R I O R - (KEEN FINE Edition) [Project Shinbun]"
config/description="Recovered PS1 RPG Maker (SLUS-00640) game by molasses prod. (Colby Shenkle, James Coburn, Matt Olsen)"
run/main_scene="res://scenes/Main.tscn"
config/features=PackedStringArray("4.2", "Forward Plus")

[display]

window/size/viewport_width=960
window/size/viewport_height=640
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

    game_main_gd = """\
extends Node2D
## Godot 4 Runtime Loader & Playable Port for Project Shinbun ("- W A R R I O R -")
## Loads extracted JSON databases (`res://data/system.json`, `res://data/maps/map_XX_*.json`)
## and renders Layer 1, Layer 2, Event Sprites, and Party movement at 24x24 pixel tile scale.

var system_data: Dictionary = {}
var current_map: Dictionary = {}
var current_map_id: int = 1
var player_pos: Vector2i = Vector2i(18, 25)
var switches: Dictionary = {}
var inventory: Dictionary = {1: 1}
var atlas_tex: Texture2D = null
var sprite_cache: Dictionary = {}
var dialogue_text: String = ""

func _ready() -> void:
\tvar f := FileAccess.open("res://data/system.json", FileAccess.READ)
\tif f:
\t\tsystem_data = JSON.parse_string(f.get_as_text())
\tload_map(1, Vector2i(18, 25))

func load_map(map_id: int, spawn: Vector2i) -> void:
\tfor m in system_data.get("map_directory", []):
\t\tif int(m["map_id"]) == map_id:
\t\t\tvar mf := FileAccess.open("res://data/maps/" + m["json_file"], FileAccess.READ)
\t\t\tif mf:
\t\t\t\tcurrent_map = JSON.parse_string(mf.get_as_text())
\t\t\t\tcurrent_map_id = map_id
\t\t\t\tplayer_pos = spawn
\t\t\t\tatlas_tex = load("res://assets/tilesets/" + current_map["tileset_atlas"])
\t\t\t\tqueue_redraw()
\t\t\treturn

func _unhandled_input(event: InputEvent) -> void:
\tif event.is_action_pressed("ui_accept"):
\t\tif dialogue_text != "":
\t\t\tdialogue_text = ""
\t\t\tqueue_redraw()
\t\t\treturn
\t\t_interact()
\tvar dir := Vector2i.ZERO
\tif event.is_action_pressed("ui_up"): dir = Vector2i(0, -1)
\telif event.is_action_pressed("ui_down"): dir = Vector2i(0, 1)
\telif event.is_action_pressed("ui_left"): dir = Vector2i(-1, 0)
\telif event.is_action_pressed("ui_right"): dir = Vector2i(1, 0)
\tif dir != Vector2i.ZERO and dialogue_text == "":
\t\tvar next_pos := player_pos + dir
\t\tif next_pos.x >= 0 and next_pos.y >= 0 and next_pos.x < int(current_map.get("width", 65)) and next_pos.y < int(current_map.get("height", 65)):
\t\t\tplayer_pos = next_pos
\t\t\t_check_step_event()
\t\t\tqueue_redraw()

func _check_step_event() -> void:
\tfor ev in current_map.get("events", []):
\t\tif int(ev["x"]) == player_pos.x and int(ev["y"]) == player_pos.y:
\t\t\t_run_event(ev)
\t\t\treturn

func _interact() -> void:
\tfor ev in current_map.get("events", []):
\t\tif abs(int(ev["x"]) - player_pos.x) <= 1 and abs(int(ev["y"]) - player_pos.y) <= 1:
\t\t\t_run_event(ev)
\t\t\treturn

func _run_event(ev: Dictionary) -> void:
\tvar pages: Array = ev.get("pages", [])
\tif pages.is_empty(): return
\tvar pg: Dictionary = pages[pages.size() - 1]
\tvar dlgs: Array = pg.get("dialogues", [])
\tif not dlgs.is_empty():
\t\tdialogue_text = String(dlgs[0])
\tfor cmd in pg.get("commands", []):
\t\tif cmd.get("op") == "TELEPORT":
\t\t\tload_map(int(cmd["map_id"]), Vector2i(int(cmd["x"]), int(cmd["y"])))
\t\t\treturn
\tqueue_redraw()

func _draw() -> void:
\tif current_map.is_empty() or atlas_tex == null:
\t\treturn
\tvar w := int(current_map["width"])
\tvar h := int(current_map["height"])
\tvar l1: Array = current_map["layer1"]
\tvar l2: Array = current_map["layer2"]
\tfor y in range(h):
\t\tfor x in range(w):
\t\t\tvar tid1 := int(l1[y][x])
\t\t\t_draw_tile(tid1, Vector2(x * 24, y * 24))
\t\t\tvar tid2 := int(l2[y][x])
\t\t\tif tid2 >= 0:
\t\t\t\t_draw_tile(tid2, Vector2(x * 24, y * 24))
\t# Draw player marker
\tdraw_rect(Rect2(player_pos.x * 24 + 2, player_pos.y * 24 + 2, 20, 20), Color.GOLD, false, 2.0)

func _draw_tile(tid: int, pos: Vector2) -> void:
\tvar sx := (tid % 10) * 24
\tvar sy := (tid / 10) * 24
\tdraw_texture_rect_region(atlas_tex, Rect2(pos, Vector2(24, 24)), Rect2(sx, sy, 24, 24))
"""
    (GODOT_DIR / "scripts" / "GameMain.gd").write_text(game_main_gd, encoding="utf-8")


def main():
    print("Building web data bundle from output/data/ and output/assets/...")
    bundle = build_data_bundle()
    WEB_DIR.mkdir(parents=True, exist_ok=True)

    bundle_js = "const GAME_BUNDLE = " + json.dumps(bundle, separators=(",", ":")) + ";\n"
    (WEB_DIR / "game_bundle.js").write_text(bundle_js, encoding="utf-8")

    # 1. Write output/web/index.html (references game_bundle.js)
    web_html = HTML_TEMPLATE.replace(
        "<!-- BUNDLE_SCRIPT_PLACEHOLDER -->",
        '<script src="game_bundle.js"></script>',
    )
    (WEB_DIR / "index.html").write_text(web_html, encoding="utf-8")

    # 2. Build Godot 4 project scaffolding in output/godot_project/
    print("Building Godot 4 project in output/godot_project/...")
    build_godot_project()
    print("Done! Built output/web/index.html and output/godot_project/project.godot.")


if __name__ == "__main__":
    main()
