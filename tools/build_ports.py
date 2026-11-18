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

    audio_meta = {"pitch_table_semitones": [], "sfx_min_pitch": {}}
    manifest_path = AUDIO_DIR / "manifest.json"
    if manifest_path.exists():
        with open(manifest_path) as f:
            raw_m = json.load(f)
            sfx_samples = raw_m.get("sfx_samples", [])
            bgm_tracks = raw_m.get("bgm_tracks", [])
            sfx_min_pitch = {
                str(s["sfx_id"]): int(s.get("min_pitch", 0))
                for s in sfx_samples
                if isinstance(s, dict) and "sfx_id" in s
            }
            audio_meta = {
                "pitch_table_semitones": raw_m.get("pitch_table_semitones", []),
                "bgm_count": len(bgm_tracks) if isinstance(bgm_tracks, list) else len(raw_m.get("bgm", {})),
                "sfx_count": len(sfx_samples) if isinstance(sfx_samples, list) else len(raw_m.get("sfx", {})),
                "sfx_min_pitch": sfx_min_pitch,
            }

    images = {
        "title": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_00_custom_title.png"),
        "battle_bg_1": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_01.png"),
        "battle_bg_6": encode_png_b64(ASSETS_DIR / "backgrounds" / "background_06.png"),
        "backgrounds": {},
        "tilesets": {},
        "sprites": {},
        "monsters": {},
        "effects": {},
        "ui": {},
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

    fx_dir = ASSETS_DIR / "effects"
    if fx_dir.exists():
        for p in sorted(fx_dir.glob("*.png")):
            images["effects"][p.name] = encode_png_b64(p)

    ui_dir = ASSETS_DIR / "ui"
    if ui_dir.exists():
        for p in sorted(ui_dir.glob("*.png")):
            images["ui"][p.name] = encode_png_b64(p)

    return {
        "system": system_data,
        "maps": maps_by_id,
        "audioMeta": audio_meta,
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
    position: relative; border: 2px solid #485474; border-radius: 6px;
    box-shadow: 0 12px 36px rgba(0,0,0,0.8); background: #000;
    max-width: 100%;
  }
  #gameCanvas {
    width: 624px; max-width: 100%; height: auto; aspect-ratio: 312 / 216;
    display: block; image-rendering: pixelated; image-rendering: crisp-edges;
    touch-action: manipulation; -webkit-touch-callout: none; -webkit-user-select: none; user-select: none;
    -webkit-tap-highlight-color: transparent;
  }
  canvas { display: block; image-rendering: pixelated; image-rendering: crisp-edges; max-width: 100%; height: auto; }
  .controls-bar {
    margin-top: 10px; display: flex; flex-wrap: wrap; gap: 10px; align-items: center; justify-content: center;
    user-select: none; -webkit-user-select: none; -webkit-touch-callout: none;
  }
  .dpad-grid {
    display: grid; grid-template-columns: repeat(3, 40px); grid-template-rows: repeat(3, 34px); gap: 3px;
    touch-action: none; -webkit-touch-callout: none;
  }
  .dpad-btn {
    background: #232a3c; color: #e8ecf4; border: 1px solid #455170; border-radius: 5px;
    font-size: 14px; font-weight: 700; cursor: pointer; touch-action: none;
    user-select: none; -webkit-user-select: none; -webkit-touch-callout: none;
    -webkit-tap-highlight-color: transparent;
    display: flex; align-items: center; justify-content: center;
  }
  .dpad-btn:active, .dpad-btn.held { background: #3b5998; border-color: var(--accent-cyan); }
  .action-pad { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: center; -webkit-touch-callout: none; user-select: none; -webkit-user-select: none; }
  .btn {
    background: var(--bg-card); color: var(--text); border: 1px solid var(--border);
    padding: 7px 12px; border-radius: 5px; cursor: pointer; font-size: 12px; font-weight: 600;
    touch-action: manipulation; user-select: none; -webkit-user-select: none; -webkit-touch-callout: none;
    -webkit-tap-highlight-color: transparent;
  }
  .btn:hover { border-color: var(--accent-cyan); }
  .btn.primary { background: #2b4c7e; border-color: #4a78bd; }
  .btn.gold { background: #6b531b; border-color: #f0c654; color: #fff6d1; }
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
          <canvas id="gameCanvas" width="312" height="216"></canvas>
        </div>
        <div class="controls-bar">
          <div class="dpad-grid" aria-label="Directional Pad">
            <div></div>
            <button class="dpad-btn" data-dir="0" title="Up (W / ArrowUp)">&#9650;</button>
            <div></div>
            <button class="dpad-btn" data-dir="3" title="Left (A / ArrowLeft)">&#9664;</button>
            <button class="dpad-btn" onclick="gameAction()" title="Check / Confirm" style="font-size:11px;background:#2b4c7e;">A</button>
            <button class="dpad-btn" data-dir="1" title="Right (D / ArrowRight)">&#9654;</button>
            <div></div>
            <button class="dpad-btn" data-dir="2" title="Down (S / ArrowDown)">&#9660;</button>
            <div></div>
          </div>
          <div class="action-pad">
            <button class="btn primary" onclick="gameAction()">Check / OK (Space)</button>
            <button class="btn gold" id="btnMenuToggle" onclick="toggleGameMenu()">Menu (M)</button>
            <button class="btn" onclick="handleBackCancel()">Back (Esc)</button>
            <button class="btn" id="btnAudio" onclick="toggleAudio()">Audio: ON</button>
            <label style="font-size:12px; display:flex; align-items:center; gap:4px;">
              <input type="checkbox" id="chkNoclip" onchange="state.noclip=this.checked"> Walk Through Walls
            </label>
            <label style="font-size:12px; display:flex; align-items:center; gap:4px;">
              <input type="checkbox" id="chkEncounters" checked onchange="state.encountersEnabled=this.checked"> Random Battles
            </label>
          </div>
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
        <div class="list-item" id="dbNav-magics" onclick="showDbSection('magics')"><span>Moves (Skills/Magic)</span><span class="badge">62</span></div>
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
const AUDIO_META = GAME_BUNDLE.audioMeta || { pitch_table_semitones: [] };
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
  Object.values(IMGS.effects || {}).forEach(getImg);
  Object.values(IMGS.ui || {}).forEach(getImg);
  getImg(IMGS.title);
}

// PS1 facing convention: 0=Up (0,-1), 1=Right (1,0), 2=Down (0,1), 3=Left (-1,0)
const PS1_DIRS = [[0, -1], [1, 0], [0, 1], [-1, 0]];
const EFFECT_NAMES = [
  "Explosion", "Lightning", "Death", "Quake", "Teleport", "Blast",
  "Doves", "Whirlwind", "Splash", "Sparkle", "Rain", "Dragon"
];

const BGM_VOL_TABLE = [9, 19, 28, 38, 47, 57, 66, 76, 85, 95];
const BGM_TEMPO_PCT = [5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200];

const state = {
  screen: "title", // "title" | "map" | "battle" | "shop" | "menu" | "save" | "credits" | "gameover"
  titleAnimStart: Date.now(),
  mapId: 1,
  x: 18,
  y: 2,
  walkFromX: 18,
  walkFromY: 2,
  walkProgress: 1.0,
  facing: 2,
  heroVisible: true,
  heroGhost: false,
  heroFlashUntil: 0,
  heroGfxOverride: {},
  animFrame: 0,
  gold: 0,
  noclip: false,
  encountersEnabled: true,
  escapeProhibited: false,
  stepCount: 0,
  switches: {},
  inventory: {},
  party: [],
  evRuntime: {},
  disabledEvents: {},
  scriptStack: [],
  dialogueQueue: [],
  waitUntil: 0,
  tint: { r: 128, g: 128, b: 128 },
  tintAnim: null,
  camOffset: { x: 0, y: 0 },
  camOffsetAnim: null,
  panAnim: null,
  heroMoveQueue: [],
  heroStepAnim: null,
  transitionAnim: null,
  shakeUntil: 0,
  flashColor: "#ffffff",
  flashUntil: 0,
  activeEffects: [],
  weatherSub: 0,
  lastBattleWon: true,
  battle: null,
  shop: null,
  menu: { tab: "main", mainCursor: 0, subCursor: 0, heroIdx: 0, msg: "" },
  credits: null,
  heldDirs: [],
  lastStepTime: 0,
  audioEnabled: true,
  audioUnlocked: false,
  currentBgmId: 0,
  bgmVolume: 1.0,
  bgmVolAnim: null,
  bgmRate: 1.0,
  bgmReverb: { type: 0, depth: 0 },
  inspMapId: 1,
  inspSelectedEvIdx: -2,
  uiChoiceCursor: 0,
};

// --- PS1 REAL AUDIO (.OGG BGM & .WAV SFX WITH PITCH TABLE) ---
let audioCtx = null;
let bgmAudio = null;
const sfxBuffers = {};
const sfxPending = {};

function getAudioCtx() {
  if (!audioCtx && typeof window !== "undefined") {
    const Ctx = window.AudioContext || window.webkitAudioContext;
    if (Ctx) audioCtx = new Ctx();
  }
  return audioCtx;
}

function applyBgmAudioProps() {
  if (!bgmAudio) return;
  bgmAudio.volume = Math.max(0, Math.min(1, state.bgmVolume * 0.65));
  bgmAudio.preservesPitch = false;
  try {
    bgmAudio.playbackRate = Math.max(0.0625, Math.min(2.0, state.bgmRate));
  } catch (e) {
    try {
      bgmAudio.playbackRate = Math.max(0.5, Math.min(2.0, state.bgmRate));
    } catch (_) {}
  }
}

function unlockAudio() {
  state.audioUnlocked = true;
  const ac = getAudioCtx();
  if (ac && ac.state === "suspended") ac.resume().catch(() => {});
  if (state.audioEnabled && bgmAudio && bgmAudio.paused && state.currentBgmId > 0) {
    applyBgmAudioProps();
    bgmAudio.play().catch(() => {});
  } else if (state.audioEnabled && state.currentBgmId > 0 && !bgmAudio) {
    playBgmTrack(state.currentBgmId);
  }
}

function playBgmTrack(bgmId) {
  if (bgmId <= 0) {
    state.currentBgmId = 0;
    state.bgmVolAnim = null;
    if (bgmAudio) { bgmAudio.pause(); bgmAudio.currentTime = 0; }
    return;
  }
  state.bgmVolume = 1.0;
  state.bgmVolAnim = null;
  state.bgmRate = 1.0;
  state.currentBgmId = bgmId;
  if (!state.audioEnabled || typeof Audio === "undefined") return;
  const srcUrl = `audio/bgm/bgm_${String(bgmId).padStart(2, "0")}.ogg`;
  if (!bgmAudio) {
    bgmAudio = new Audio();
    bgmAudio.loop = true;
  }
  if (!bgmAudio.src.endsWith(srcUrl)) {
    bgmAudio.src = srcUrl;
    bgmAudio.load();
  }
  applyBgmAudioProps();
  if (state.audioUnlocked) bgmAudio.play().catch(() => {});
}

function playSfxWav(sfxId, pitchParam = 10) {
  if (!sfxId || sfxId <= 0) return;
  const idClamp = Math.max(1, Math.min(78, sfxId));
  const minMap = AUDIO_META.sfx_min_pitch || {};
  const minPitch = typeof minMap[String(idClamp)] === "number" ? minMap[String(idClamp)] : 0;
  const clampedParam = Math.max(minPitch, Math.min(18, Math.round(pitchParam)));
  const pt = AUDIO_META.pitch_table_semitones || [];
  const semis = (clampedParam >= 0 && clampedParam < pt.length) ? pt[clampedParam] : 0;
  const rate = Math.pow(2, semis / 12);
  if (!state.audioEnabled || typeof window === "undefined") return;
  const url = `audio/sfx/sfx_${String(idClamp).padStart(3, "0")}.wav`;

  const ac = getAudioCtx();
  if (ac && typeof fetch === "function" && window.location.protocol !== "file:") {
    if (sfxBuffers[idClamp]) {
      try {
        if (ac.state === "suspended") ac.resume().catch(() => {});
        const src = ac.createBufferSource();
        src.buffer = sfxBuffers[idClamp];
        src.playbackRate.value = rate;
        const g = ac.createGain();
        g.gain.value = 0.72;
        src.connect(g);
        g.connect(ac.destination);
        src.start();
        return;
      } catch (e) {}
    } else if (!sfxPending[idClamp]) {
      sfxPending[idClamp] = true;
      fetch(url).then(r => r.ok ? r.arrayBuffer() : null).then(ab => {
        if (!ab) return null;
        return ac.decodeAudioData(ab);
      }).then(buf => {
        if (buf) {
          sfxBuffers[idClamp] = buf;
          const src = ac.createBufferSource();
          src.buffer = buf;
          src.playbackRate.value = rate;
          const g = ac.createGain();
          g.gain.value = 0.72;
          src.connect(g);
          g.connect(ac.destination);
          src.start();
        }
      }).catch(() => {});
      return;
    }
  }
  if (typeof Audio !== "undefined") {
    try {
      const el = new Audio(url);
      el.volume = 0.7;
      el.preservesPitch = false;
      el.playbackRate = rate;
      el.play().catch(() => {});
    } catch (e) {}
  }
}

function toggleAudio() {
  unlockAudio();
  state.audioEnabled = !state.audioEnabled;
  const btn = typeof document !== "undefined" ? document.getElementById("btnAudio") : null;
  if (state.audioEnabled) {
    if (btn) btn.textContent = "Audio: ON";
    const m = MAPS[String(state.mapId)];
    if (state.currentBgmId > 0) playBgmTrack(state.currentBgmId);
    else if (m && m.bgm_id > 0) playBgmTrack(m.bgm_id);
  } else {
    if (btn) btn.textContent = "Audio: OFF";
    if (bgmAudio) bgmAudio.pause();
  }
}

// --- HEROES, EQUIP & STATS ---
function getItemSlotKind(it) {
  if (!it) return "key_item";
  if (it.slot_kind) return it.slot_kind;
  const lo = it.type & 0x0F;
  if (lo === 1) return "rhand";
  if (lo === 2) return "body";
  if (lo === 3) return "lhand";
  if (lo === 4) return "head";
  if (lo === 5) return "acc";
  if (lo === 6 || lo === 7 || lo === 10) return "consumable";
  return it.power > 0 ? "consumable" : "key_item";
}

function isEquippableSlot(kind) {
  return kind === "rhand" || kind === "body" || kind === "lhand" || kind === "head" || kind === "acc";
}

function canHeroEquip(h, it) {
  if (!h || !it) return false;
  if (!isEquippableSlot(getItemSlotKind(it))) return false;
  if (!it.equip_mask) return true;
  return (it.equip_mask & (1 << (h.id - 1))) !== 0;
}

function createHeroInstance(heroId) {
  const h = SYS.heroes.find(x => x.id === heroId) || SYS.heroes[0];
  const slots = h.initial_equip_slots || {};
  const initIds = h.initial_equip_ids || [];
  const eq = {
    head: slots.head ?? initIds[0] ?? 0,
    body: slots.body ?? initIds[1] ?? 0,
    rhand: slots.rhand ?? initIds[2] ?? 0,
    lhand: slots.lhand ?? initIds[3] ?? 0,
    acc1: slots.acc1 ?? initIds[4] ?? 0,
    acc2: slots.acc2 ?? initIds[5] ?? 0,
  };
  return {
    id: h.id,
    name: h.name,
    class_id: h.class_id || 1,
    class_name: h.class_name,
    level: h.initial_level || 1,
    sprite_file: h.sprite_file,
    hp: h.base_stats.hp,
    maxHp: h.base_stats.hp,
    mp: h.base_stats.mp,
    maxMp: h.base_stats.mp,
    str: h.base_stats.str,
    def: h.base_stats.def,
    sta: h.base_stats.sta || h.base_stats.hp || 10,
    int: h.base_stats.int || h.base_stats.mp || 10,
    agi: h.base_stats.agi,
    mojo: h.base_stats.mojo || 10,
    mdef: h.base_stats.mdef || 0,
    growth: h.growth || [2, 2, 4, 1, 1, 1, 1],
    learn_table: h.learn_table || [],
    exp: 0,
    equip: eq,
    magics: [...(h.initial_magic_ids || [])],
  };
}

function applyHeroLevelUps(h) {
  let leveled = false;
  const cls = (SYS.classes || []).find(c => c.id === h.class_id);
  const smods = (cls && cls.stat_mods) || [0, 0, 0, 0, 0, 0, 0];
  const gr = h.growth || [2, 2, 4, 1, 1, 1, 1];
  while (h.level < 99 && h.exp >= h.level * h.level * 20) {
    h.level++;
    leveled = true;
    const dStr = Math.max(0, (gr[0] || 0) + (smods[0] || 0));
    const dDef = Math.max(0, (gr[1] || 0) + (smods[1] || 0));
    const dHp = Math.max(1, (gr[2] || 0) + (smods[2] || 0));
    const dMp = Math.max(0, (gr[3] || 0) + (smods[3] || 0));
    const dAgi = Math.max(0, (gr[4] || 0) + (smods[4] || 0));
    const dMojo = Math.max(0, (gr[5] || 0) + (smods[5] || 0));
    const dMdef = Math.max(0, (gr[6] || 0) + (smods[6] || 0));
    h.str += dStr;
    h.def += dDef;
    h.maxHp += dHp; h.hp = Math.min(h.maxHp, h.hp + dHp);
    h.maxMp += dMp; h.mp = Math.min(h.maxMp, h.mp + dMp);
    h.sta += dHp;
    h.int += dMp;
    h.agi += dAgi;
    h.mojo += dMojo;
    h.mdef = (h.mdef || 0) + dMdef;
    (h.learn_table || []).forEach(entry => {
      if (entry.level <= h.level && !h.magics.includes(entry.magic_id)) {
        h.magics.push(entry.magic_id);
        logMsg(`${h.name} learned ${(SYS.terminology && SYS.terminology.moves) || "Move"}: ${entry.magic_name}!`);
      }
    });
  }
  if (leveled) {
    const luSfx = (SYS.config && SYS.config.level_up_sfx) ? SYS.config.level_up_sfx : 75;
    playSfxWav(luSfx, 10);
  }
  return leveled;
}

function getHeroAtk(h) {
  let bonus = 0;
  Object.values(h.equip || {}).forEach(iid => {
    const it = iid ? SYS.items.find(x => x.id === iid) : null;
    if (it && getItemSlotKind(it) === "rhand") bonus += Math.max(0, it.power || 0);
  });
  return h.str + bonus;
}

function getHeroDef(h) {
  let bonus = 0;
  Object.values(h.equip || {}).forEach(iid => {
    const it = iid ? SYS.items.find(x => x.id === iid) : null;
    if (it && ["body", "lhand", "head", "acc"].includes(getItemSlotKind(it))) bonus += Math.max(0, it.power || 0);
  });
  return h.def + bonus;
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
    } else if (t === "party_size_eq") {
      if ((ctxEnv.party || []).length !== (c.amount || 1)) return false;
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

function getMapObjectMeta(spriteId) {
  if (spriteId === null || spriteId === undefined) return null;
  const tbl = SYS.map_objects || {};
  return tbl[String(spriteId)] || null;
}

function getEventRenderMeta(ev, idx, pgOverride) {
  const m = MAPS[String(state.mapId)];
  const evIdx = typeof idx === "number" ? idx : (m ? m.events.indexOf(ev) : -1);
  const rt = evIdx >= 0 ? state.evRuntime[evIdx] : null;
  const pg = pgOverride !== undefined ? pgOverride : getActivePage(ev);
  if (!pg) return { pg: null, stype: "none", sprId: 0, sfile: null, widthTiles: 1 };
  const hasOverride = rt && rt.spriteType !== null && rt.spriteType !== undefined;
  const stype = hasOverride ? rt.spriteType : (pg.sprite_type || "none");
  const sprId = hasOverride ? (rt.spriteId ?? 0) : (pg.sprite_id ?? 0);
  const sfile = hasOverride ? rt.gfxFile : pg.sprite_file;
  const objMeta = stype === "map_object" ? getMapObjectMeta(sprId) : null;
  const widthTiles = stype === "map_object" && ((objMeta && objMeta.width >= 48) || sprId >= 0x72) ? 2 : 1;
  return { pg, stype, sprId, sfile, objMeta, widthTiles };
}

function getEventCoords(ev, idx) {
  const m = MAPS[String(state.mapId)];
  const evIdx = typeof idx === "number" ? idx : (m ? m.events.indexOf(ev) : -1);
  const rt = evIdx >= 0 ? state.evRuntime[evIdx] : null;
  return rt ? { x: rt.x, y: rt.y } : { x: ev.x, y: ev.y };
}

function syncEventRuntimePage(ev, idx) {
  const rt = state.evRuntime[idx];
  if (!rt) return;
  const pg = getActivePage(ev);
  const pIdx = pg ? pg.page_index : -1;
  if (rt.lastPageIdx !== pIdx) {
    rt.lastPageIdx = pIdx;
    rt.gfxFile = null;
    rt.spriteType = null;
    rt.spriteId = null;
    rt.hidden = false;
    const isSpeaking = state.dialogueQueue.length > 0 && state.dialogueQueue[0].event === ev;
    if (!isSpeaking && pg && typeof pg.initial_facing === "number") {
      rt.facing = pg.initial_facing & 3;
    }
  }
}

function isBlockingEvent(ev, idx, checkX, checkY) {
  const m = MAPS[String(state.mapId)];
  const evIdx = typeof idx === "number" ? idx : (m ? m.events.indexOf(ev) : -1);
  const rt = evIdx >= 0 ? state.evRuntime[evIdx] : null;
  if (rt && rt.hidden) return false;
  const meta = getEventRenderMeta(ev, evIdx);
  const pg = meta.pg;
  if (!pg || !meta.stype || meta.stype === "none") return false;
  if (pg.is_ghost) return false;
  if (meta.stype === "map_object") {
    const om = meta.objMeta;
    if (!om) return true;
    const pos = getEventCoords(ev, evIdx);
    if (typeof checkX === "number" && meta.widthTiles > 1 && checkX === pos.x + 1) {
      return !om.passable_right;
    }
    return !om.passable;
  }
  const tr = pg.trigger_byte & 7;
  if (tr === 3 || tr === 4) return false; // Use Item / underfoot non-object events remain walkable
  return meta.stype === "builtin_char" || meta.stype === "custom_char";
}

function findEventsAt(m, tx, ty) {
  const list = [];
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    syncEventRuntimePage(ev, idx);
    const pos = getEventCoords(ev, idx);
    const pg = getActivePage(ev);
    const meta = getEventRenderMeta(ev, idx, pg);
    const hitsX = pos.x === tx || (meta.widthTiles > 1 && pos.x + 1 === tx);
    if (hitsX && pos.y === ty) list.push({ ev, idx, pg, meta });
  }
  return list;
}

function findEventAt(m, tx, ty) {
  const hits = findEventsAt(m, tx, ty);
  for (const h of hits) {
    if (h.pg && ((h.pg.trigger_byte & 7) > 0 || (h.pg.commands && h.pg.commands.length > 0))) return h.ev;
  }
  return hits.length ? hits[0].ev : null;
}

function triggerDirAllows(pg, moveDir) {
  if (!pg || moveDir < 0 || moveDir > 3) return true;
  const mask = pg.trigger_dir_mask;
  if (!mask) return true;
  // Entry side into target tile when stepping in moveDir: (moveDir + 2) & 3 -> 0=Top(0x08), 1=Right(0x10), 2=Below(0x20), 3=Left(0x40)
  const reqBit = 0x08 << ((moveDir + 2) & 3);
  return (mask & reqBit) !== 0;
}

// --- MAP LOADING, NEW GAME & INTRO EXECUTION ---
function playTitleBgm() {
  const titleBgm = (SYS.title_edit && SYS.title_edit.bgm_id) || 0;
  playBgmTrack(titleBgm);
}

function startNewGame(skipPump) {
  if (!skipPump) unlockAudio();
  const titleBgm = (SYS.title_edit && SYS.title_edit.bgm_id) || 0;
  if (titleBgm > 0 && (state.screen !== "title" || state.currentBgmId !== titleBgm)) {
    playBgmTrack(titleBgm);
  }
  const su = SYS.startup || { map_id: 1, x: 18, y: 2, facing: 2, initial_party_hero_ids: [1], initial_gold: 0 };
  state.switches = {};
  state.inventory = {};
  state.heroVisible = true;
  state.heroGhost = false;
  state.heroFlashUntil = 0;
  state.heroGfxOverride = {};
  state.escapeProhibited = false;
  state.gold = typeof su.initial_gold === "number" ? su.initial_gold : 0;
  state.stepCount = 0;
  state.tint = { r: 128, g: 128, b: 128 };
  state.tintAnim = null;
  state.camOffset = { x: 0, y: 0 };
  state.camOffsetAnim = null;
  state.panAnim = null;
  state.heroMoveQueue = [];
  state.heroStepAnim = null;
  state.transitionAnim = null;
  state.flashUntil = 0;
  state.shakeUntil = 0;
  state.activeEffects = [];
  state.weatherSub = 0;
  state.dialogueQueue = [];
  state.scriptStack = [];
  state.battle = null;
  state.shop = null;
  state.credits = null;
  state.waitUntil = 0;
  const heroIds = (su.initial_party_hero_ids && su.initial_party_hero_ids.length) ? su.initial_party_hero_ids : [1];
  state.party = heroIds.map(createHeroInstance);
  warpToMap(su.map_id, su.x, su.y, su.facing, true, skipPump, 0);
}

function warpToMap(mapId, tx, ty, tdir, runIntro = true, skipPump = false, transition = -1) {
  const m = MAPS[String(mapId)];
  if (!m) return;
  state.screen = "map";
  state.mapId = mapId;
  state.scriptStack = [];
  state.dialogueQueue = [];
  state.disabledEvents = {};
  state.camOffset = { x: 0, y: 0 };
  state.camOffsetAnim = null;
  state.panAnim = null;
  state.heroMoveQueue = [];
  state.heroStepAnim = null;
  state.activeEffects = [];
  state.weatherSub = 0;
  state.escapeProhibited = false;
  state.waitUntil = 0;
  if (!skipPump && typeof transition === "number" && transition >= 0) {
    const ttype = transition & 3;
    const dur = ttype === 0 ? 180 : (ttype === 1 ? 450 : 420);
    state.transitionAnim = { type: ttype, startAt: Date.now(), dur };
  } else {
    state.transitionAnim = null;
  }
  state.evRuntime = m.events.map((ev, idx) => {
    const pg = getActivePage(ev);
    return {
      x: ev.x, y: ev.y,
      walkFromX: ev.x, walkFromY: ev.y, walkProgress: 1.0,
      moveQueue: [], stepAnim: null,
      facing: pg && typeof pg.initial_facing === "number" ? (pg.initial_facing & 3) : 2,
      gfxFile: null, spriteType: null, spriteId: null, hidden: false,
      animFrame: 1, flashUntil: 0, moveDir: (pg && (pg.move_type === 2 ? 1 : 2)) || 2,
      nextMoveAt: Date.now() + 500 + (idx % 7) * 140,
      lastPageIdx: pg ? pg.page_index : -1,
    };
  });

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
  state.walkFromX = state.x;
  state.walkFromY = state.y;
  state.walkProgress = 1.0;
  if (typeof tdir === "number" && tdir >= 0 && tdir <= 3) {
    state.facing = tdir;
  }

  if (typeof document !== "undefined") {
    const sel = document.getElementById("selWarpMap");
    if (sel) sel.value = String(mapId);
  }
  logMsg(`Entered Map ${mapId}: ${m.name} (${state.x}, ${state.y})`);
  if (m.bgm_id > 0) playBgmTrack(m.bgm_id);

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
  state.titleAnimStart = Date.now();
  state.dialogueQueue = [];
  state.scriptStack = [];
  state.battle = null;
  state.shop = null;
  state.credits = null;
  state.activeEffects = [];
  state.weatherSub = 0;
  state.waitUntil = 0;
  state.tint = { r: 128, g: 128, b: 128 };
  state.tintAnim = null;
  state.camOffsetAnim = null;
  state.panAnim = null;
  state.heroMoveQueue = [];
  state.heroStepAnim = null;
  state.transitionAnim = null;
  state.bgmVolAnim = null;
  playTitleBgm();
}

function isTilePassable(m, tx, ty) {
  if (tx < 0 || ty < 0 || tx >= m.width || ty >= m.height) return false;
  if (state.noclip) return true;
  if (m.passable && m.passable[ty] && m.passable[ty][tx] === 0) return false;
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    const pos = getEventCoords(ev, idx);
    const meta = getEventRenderMeta(ev, idx);
    const hitsX = pos.x === tx || (meta.widthTiles > 1 && pos.x + 1 === tx);
    if (hitsX && pos.y === ty && isBlockingEvent(ev, idx, tx, ty)) {
      return false;
    }
  }
  return true;
}

function isNpcTilePassable(m, tx, ty, selfIdx) {
  if (tx < 0 || ty < 0 || tx >= m.width || ty >= m.height) return false;
  if (tx === state.x && ty === state.y) return false;
  if (m.passable && m.passable[ty] && m.passable[ty][tx] === 0) return false;
  for (let idx = 0; idx < m.events.length; idx++) {
    if (idx === selfIdx) continue;
    const ev = m.events[idx];
    const pos = getEventCoords(ev, idx);
    const meta = getEventRenderMeta(ev, idx);
    const hitsX = pos.x === tx || (meta.widthTiles > 1 && pos.x + 1 === tx);
    if (hitsX && pos.y === ty && isBlockingEvent(ev, idx, tx, ty)) return false;
  }
  return true;
}

function tickNpcs(now) {
  if (state.screen !== "map" || state.scriptStack.length > 0 || state.dialogueQueue.length > 0) return;
  const m = MAPS[String(state.mapId)];
  if (!m) return;
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    const rt = state.evRuntime[idx];
    if (!rt || rt.hidden) continue;
    syncEventRuntimePage(ev, idx);
    const pg = getActivePage(ev);
    if (!pg) continue;
    const mt = pg.move_type || 0;
    if (mt === 0) continue;
    if (now < rt.nextMoveAt) continue;
    rt.nextMoveAt = now + (mt === 6 ? 260 : (mt === 7 ? 300 : 650 + Math.floor(Math.random() * 550)));
    if (mt === 6) {
      rt.animFrame = (rt.animFrame + 1) % 3;
      continue;
    }
    if (mt === 7) {
      rt.flashUntil = rt.flashUntil > now ? 0 : now + 180;
      continue;
    }
    let dir = rt.facing;
    if (mt === 1) {
      dir = Math.floor(Math.random() * 4);
    } else if (mt === 2) {
      dir = (rt.moveDir === 1 || rt.moveDir === 3) ? rt.moveDir : 1;
    } else if (mt === 3) {
      dir = (rt.moveDir === 0 || rt.moveDir === 2) ? rt.moveDir : 2;
    } else if (mt === 4 || mt === 5) {
      const dx = state.x - rt.x;
      const dy = state.y - rt.y;
      const sgn = (mt === 4) ? 1 : -1;
      if (Math.abs(dx) > Math.abs(dy)) dir = (dx * sgn) > 0 ? 1 : 3;
      else if (dy !== 0) dir = (dy * sgn) > 0 ? 2 : 0;
      else continue;
    }
    const [mdx, mdy] = PS1_DIRS[dir] || [0, 0];
    const nx = rt.x + mdx;
    const ny = rt.y + mdy;
    rt.facing = dir;
    if (isNpcTilePassable(m, nx, ny, idx)) {
      rt.walkFromX = rt.x;
      rt.walkFromY = rt.y;
      rt.x = nx;
      rt.y = ny;
      rt.walkProgress = 1.0;
      rt.animFrame = (rt.animFrame + 1) % 3;
    } else if (mt === 2) {
      rt.moveDir = (dir === 1) ? 3 : 1;
      rt.facing = rt.moveDir;
    } else if (mt === 3) {
      rt.moveDir = (dir === 2) ? 0 : 2;
      rt.facing = rt.moveDir;
    }
  }
}

function isScriptBusy() {
  return state.scriptStack.length > 0 || state.dialogueQueue.length > 0 || state.screen !== "map" || hasPendingCutsceneMotion();
}

function moveStep(dx, dy, animateWalk = false) {
  unlockAudio();
  if (state.screen === "title") {
    startNewGame();
    return;
  }
  if (state.screen === "menu") {
    navigateMenu(dx, dy);
    return;
  }
  if (state.screen === "battle" && state.battle) {
    const b = state.battle;
    if (b.subMenu === "moves" || b.subMenu === "stuff") {
      const list = b.subMenu === "moves"
        ? ((state.party[0] && state.party[0].magics) || [])
        : getConsumableInventoryEntries();
      if (dy < 0) b.subCursor = (b.subCursor - 1 + Math.max(1, list.length)) % Math.max(1, list.length);
      else if (dy > 0) b.subCursor = (b.subCursor + 1) % Math.max(1, list.length);
      playSfxWav(1, 10);
    } else if (!b.victory) {
      if (dx < 0 || dy < 0) b.cmdCursor = ((b.cmdCursor || 0) + 4) % 5;
      else if (dx > 0 || dy > 0) b.cmdCursor = ((b.cmdCursor || 0) + 1) % 5;
      playSfxWav(1, 10);
    }
    return;
  }
  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    if (cur.choices) {
      if (dy < 0 || dx < 0) {
        state.uiChoiceCursor = (state.uiChoiceCursor - 1 + cur.choices.length) % cur.choices.length;
        playSfxWav(1, 10);
      } else if (dy > 0 || dx > 0) {
        state.uiChoiceCursor = (state.uiChoiceCursor + 1) % cur.choices.length;
        playSfxWav(1, 10);
      }
    } else if (!animateWalk) {
      advanceDialogue(0);
    }
    return;
  }
  if (state.screen === "shop" && state.shop) {
    if (dy < 0) state.shop.cursor = Math.max(0, state.shop.cursor - 1);
    else if (dy > 0) state.shop.cursor = Math.min(Math.max(0, state.shop.itemIds.length - 1), state.shop.cursor + 1);
    return;
  }
  if (state.screen !== "map" || state.scriptStack.length > 0) return;

  let moveDir = 2;
  if (dy < 0) moveDir = 0;
  else if (dx > 0) moveDir = 1;
  else if (dy > 0) moveDir = 2;
  else if (dx < 0) moveDir = 3;

  state.facing = moveDir;
  state.animFrame = (state.animFrame + 1) % 3;
  const m = MAPS[String(state.mapId)];
  const nx = state.x + dx;
  const ny = state.y + dy;

  // Touch trigger (trigger_byte & 7 === 1) checks entry direction mask even on wall/solid doorway/blocking tiles!
  if (!state.noclip) {
    const targetHits = findEventsAt(m, nx, ny);
    for (const h of targetHits) {
      if (h.pg && (h.pg.trigger_byte & 7) === 1 && triggerDirAllows(h.pg, moveDir)) {
        if (!isTilePassable(m, nx, ny) || isBlockingEvent(h.ev, h.idx, nx, ny)) {
          updateSidebarUI();
          executeEvent(h.ev, "touch");
          return;
        }
      }
    }
  }

  if (isTilePassable(m, nx, ny)) {
    state.walkFromX = state.x;
    state.walkFromY = state.y;
    state.walkProgress = animateWalk ? 0.0 : 1.0;
    state.x = nx;
    state.y = ny;
    state.stepCount++;
    updateSidebarUI();

    const stepHits = findEventsAt(m, nx, ny);
    for (const h of stepHits) {
      if (h.pg && (h.pg.trigger_byte & 7) === 1 && triggerDirAllows(h.pg, moveDir)) {
        executeEvent(h.ev, "touch");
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

function getConsumableInventoryEntries() {
  return Object.entries(state.inventory).filter(([id, q]) => {
    if (q <= 0) return false;
    const it = SYS.items.find(x => x.id === parseInt(id));
    return it && (getItemSlotKind(it) === "consumable" || getItemSlotKind(it) === "tool");
  });
}

function gameAction() {
  unlockAudio();
  if (state.screen === "title") { startNewGame(); return; }
  if (state.screen === "credits" || state.screen === "gameover") { resetToTitle(); return; }
  if (state.screen === "save") { performSaveSlot(); return; }
  if (state.screen === "shop" && state.shop) {
    const iid = state.shop.itemIds[state.shop.cursor];
    if (iid) buyShopItem(iid);
    return;
  }
  if (state.screen === "menu") { confirmMenuAction(); return; }
  if (state.screen === "battle") {
    const b = state.battle;
    if (!b) return;
    if (b.victory) { battleAction("done"); return; }
    if (b.subMenu === "moves") {
      const mgs = (state.party[0] && state.party[0].magics) || [];
      if (mgs.length) {
        const mid = mgs[Math.min(b.subCursor || 0, mgs.length - 1)];
        battleAction("cast_magic", mid);
      }
      return;
    }
    if (b.subMenu === "stuff") {
      const entries = getConsumableInventoryEntries();
      if (entries.length) {
        const iid = parseInt(entries[Math.min(b.subCursor || 0, entries.length - 1)][0]);
        battleAction("use_item", iid);
      }
      return;
    }
    battleAction(["attack", "moves_menu", "juke", "stuff_menu", "flee"][b.cmdCursor || 0]);
    return;
  }

  if (state.dialogueQueue.length > 0) {
    const cur = state.dialogueQueue[0];
    advanceDialogue(cur.choices ? state.uiChoiceCursor : 0);
    return;
  }
  // WAIT command blocks controller input until timer expires
  if (state.scriptStack.length > 0) {
    return;
  }

  const m = MAPS[String(state.mapId)];
  const [dx, dy] = PS1_DIRS[state.facing] || [0, 1];
  const tx = state.x + dx;
  const ty = state.y + dy;

  // Check trigger (trigger_byte & 7 === 2)
  const isCheckTrig = (pg) => {
    if (!pg) return false;
    return (pg.trigger_byte & 7) === 2;
  };

  let picked = null;
  for (const h of findEventsAt(m, tx, ty)) {
    if (isCheckTrig(h.pg) && triggerDirAllows(h.pg, state.facing)) { picked = h; break; }
  }
  if (!picked) {
    for (const h of findEventsAt(m, state.x, state.y)) {
      if (isCheckTrig(h.pg)) { picked = h; break; }
    }
  }
  if (picked) {
    // Turn NPC to face hero when checked unless explicitly marked fixed_facing
    const rt = state.evRuntime[picked.idx];
    const st = (rt && rt.spriteType) ? rt.spriteType : picked.pg.sprite_type;
    const isFixed = !!picked.pg.fixed_facing;
    if (rt && !isFixed && (st === "builtin_char" || st === "custom_char")) {
      rt.facing = (state.facing + 2) & 3;
    }
    executeEvent(picked.ev, "check");
  } else {
    logMsg(`Nothing at (${tx}, ${ty}).`);
  }
}

function handleBackCancel() {
  unlockAudio();
  if (state.screen === "menu") {
    if (state.menu.tab !== "main") {
      state.menu.tab = "main";
      state.menu.msg = "";
      playSfxWav(2, 10);
    } else {
      state.screen = "map";
      playSfxWav(2, 10);
    }
    return;
  }
  if (state.screen === "shop") { closeShop(); return; }
  if (state.screen === "save") { state.screen = "map"; pumpScript(); return; }
  if (state.screen === "battle" && state.battle && !state.battle.victory) {
    if (state.battle.subMenu) {
      state.battle.subMenu = null;
      playSfxWav(2, 10);
      return;
    }
    battleAction("flee");
  }
}

function toggleGameMenu() {
  unlockAudio();
  if (state.screen === "menu") {
    state.screen = "map";
    playSfxWav(2, 10);
    return;
  }
  if (state.screen === "map" && state.scriptStack.length === 0 && state.dialogueQueue.length === 0) {
    state.screen = "menu";
    state.menu = { tab: "main", mainCursor: 0, subCursor: 0, heroIdx: 0, msg: "" };
    playSfxWav(1, 10);
  }
}

function navigateMenu(dx, dy) {
  const m = state.menu;
  if (dx !== 0 && state.party.length > 1 && (m.tab === "equip" || m.tab === "status" || m.tab === "moves")) {
    m.heroIdx = (m.heroIdx + (dx > 0 ? 1 : -1) + state.party.length) % state.party.length;
    playSfxWav(1, 10);
    return;
  }
  if (dy === 0) return;
  let maxLen = 5;
  if (m.tab === "main") maxLen = 5;
  else if (m.tab === "stuff") maxLen = Math.max(1, Object.entries(state.inventory).filter(([, q]) => q > 0).length);
  else if (m.tab === "moves") maxLen = Math.max(1, ((state.party[m.heroIdx] || {}).magics || []).length);
  else if (m.tab === "equip") maxLen = Math.max(1, Object.entries(state.inventory).filter(([id, q]) => q > 0 && isEquippableSlot(getItemSlotKind(SYS.items.find(x => x.id === parseInt(id))))).length);
  else if (m.tab === "system") maxLen = 4;

  if (m.tab === "main") m.mainCursor = (m.mainCursor + dy + maxLen) % maxLen;
  else m.subCursor = (m.subCursor + dy + maxLen) % maxLen;
  playSfxWav(1, 10);
}

function confirmMenuAction() {
  const m = state.menu;
  const movesLabel = (SYS.terminology && SYS.terminology.moves) || "Moves";
  if (m.tab === "main") {
    const tabs = ["stuff", "moves", "equip", "status", "system"];
    m.tab = tabs[m.mainCursor] || "stuff";
    m.subCursor = 0;
    m.msg = "";
    playSfxWav(1, 10);
    return;
  }
  if (m.tab === "stuff") {
    const entries = Object.entries(state.inventory).filter(([, q]) => q > 0);
    if (!entries.length) return;
    const [iidStr] = entries[Math.min(m.subCursor, entries.length - 1)];
    useInventoryItem(parseInt(iidStr));
    return;
  }
  if (m.tab === "moves") {
    const h = state.party[m.heroIdx] || state.party[0];
    if (!h || !h.magics.length) return;
    const mid = h.magics[Math.min(m.subCursor, h.magics.length - 1)];
    const mg = SYS.magics.find(x => x.id === mid);
    const isHeal = mg && (mg.magic_mode === "heal" || mg.effect_type === 8);
    if (mg && h.mp >= mg.mp_cost && isHeal && mg.power > 0) {
      h.mp -= mg.mp_cost;
      state.party.forEach(p => { p.hp = Math.min(p.maxHp, p.hp + mg.power); });
      m.msg = `Cast ${mg.name}: +${mg.power} HP!`;
      playSfxWav(10, 10);
      updateSidebarUI();
    } else {
      m.msg = mg && h.mp < mg.mp_cost ? "Not enough MP." : `Battle-only ${movesLabel}.`;
      playSfxWav(3, 10);
    }
    return;
  }
  if (m.tab === "equip") {
    const h = state.party[m.heroIdx] || state.party[0];
    const gear = Object.entries(state.inventory).filter(([id, q]) => {
      if (q <= 0) return false;
      const it = SYS.items.find(x => x.id === parseInt(id));
      return it && isEquippableSlot(getItemSlotKind(it));
    });
    if (!h || !gear.length) return;
    const [iidStr] = gear[Math.min(m.subCursor, gear.length - 1)];
    const iid = parseInt(iidStr);
    const it = SYS.items.find(x => x.id === iid);
    if (!canHeroEquip(h, it)) {
      m.msg = `${h.name} can't equip ${it.name}!`;
      playSfxWav(3, 10);
      return;
    }
    const kind = getItemSlotKind(it);
    const slotKey = kind === "acc" ? (h.equip.acc1 && !h.equip.acc2 ? "acc2" : "acc1") : kind;
    h.equip[slotKey] = iid;
    m.msg = `${h.name} equipped ${it.name}!`;
    playSfxWav(1, 12);
    updateSidebarUI();
    return;
  }
  if (m.tab === "system") {
    if (m.subCursor === 0) { performSaveSlot(); state.screen = "menu"; m.msg = "Saved to Browser!"; }
    else if (m.subCursor === 1) { m.msg = loadSaveSlot() ? "Loaded Save!" : "No Save found."; }
    else if (m.subCursor === 2) { toggleAudio(); }
    else if (m.subCursor === 3) { state.encountersEnabled = !state.encountersEnabled; }
    return;
  }
}

function useInventoryItem(itemId) {
  const it = SYS.items.find(x => x.id === itemId);
  const name = it ? it.name : `Item#${itemId}`;
  const m = MAPS[String(state.mapId)];
  if (m) {
    const [dx, dy] = PS1_DIRS[state.facing] || [0, 1];
    const checkCoords = [[state.x, state.y], [state.x + dx, state.y + dy]];
    for (const [cx, cy] of checkCoords) {
      for (const h of findEventsAt(m, cx, cy)) {
        const tr = h.pg ? (h.pg.trigger_byte & 7) : 0;
        if (h.pg && (tr === 3 || tr === 4) && h.pg.required_item_id === itemId) {
          state.screen = "map";
          state.menu.msg = "";
          logMsg(`Used ${name} on Event #${h.ev.event_id}!`);
          executeEvent(h.ev, "use_item");
          return true;
        }
      }
    }
  }
  const kind = getItemSlotKind(it);
  if ((kind === "consumable" || kind === "tool") && state.inventory[itemId] > 0) {
    if (kind === "consumable") state.inventory[itemId]--;
    const heal = Math.max(15, it ? Math.abs(it.power || 25) : 25);
    state.party.forEach(p => { p.hp = Math.min(p.maxHp, p.hp + heal); });
    state.menu.msg = `Used ${name}: +${heal} HP!`;
    playSfxWav(10, 10);
    updateSidebarUI();
    return true;
  }
  state.menu.msg = `Used ${name}, nothing happened.`;
  logMsg(`Used ${name} — no matching target here.`);
  return false;
}

function hasPendingCutsceneMotion() {
  if (state.tintAnim || state.camOffsetAnim || state.panAnim || state.heroStepAnim || state.heroMoveQueue.length > 0) return true;
  if (Array.isArray(state.evRuntime)) {
    return state.evRuntime.some(rt => rt && (rt.stepAnim || (rt.moveQueue && rt.moveQueue.length > 0)));
  }
  return false;
}

function startNextHeroStep(now) {
  if (state.heroStepAnim || state.heroMoveQueue.length === 0) return false;
  const st = state.heroMoveQueue.shift();
  if (typeof st.dir === "number" && st.dir <= 3) state.facing = st.dir;
  state.walkFromX = state.x;
  state.walkFromY = state.y;
  state.x = st.toX;
  state.y = st.toY;
  state.walkProgress = 0.0;
  state.animFrame = (state.animFrame + 1) % 3;
  state.heroStepAnim = { fromX: state.walkFromX, fromY: state.walkFromY, toX: st.toX, toY: st.toY, startAt: now, dur: st.dur || 145 };
  return true;
}

function startNextEvStep(rt, now) {
  if (!rt || rt.stepAnim || !rt.moveQueue || rt.moveQueue.length === 0) return false;
  const st = rt.moveQueue.shift();
  if (rt.spriteType !== "map_object" && typeof st.dir === "number" && st.dir <= 3) rt.facing = st.dir;
  rt.walkFromX = rt.x;
  rt.walkFromY = rt.y;
  rt.x = st.toX;
  rt.y = st.toY;
  rt.walkProgress = 0.0;
  rt.animFrame = (rt.animFrame + 1) % 3;
  rt.stepAnim = { fromX: rt.walkFromX, fromY: rt.walkFromY, toX: st.toX, toY: st.toY, startAt: now, dur: st.dur || 160 };
  return true;
}

function flushCutsceneMotion() {
  if (state.tintAnim) {
    state.tint = { ...state.tintAnim.to };
    state.tintAnim = null;
  }
  if (state.camOffsetAnim) {
    state.camOffset = { ...state.camOffsetAnim.to };
    state.camOffsetAnim = null;
  }
  if (state.panAnim) {
    state.panAnim = null;
  }
  if (state.heroStepAnim) {
    state.x = state.heroStepAnim.toX;
    state.y = state.heroStepAnim.toY;
    state.heroStepAnim = null;
  }
  if (state.heroMoveQueue.length > 0) {
    const last = state.heroMoveQueue[state.heroMoveQueue.length - 1];
    state.x = last.toX;
    state.y = last.toY;
    state.heroMoveQueue = [];
  }
  state.walkFromX = state.x;
  state.walkFromY = state.y;
  state.walkProgress = 1.0;
  if (Array.isArray(state.evRuntime)) {
    state.evRuntime.forEach(rt => {
      if (!rt) return;
      if (rt.stepAnim) {
        rt.x = rt.stepAnim.toX;
        rt.y = rt.stepAnim.toY;
        rt.stepAnim = null;
      }
      if (rt.moveQueue && rt.moveQueue.length > 0) {
        const last = rt.moveQueue[rt.moveQueue.length - 1];
        rt.x = last.toX;
        rt.y = last.toY;
        rt.moveQueue = [];
      }
      rt.walkFromX = rt.x;
      rt.walkFromY = rt.y;
      rt.walkProgress = 1.0;
    });
  }
}

function executeEvent(ev, mode) {
  const m = MAPS[String(state.mapId)];
  const evIdx = m ? m.events.indexOf(ev) : -1;
  if (evIdx >= 0 && state.disabledEvents[evIdx]) return;
  const pg = getActivePage(ev);
  if (!pg) return;
  logMsg(`Event #${ev.event_id} (${ev.x},${ev.y}) P${pg.page_index} [${mode}]`);
  // Treasure events trigger only once per map visit and permanently trip any P0 switch_on flag
  if (ev.is_treasure || (ev.flags & 3) === 2) {
    if (evIdx >= 0) state.disabledEvents[evIdx] = true;
    const p0 = (ev.pages && ev.pages[0]) || null;
    if (p0 && Array.isArray(p0.conditions)) {
      for (const c of p0.conditions) {
        if (c && c.type === "switch_on" && typeof c.switch_id === "number") {
          state.switches[c.switch_id] = true;
        }
      }
    }
    if (evIdx >= 0) syncEventRuntimePage(ev, evIdx);
  }
  if (!pg.commands || !pg.commands.length) return;
  state.scriptStack.push({ cmds: pg.commands, pc: 0, event: ev, page: pg, isIntro: false });
  pumpScript();
}

function enqueueMessageChunks(cmd, frame) {
  const style = cmd.style || 0;
  let allLines = (cmd.lines && cmd.lines.length) ? [...cmd.lines] : String(cmd.text || "").split("\n");
  if (style === 3) {
    state.dialogueQueue.push({
      lines: allLines,
      text: allLines.join("\n"),
      style: 3,
      scrollOffset: 216,
      event: frame.event || null,
    });
    return;
  }
  if (style === 4) {
    while (allLines.length > 1 && !allLines[0].trim()) allLines.shift();
    while (allLines.length > 1 && !allLines[allLines.length - 1].trim()) allLines.pop();
    allLines = allLines.map(ln => ln.trim());
  }
  const perPage = 4;
  for (let i = 0; i < allLines.length; i += perPage) {
    const chunk = allLines.slice(i, i + perPage);
    state.dialogueQueue.push({
      lines: chunk,
      text: chunk.join("\n"),
      style,
      shownAt: style === 4 ? Date.now() : 0,
      closingAt: 0,
      event: frame.event || null,
    });
  }
}

function resolveCallEventTarget(m, evId, pageNum) {
  if (!m) return null;
  const pnum = pageNum || 1;
  const findCandidate = (allowTreasure) => {
    for (let i = 0; i < m.events.length; i++) {
      const e = m.events[i];
      if (e.event_id !== evId) continue;
      if (!allowTreasure && (e.is_treasure || state.disabledEvents[i])) continue;
      const pages = e.pages || [];
      if (pages.length === 0) continue;
      const idx = pages.length >= pnum ? (pages.length - pnum) : 0;
      const pg = pages[idx];
      if (pg && pg.commands && pg.commands.length > 0) return { ev: e, pg };
    }
    return null;
  };
  return findCandidate(false) || findCandidate(true);
}

// --- ASYNC STACK-BASED SCRIPT VM ---
function pumpScript(opts) {
  const instantWait = opts && opts.instantWait;
  const m = MAPS[String(state.mapId)];
  let guard = 0;

  if (instantWait) flushCutsceneMotion();

  while (state.scriptStack.length > 0 && state.dialogueQueue.length === 0 && state.screen === "map") {
    if (state.waitUntil > 0) {
      if (instantWait || Date.now() >= state.waitUntil) {
        state.waitUntil = 0;
      } else {
        break;
      }
    }
    if (hasPendingCutsceneMotion()) {
      if (instantWait) {
        flushCutsceneMotion();
      } else {
        break;
      }
    }
    if (++guard > 2500) {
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

    if (op === "END_BRANCH" || op === "ELSE_BRANCH" || op === "END" || op === "EXIT_EVENT" || op === "OP_0x00") {
      if (op === "EXIT_EVENT" && frame.event && m) {
        const eidx = m.events.indexOf(frame.event);
        if (eidx >= 0) state.disabledEvents[eidx] = true;
      }
      state.scriptStack.pop();
      continue;
    } else if (op === "MESSAGE") {
      enqueueMessageChunks(cmd, frame);
      state.uiChoiceCursor = 0;
      break;
    } else if (op === "DISPLAY_TITLE") {
      state.dialogueQueue.push({
        isTitleCard: true,
        startedAt: Date.now(),
        text: (SYS.title_edit && SYS.title_edit.title_text) || SYS.game_title || "- W A R R I O R -",
        style: 4,
      });
      if (instantWait) state.dialogueQueue.shift();
      else break;
    } else if (op === "CHOICE_YES_NO") {
      state.uiChoiceCursor = 0;
      state.dialogueQueue.push({
        choices: ["Yes", "No"],
        isYesNo: true,
        branchIndices: cmd.branch_indices || [],
        frame,
      });
      break;
    } else if (op === "CHOICE_KEY") {
      const b = cmd.branch_indices || [];
      const tgt = state.lastBattleWon ? b[0] : b[1];
      if (typeof tgt === "number") frame.pc = tgt;
    } else if (op === "CHOICE" || op === "CHOICE_CONT") {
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
      const chance = typeof cmd.chance === "number" ? cmd.chance : 50;
      const tgt = (Math.random() * 100 < chance) ? b[1] : b[0];
      if (typeof tgt === "number") frame.pc = tgt;
    } else if (op === "RAND_BRANCH_3") {
      const b = cmd.branch_indices || [];
      const c1 = typeof cmd.chance1 === "number" ? cmd.chance1 : 33;
      const c2 = typeof cmd.chance2 === "number" ? cmd.chance2 : 33;
      const c0 = Math.max(0, 100 - c1 - c2);
      const roll = Math.random() * 100;
      const tgt = roll < c0 ? b[0] : (roll < c0 + c1 ? b[1] : b[2]);
      if (typeof tgt === "number") frame.pc = tgt;
    } else if (op === "CALL_EVENT") {
      const resolved = resolveCallEventTarget(m, cmd.event_id, cmd.page_num || 1);
      if (resolved) {
        state.scriptStack.push({ cmds: resolved.pg.commands, pc: 0, event: resolved.ev, page: resolved.pg, isIntro: false });
      }
    } else if (op === "TELEPORT") {
      if (cmd.map_id > 0 && MAPS[String(cmd.map_id)]) {
        const trans = typeof cmd.transition === "number" ? cmd.transition : (typeof cmd.dir === "number" ? cmd.dir : 0);
        warpToMap(cmd.map_id, cmd.x, cmd.y, -1, true, instantWait, trans);
        return;
      }
    } else if (op === "WAIT") {
      if (!instantWait && (cmd.frames || 0) > 0) {
        state.waitUntil = Date.now() + cmd.frames * 100; // PS1 0.1s per unit
        break;
      }
    } else if (op === "SET_SWITCH") {
      state.switches[cmd.switch_id] = (cmd.value !== undefined ? cmd.value > 0 : true);
      logMsg(`Switch[${cmd.switch_id}] = ON`);
    } else if (op === "CLEAR_SWITCH") {
      state.switches[cmd.switch_id] = false;
      logMsg(`Switch[${cmd.switch_id}] = OFF`);
    } else if (op === "SET_SWITCH_RANGE") {
      for (let sid = cmd.start_id; sid <= cmd.end_id; sid++) state.switches[sid] = true;
    } else if (op === "CLEAR_SWITCH_RANGE") {
      for (let sid = cmd.start_id; sid <= cmd.end_id; sid++) state.switches[sid] = false;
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
      state.party.forEach(p => { p.exp += (cmd.amount || 0); applyHeroLevelUps(p); });
    } else if (op === "CHANGE_STAT") {
      const h = state.party.find(p => p.id === cmd.hero_id) || state.party[0];
      if (h) {
        const d = cmd.amount || 0;
        if (cmd.stat === "str") h.str = Math.max(1, h.str + d);
        else if (cmd.stat === "def") h.def = Math.max(1, h.def + d);
        else if (cmd.stat === "maxHp" || cmd.stat === "sta") { h.maxHp = Math.max(1, h.maxHp + d); h.hp = Math.min(h.maxHp, h.hp + d); h.sta = h.maxHp; }
        else if (cmd.stat === "maxMp" || cmd.stat === "int") { h.maxMp = Math.max(0, h.maxMp + d); h.mp = Math.min(h.maxMp, h.mp + d); h.int = h.maxMp; }
        else if (cmd.stat === "agi") h.agi = Math.max(1, h.agi + d);
        else if (cmd.stat === "mojo") h.mojo = Math.max(0, h.mojo + d);
      }
    } else if (op === "CHANGE_CLASS") {
      const h = state.party.find(p => p.id === cmd.hero_id) || state.party[0];
      const cls = (SYS.classes || []).find(c => c.id === cmd.class_id);
      if (h && cls) { h.class_id = cls.id; h.class_name = cls.name; }
    } else if (op === "REMOVE_EQUIP") {
      const h = state.party.find(p => p.id === cmd.hero_id) || state.party[0];
      if (h) h.equip = { head: 0, body: 0, rhand: 0, lhand: 0, acc1: 0, acc2: 0 };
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
      state.heroGhost = false;
    } else if (op === "SHOW_PORTRAIT") {
      if (cmd.arg === 5 || cmd.arg === 7) state.heroFlashUntil = Date.now() + 900;
      else if (cmd.arg === 10) state.heroGhost = !state.heroGhost;
    } else if (op === "TOGGLE_HERO") {
      state.heroVisible = !state.heroVisible;
    } else if (op === "SET_HERO_FACING") {
      if (typeof cmd.facing === "number" && cmd.facing <= 3) state.facing = cmd.facing;
    } else if (op === "STEP_HERO") {
      if (m) {
        const [dx, dy] = PS1_DIRS[cmd.dir] || [0, 0];
        const steps = Math.max(0, cmd.steps || 1);
        const startX = state.x, startY = state.y;
        if (cmd.dir <= 3) state.facing = cmd.dir;
        if (!state.heroVisible) {
          const tx = Math.max(0, Math.min(m.width - 1, startX + dx * steps));
          const ty = Math.max(0, Math.min(m.height - 1, startY + dy * steps));
          state.x = tx; state.y = ty;
          state.walkFromX = tx; state.walkFromY = ty; state.walkProgress = 1.0;
          if (!instantWait && (tx !== startX || ty !== startY)) {
            const dist = Math.hypot(tx - startX, ty - startY);
            state.panAnim = { fromX: startX, fromY: startY, toX: tx, toY: ty, startAt: Date.now(), dur: Math.max(220, Math.min(2600, Math.round(dist * 200))) };
            break;
          }
        } else {
          let cx = startX, cy = startY;
          const queued = [];
          for (let i = 0; i < steps; i++) {
            const nx = Math.max(0, Math.min(m.width - 1, cx + dx));
            const ny = Math.max(0, Math.min(m.height - 1, cy + dy));
            if (nx !== cx || ny !== cy) {
              queued.push({ toX: nx, toY: ny, dir: cmd.dir <= 3 ? cmd.dir : state.facing, dur: 145 });
              cx = nx; cy = ny;
            }
          }
          if (queued.length > 0) {
            if (instantWait) {
              const last = queued[queued.length - 1];
              state.x = last.toX; state.y = last.toY;
              state.walkFromX = state.x; state.walkFromY = state.y; state.walkProgress = 1.0;
            } else {
              state.heroMoveQueue.push(...queued);
              startNextHeroStep(Date.now());
              break;
            }
          }
        }
      } else if (cmd.dir <= 3) {
        state.facing = cmd.dir;
      }
    } else if (op === "MOVE_PARTY_TO") {
      if (m) {
        const startX = state.x, startY = state.y;
        const tx = Math.max(0, Math.min(m.width - 1, cmd.x));
        const ty = Math.max(0, Math.min(m.height - 1, cmd.y));
        if (tx !== startX || ty !== startY) {
          if (!state.heroVisible) {
            state.x = tx; state.y = ty;
            state.walkFromX = tx; state.walkFromY = ty; state.walkProgress = 1.0;
            if (!instantWait) {
              const dist = Math.hypot(tx - startX, ty - startY);
              state.panAnim = { fromX: startX, fromY: startY, toX: tx, toY: ty, startAt: Date.now(), dur: Math.max(220, Math.min(2600, Math.round(dist * 200))) };
              break;
            }
          } else {
            let cx = startX, cy = startY;
            const queued = [];
            while (cx !== tx) {
              const dir = tx > cx ? 1 : 3;
              cx += (tx > cx ? 1 : -1);
              queued.push({ toX: cx, toY: cy, dir, dur: 145 });
            }
            while (cy !== ty) {
              const dir = ty > cy ? 2 : 0;
              cy += (ty > cy ? 1 : -1);
              queued.push({ toX: cx, toY: cy, dir, dur: 145 });
            }
            if (queued.length > 0) {
              if (instantWait) {
                const last = queued[queued.length - 1];
                state.x = last.toX; state.y = last.toY; state.facing = last.dir;
                state.walkFromX = state.x; state.walkFromY = state.y; state.walkProgress = 1.0;
              } else {
                state.heroMoveQueue.push(...queued);
                startNextHeroStep(Date.now());
                break;
              }
            }
          }
        }
      }
    } else if (op === "SHIFT_CAMERA") {
      const tx = cmd.dx || 0, ty = cmd.dy || 0;
      if (!instantWait && (tx !== state.camOffset.x || ty !== state.camOffset.y)) {
        const dist = Math.hypot(tx - state.camOffset.x, ty - state.camOffset.y);
        state.camOffsetAnim = {
          fromX: state.camOffset.x, fromY: state.camOffset.y,
          toX: tx, toY: ty, to: { x: tx, y: ty },
          startAt: Date.now(), dur: Math.max(240, Math.min(1400, Math.round(dist * 180))),
        };
        break;
      } else {
        state.camOffset = { x: tx, y: ty };
        state.camOffsetAnim = null;
      }
    } else if (op === "RESET_CAMERA") {
      if (!instantWait && (state.camOffset.x !== 0 || state.camOffset.y !== 0)) {
        const dist = Math.hypot(state.camOffset.x, state.camOffset.y);
        state.camOffsetAnim = {
          fromX: state.camOffset.x, fromY: state.camOffset.y,
          toX: 0, toY: 0, to: { x: 0, y: 0 },
          startAt: Date.now(), dur: Math.max(240, Math.min(1400, Math.round(dist * 180))),
        };
        break;
      } else {
        state.camOffset = { x: 0, y: 0 };
        state.camOffsetAnim = null;
      }
    } else if (op === "SET_EVENT_DIR") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt && typeof cmd.dir === "number" && cmd.dir <= 3) rt.facing = cmd.dir;
      }
    } else if (op === "TURN_RIGHT" || op === "TURN_LEFT") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) rt.facing = (rt.facing + (op === "TURN_RIGHT" ? 1 : 3)) & 3;
      }
    } else if (op === "MOVE_SELF") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        const [dx, dy] = PS1_DIRS[cmd.dir] || [0, 0];
        const steps = Math.max(0, cmd.steps || 1);
        const stepDur = (cmd.speed || 0) >= 16 ? 95 : 160;
        if (rt) {
          if (cmd.dir <= 3 && rt.spriteType !== "map_object") rt.facing = cmd.dir;
          if (steps > 0 && (dx !== 0 || dy !== 0)) {
            let cx = rt.x, cy = rt.y;
            const queued = [];
            for (let i = 0; i < steps; i++) {
              cx += dx; cy += dy;
              queued.push({ toX: cx, toY: cy, dir: cmd.dir <= 3 ? cmd.dir : rt.facing, dur: stepDur });
            }
            if (instantWait) {
              const last = queued[queued.length - 1];
              rt.x = last.toX; rt.y = last.toY;
              rt.walkFromX = rt.x; rt.walkFromY = rt.y; rt.walkProgress = 1.0;
            } else {
              rt.moveQueue.push(...queued);
              startNextEvStep(rt, Date.now());
              break;
            }
          }
        }
      }
    } else if (op === "MOVE_EVENT_TO") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        const stepDur = (cmd.speed || 0) >= 16 ? 95 : 160;
        if (rt) {
          const tx = cmd.x, ty = cmd.y;
          let cx = rt.x, cy = rt.y;
          const queued = [];
          while (cx !== tx) {
            const dir = tx > cx ? 1 : 3;
            cx += (tx > cx ? 1 : -1);
            queued.push({ toX: cx, toY: cy, dir, dur: stepDur });
          }
          while (cy !== ty) {
            const dir = ty > cy ? 2 : 0;
            cy += (ty > cy ? 1 : -1);
            queued.push({ toX: cx, toY: cy, dir, dur: stepDur });
          }
          if (queued.length > 0) {
            if (instantWait) {
              const last = queued[queued.length - 1];
              rt.x = last.toX; rt.y = last.toY;
              if (rt.spriteType !== "map_object") rt.facing = last.dir;
              rt.walkFromX = rt.x; rt.walkFromY = rt.y; rt.walkProgress = 1.0;
            } else {
              rt.moveQueue.push(...queued);
              startNextEvStep(rt, Date.now());
              break;
            }
          }
        }
      }
    } else if (op === "FLASH_EVENT") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) rt.flashUntil = Date.now() + (cmd.frames || 10) * 55;
      }
    } else if (op === "HIDE_EVENT" || op === "SHOW_EVENT") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) rt.hidden = (op === "HIDE_EVENT");
      }
    } else if (op === "SET_EVENT_GFX") {
      if (frame.event && m) {
        const idx = m.events.indexOf(frame.event);
        const rt = idx >= 0 ? state.evRuntime[idx] : null;
        if (rt) {
          const stype = cmd.sprite_type || "none";
          rt.spriteType = stype;
          rt.spriteId = typeof cmd.sprite_id === "number" ? cmd.sprite_id : null;
          if (stype === "map_object" && rt.spriteId !== null) {
            const om = getMapObjectMeta(rt.spriteId);
            const pal = (typeof cmd.pal === "number" ? cmd.pal : (cmd.facing || 0)) & 3;
            rt.gfxFile = (om && om.variant_files && om.variant_files[pal]) ? om.variant_files[pal] : (cmd.sprite_file || null);
          } else {
            rt.gfxFile = cmd.sprite_file || null;
            if (typeof cmd.facing === "number" && cmd.facing <= 3) rt.facing = cmd.facing;
          }
        }
      }
    } else if (op === "SET_SCREEN_TINT") {
      state.tint = { r: cmd.r ?? 128, g: cmd.g ?? 128, b: cmd.b ?? 128 };
      state.tintAnim = null;
    } else if (op === "FADE_SCREEN_TINT") {
      const target = { r: cmd.r ?? 128, g: cmd.g ?? 128, b: cmd.b ?? 128 };
      if (instantWait) {
        state.tint = target;
        state.tintAnim = null;
      } else {
        const dur = Math.max(300, Math.min(1400, (cmd.speed || 4) * 90));
        state.tintAnim = { from: { ...state.tint }, to: target, startAt: Date.now(), dur };
        break;
      }
    } else if (op === "FADE_OUT") {
      const target = { r: 0, g: 0, b: 0 };
      if (instantWait) {
        state.tint = target;
        state.tintAnim = null;
      } else {
        state.tintAnim = { from: { ...state.tint }, to: target, startAt: Date.now(), dur: 450 };
        break;
      }
    } else if (op === "RESTORE_SCREEN") {
      const target = { r: 128, g: 128, b: 128 };
      if (instantWait) {
        state.tint = target;
        state.tintAnim = null;
      } else {
        state.tintAnim = { from: { ...state.tint }, to: target, startAt: Date.now(), dur: 450 };
        break;
      }
    } else if (op === "SCREEN_SHAKE") {
      state.shakeUntil = Date.now() + 650;
    } else if (op === "SCREEN_FLASH" || op === "FLASH_BRIEF") {
      state.flashColor = (cmd.color === 2 || op === "FLASH_BRIEF") ? "#ffffff" : "#ff6644";
      state.flashUntil = Date.now() + 180;
    } else if (op === "SCREEN_EFFECT") {
      if (cmd.sfx_id > 0) playSfxWav(cmd.sfx_id, 10);
      if (cmd.sub === 10) state.weatherSub = 10;
      else if (!instantWait) {
        state.activeEffects.push({
          sub: cmd.sub || 0,
          target: cmd.target || 0,
          target2: cmd.target2 || 0,
          startAt: Date.now(),
          dur: 800,
        });
      }
    } else if (op === "PLAY_BGM") {
      playBgmTrack(cmd.bgm_id || 0);
    } else if (op === "SET_BGM_VOLUME" || op === "PLAY_ME") {
      const lvlRaw = typeof cmd.level === "number" ? cmd.level : (cmd.track_id ?? 10);
      const lvl = Math.round(lvlRaw);
      const targetVol = lvl >= 10 ? 1.0 : (BGM_VOL_TABLE[Math.max(0, lvl)] / 100.0);
      if (instantWait) {
        state.bgmVolume = targetVol;
        state.bgmVolAnim = null;
        applyBgmAudioProps();
      } else {
        state.bgmVolAnim = { from: state.bgmVolume, to: targetVol, startAt: Date.now(), dur: 667 };
      }
    } else if (op === "SET_BGM_TEMPO" || op === "SET_BGM_FADE") {
      const rawIdx = typeof cmd.tempo_idx === "number" ? cmd.tempo_idx : (cmd.arg ?? 10);
      const tidx = (rawIdx >= 0 && rawIdx < BGM_TEMPO_PCT.length) ? rawIdx : 10;
      state.bgmRate = BGM_TEMPO_PCT[tidx] / 100.0;
      applyBgmAudioProps();
    } else if (op === "SET_BGM_REVERB" || op === "SET_BGM_TEMPO_REVERB") {
      state.bgmReverb = {
        type: typeof cmd.reverb_type === "number" ? cmd.reverb_type : (cmd.tempo ?? 0),
        depth: typeof cmd.reverb_depth === "number" ? cmd.reverb_depth : (cmd.reverb ?? 0),
      };
    } else if (op === "SPEED_UP" || op === "SLOW_DOWN") {
      const d = cmd.delta || 0;
      state.bgmRate = Math.max(0.5, Math.min(1.8, 1.0 - d * 0.02));
      applyBgmAudioProps();
    } else if (op === "PLAY_SFX") {
      playSfxWav(cmd.sfx_id || 1, cmd.param ?? 10);
    } else if (op === "SFX_TRIGGER") {
      playSfxWav(cmd.sfx_id || cmd.track_id || 1, 10);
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
      state.credits = { scrollY: 216 };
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
  const front = state.dialogueQueue[0];
  const instantWait = opts && opts.instantWait;
  // Message 2 (style === 4) fades out gracefully unless instantWait is requested
  if (front.style === 4 && !front.isTitleCard && !front.choices && !instantWait) {
    if (!front.closingAt) {
      front.closingAt = Date.now();
      playSfxWav(1, 10);
    }
    return;
  }
  const cur = state.dialogueQueue.shift();
  playSfxWav(1, 10);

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
    playSfxWav(3, 8);
    return;
  }
  state.gold -= it.price;
  state.inventory[itemId] = (state.inventory[itemId] || 0) + 1;
  playSfxWav(11, 10);
  logMsg(`Bought ${it.name} (-${it.price} Change)`);
  updateSidebarUI();
}

function closeShop() {
  state.screen = "map";
  state.shop = null;
  pumpScript();
}

// --- TURN-BASED BATTLE ENGINE (DIMMED MAP, HIDDEN HERO, ANIMATIONS) ---
function startBattleByIds(monsterIds, bgId, noFlee, turnLimit = 0) {
  const mons = (monsterIds || [1]).map(mid => {
    const mon = SYS.monsters.find(m => m.id === mid) || SYS.monsters[0];
    return { mon, hp: mon.hp, maxHp: mon.hp, hitUntil: 0 };
  });
  state.screen = "battle";
  state.battle = {
    enemies: mons,
    targetIdx: 0,
    cmdCursor: 0,
    subMenu: null, // null | "moves" | "stuff"
    subCursor: 0,
    guarding: false,
    bgId: bgId || 1,
    noFlee: !!noFlee,
    turnLimit,
    turn: 0,
    fx: [], // { kind: "slash"|"magic", cell: idx, tgtIdx: 0, startAt, dur, dmg }
    log: [`${mons.map(e => e.mon.name).join(", ")} block the way!`],
    victory: false,
  };
  playSfxWav(21, 10);
  logMsg(`Battle started vs ${mons.map(e => e.mon.name).join(", ")}`);
}

function battleAction(kind, paramId) {
  const b = state.battle;
  if (!b) return;
  if (b.victory || kind === "done") {
    state.lastBattleWon = true;
    state.screen = "map";
    state.battle = null;
    pumpScript();
    return;
  }
  if (kind === "moves_menu") {
    b.subMenu = "moves";
    b.subCursor = 0;
    playSfxWav(1, 10);
    return;
  }
  if (kind === "stuff_menu") {
    b.subMenu = "stuff";
    b.subCursor = 0;
    playSfxWav(1, 10);
    return;
  }
  if (kind === "flee") {
    if (b.noFlee) {
      b.log = ["Can't flee from this boss!"];
      playSfxWav(3, 10);
      return;
    }
    state.lastBattleWon = false;
    logMsg("Fled from battle.");
    playSfxWav(18, 10);
    state.screen = "map";
    state.battle = null;
    pumpScript();
    return;
  }

  let alive = b.enemies.filter(e => e.hp > 0);
  if (!alive.length) { b.victory = true; return; }
  const tgt = alive[0];
  const tgtIdx = b.enemies.indexOf(tgt);
  const leader = state.party[0] || createHeroInstance(1);
  const now = Date.now();
  b.guarding = false;
  b.subMenu = null;

  if (kind === "cast_magic") {
    const mid = paramId || (leader.magics && leader.magics[0]);
    const mg = SYS.magics.find(x => x.id === mid);
    if (!mg) { b.log = ["No Move selected!"]; playSfxWav(3, 10); return; }
    if (leader.mp < mg.mp_cost) { b.log = [`Need ${mg.mp_cost} MP for ${mg.name}!`]; playSfxWav(3, 10); return; }
    leader.mp -= mg.mp_cost;
    b.turn++;
    if (mg.magic_mode === "heal" || mg.effect_type === 8) {
      const heal = Math.max(20, mg.power || 30);
      state.party.forEach(p => { p.hp = Math.min(p.maxHp, p.hp + heal); });
      b.fx.push({ kind: "magic", cell: 8, tgtIdx: -1, startAt: now, dur: 440, dmg: 0 });
      b.log = [`${leader.name} casts ${mg.name}! +${heal} HP!`];
      playSfxWav(10, 11);
    } else {
      const basePwr = mg.power > 0 ? mg.power : 22;
      const dmg = Math.max(8, Math.floor(basePwr * 1.15 + (leader.int || 6) * 1.1 - (tgt.mon.mdef || 0) * 0.25));
      tgt.hp = Math.max(0, tgt.hp - dmg);
      tgt.hitUntil = now + 320;
      b.fx.push({ kind: "magic", cell: [0, 3, 19, 29, 10][b.turn % 5], tgtIdx, startAt: now, dur: 450, dmg });
      b.log = [`${leader.name} casts ${mg.name}! ${dmg} dmg to ${tgt.mon.name}!`];
      playSfxWav(33, 10);
    }
  } else if (kind === "use_item") {
    const it = SYS.items.find(x => x.id === paramId);
    if (!it || (state.inventory[paramId] || 0) <= 0) { b.log = ["No item available!"]; playSfxWav(3, 10); return; }
    if (getItemSlotKind(it) === "consumable") state.inventory[paramId]--;
    b.turn++;
    const heal = Math.max(20, Math.abs(it.power || 25));
    state.party.forEach(p => { p.hp = Math.min(p.maxHp, p.hp + heal); });
    b.fx.push({ kind: "magic", cell: 8, tgtIdx: -1, startAt: now, dur: 420, dmg: 0 });
    b.log = [`Used ${it.name}! Party +${heal} HP!`];
    playSfxWav(10, 11);
  } else if (kind === "juke") {
    // Juke = Guard (halves incoming monster damage this turn)
    b.turn++;
    b.guarding = true;
    const jukeTerm = (SYS.terminology && SYS.terminology.juke) || "Juke";
    b.log = [`Party ${jukeTerm}s (Guard)! Damage halved.`];
    playSfxWav(1, 8);
  } else if (kind === "attack") {
    b.turn++;
    let totalDmg = 0;
    state.party.forEach(p => {
      totalDmg += Math.max(4, Math.floor(getHeroAtk(p) * 1.5 - tgt.mon.def * 0.35 + Math.random() * 7));
    });
    tgt.hp = Math.max(0, tgt.hp - totalDmg);
    tgt.hitUntil = now + 260;
    b.fx.push({ kind: "slash", cell: 8 + (b.turn % 3), tgtIdx, startAt: now, dur: 380, dmg: totalDmg });
    b.log = [`Party hits ${tgt.mon.name} for ${totalDmg}!`];
    playSfxWav(25, 10);
  } else {
    b.turn++;
  }

  alive = b.enemies.filter(e => e.hp > 0);
  if (!alive.length || (b.turnLimit > 0 && b.turn >= b.turnLimit)) {
    b.victory = true;
    state.lastBattleWon = true;
    let totalExp = 0, totalGold = 0;
    b.enemies.forEach(e => {
      totalExp += e.mon.exp;
      totalGold += e.mon.gold;
      if (e.mon.drop_item_id > 0) {
        state.inventory[e.mon.drop_item_id] = (state.inventory[e.mon.drop_item_id] || 0) + 1;
      }
    });
    state.gold += totalGold;
    state.party.forEach(p => { p.exp += totalExp; applyHeroLevelUps(p); });
    b.log.push(`Victory! +${totalExp} EXP, +${totalGold} ${(SYS.terminology && SYS.terminology.currency) || "Change"}!`);
    playSfxWav(66, 10);
    updateSidebarUI();
    return;
  }

  const attacker = alive[Math.floor(Math.random() * alive.length)];
  const pTarget = state.party[Math.floor(Math.random() * state.party.length)];
  let mdmg = Math.max(1, Math.floor(attacker.mon.atk * 0.6 - getHeroDef(pTarget) * 0.3 + Math.random() * 5));
  if (b.guarding) mdmg = Math.max(1, Math.floor(mdmg * 0.5));
  pTarget.hp = Math.max(1, pTarget.hp - mdmg);
  b.log.push(`${attacker.mon.name} strikes ${pTarget.name} for ${mdmg}!`);
  while (b.log.length > 2) b.log.shift();
  updateSidebarUI();
}

// --- CANVAS RENDERER (312x216 PS1 NATIVE VIEWPORT: 13x9 TILES) ---
const canvas = typeof document !== "undefined" ? document.getElementById("gameCanvas") : null;
const ctx = canvas ? canvas.getContext("2d") : null;
if (ctx) ctx.imageSmoothingEnabled = false;

function drawTileFromAtlas(targetCtx, atlasImg, tid, dx, dy, isGl2 = false) {
  if (!atlasImg || !atlasImg.complete || tid < 0) return;
  const coords = isGl2 && Array.isArray(SYS.global_l2_coords) ? SYS.global_l2_coords[tid] : null;
  const sx = coords ? coords[0] * 24 : (tid % 10) * 24;
  const sy = coords ? coords[1] * 24 : Math.floor(tid / 10) * 24;
  if (sy + 24 <= atlasImg.height) {
    targetCtx.drawImage(atlasImg, sx, sy, 24, 24, Math.round(dx), Math.round(dy), 24, 24);
  }
}

function drawCharSprite(targetCtx, simg, fcol, facing, px, py) {
  if (!simg || !simg.complete) return;
  const rx = Math.round(px);
  const ry = Math.round(py);
  // 72x96 sheet: Row 0=Down, Row 1=Left, Row 2=Up; Right flips Row 1
  if (facing === 1) {
    targetCtx.save();
    targetCtx.translate(rx + 24, ry);
    targetCtx.scale(-1, 1);
    targetCtx.drawImage(simg, (fcol % 3) * 24, 32, 24, 32, 0, 0, 24, 32);
    targetCtx.restore();
  } else {
    const frow = facing === 0 ? 2 : (facing === 3 ? 1 : 0);
    targetCtx.drawImage(simg, (fcol % 3) * 24, frow * 32, 24, 32, rx, ry, 24, 32);
  }
}

function drawPs1Box(targetCtx, x, y, w, h, opts = {}) {
  const rx = Math.round(x), ry = Math.round(y), rw = Math.round(w), rh = Math.round(h);
  targetCtx.save();
  if (opts.dark) {
    targetCtx.fillStyle = "rgba(4, 5, 8, 0.94)";
    targetCtx.fillRect(rx, ry, rw, rh);
    targetCtx.strokeStyle = "#4d5364";
    targetCtx.lineWidth = 1;
    targetCtx.strokeRect(rx + 1.5, ry + 1.5, rw - 3, rh - 3);
  } else {
    const grad = targetCtx.createLinearGradient(rx, ry, rx, ry + rh);
    grad.addColorStop(0, "rgba(28, 34, 62, 0.95)");
    grad.addColorStop(1, "rgba(12, 16, 32, 0.96)");
    targetCtx.fillStyle = grad;
    targetCtx.fillRect(rx + 1, ry + 1, rw - 2, rh - 2);
    const texImg = IMGS.ui && getImg(IMGS.ui["ui_window_blue.png"]);
    if (texImg && texImg.complete && texImg.width > 0) {
      targetCtx.globalAlpha = 0.14;
      for (let ty = ry + 3; ty < ry + rh - 3; ty += texImg.height) {
        for (let tx = rx + 3; tx < rx + rw - 3; tx += texImg.width) {
          const cw = Math.min(texImg.width, rx + rw - 3 - tx);
          const ch = Math.min(texImg.height, ry + rh - 3 - ty);
          targetCtx.drawImage(texImg, 0, 0, cw, ch, tx, ty, cw, ch);
        }
      }
      targetCtx.globalAlpha = 1.0;
    }
    // Outer shadow, silver bevel, inner highlight
    targetCtx.strokeStyle = "#080b14";
    targetCtx.lineWidth = 1;
    targetCtx.strokeRect(rx + 0.5, ry + 0.5, rw - 1, rh - 1);
    targetCtx.strokeStyle = opts.goldBorder ? "#f0c654" : "#c8d0e4";
    targetCtx.strokeRect(rx + 1.5, ry + 1.5, rw - 3, rh - 3);
    targetCtx.strokeStyle = "#626d8a";
    targetCtx.strokeRect(rx + 2.5, ry + 2.5, rw - 5, rh - 5);
  }
  targetCtx.restore();
}

function drawMoreArrow(targetCtx, cx, cy) {
  if (Math.floor(Date.now() / 320) % 2 !== 0) return;
  const curImg = IMGS.ui && getImg(IMGS.ui["ui_cursors.png"]);
  if (curImg && curImg.complete && curImg.height >= 16) {
    targetCtx.drawImage(curImg, 0, 0, 8, 8, Math.round(cx - 4), Math.round(cy - 4), 8, 8);
  } else {
    targetCtx.fillStyle = "#f0c654";
    targetCtx.font = "9px monospace";
    targetCtx.fillText("▼", Math.round(cx - 3), Math.round(cy + 3));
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

function drawEffectOverlay(targetCtx, fx, camX, camY, now) {
  const t = (now - fx.startAt) / fx.dur;
  if (t < 0 || t > 1) return false;
  const frameGroups = {
    0: ["event_fx_04.png", "event_fx_05.png", "event_fx_06.png"],
    1: ["event_fx_09.png", "event_fx_10.png", "event_fx_11.png", "event_fx_12.png"],
    2: ["event_fx_00.png"],
    3: ["event_fx_15.png", "event_fx_16.png"],
    4: ["event_fx_07.png", "event_fx_08.png"],
    5: ["event_fx_04.png", "event_fx_05.png", "event_fx_06.png"],
    6: ["event_fx_01.png", "event_fx_02.png", "event_fx_03.png"],
    7: ["event_fx_07.png", "event_fx_08.png"],
    8: ["event_fx_13.png", "event_fx_14.png"],
    9: ["event_fx_09.png", "event_fx_10.png", "event_fx_11.png", "event_fx_12.png"],
    11: ["event_fx_17.png"],
  };
  const files = frameGroups[fx.sub] || ["event_fx_04.png"];
  const fname = files[Math.min(files.length - 1, Math.floor(t * files.length))];
  const img = IMGS.effects && getImg(IMGS.effects[fname]);
  const px = (state.x - camX) * 24 + 12;
  const py = (state.y - camY) * 24 + 12;
  if (img && img.complete) {
    targetCtx.save();
    targetCtx.globalAlpha = 1.0 - t * 0.35;
    targetCtx.drawImage(img, Math.round(px - img.width / 2), Math.round(py - img.height / 2));
    targetCtx.restore();
  }
  if (fx.sub === 1 || fx.sub === 3) {
    const jx = (Math.random() - 0.5) * 4;
    targetCtx.save();
    targetCtx.fillStyle = fx.sub === 1 ? "rgba(210, 230, 255, 0.25)" : "rgba(255, 220, 180, 0.18)";
    targetCtx.fillRect(jx, 0, canvas.width, canvas.height);
    targetCtx.restore();
  }
  return true;
}

function renderMapScene(now) {
  const m = MAPS[String(state.mapId)];
  if (!m) return { camX: 0, camY: 0 };

  const atlas = getImg(IMGS.tilesets[m.tileset_atlas]);
  const gl2Atlas = getImg(IMGS.tilesets[SYS.global_l2_atlas || "tileset_global_l2.png"]);
  const subAtlas = m.sub_tileset_file ? getImg(IMGS.tilesets[m.sub_tileset_file]) : null;
  const viewCols = 13;
  const viewRows = 9;

  let hx = state.walkFromX + (state.x - state.walkFromX) * state.walkProgress;
  let hy = state.walkFromY + (state.y - state.walkFromY) * state.walkProgress;
  if (state.panAnim) {
    const pt = Math.min(1, Math.max(0, (now - state.panAnim.startAt) / Math.max(1, state.panAnim.dur)));
    const ease = pt < 0.5 ? 2 * pt * pt : 1 - Math.pow(-2 * pt + 2, 2) / 2;
    hx = state.panAnim.fromX + (state.panAnim.toX - state.panAnim.fromX) * ease;
    hy = state.panAnim.fromY + (state.panAnim.toY - state.panAnim.fromY) * ease;
  }
  let camX = m.width >= viewCols
    ? Math.max(0, Math.min(m.width - viewCols, hx - Math.floor(viewCols / 2)))
    : -Math.floor((viewCols - m.width) / 2);
  let camY = m.height >= viewRows
    ? Math.max(0, Math.min(m.height - viewRows, hy - Math.floor(viewRows / 2)))
    : -Math.floor((viewRows - m.height) / 2);

  camX += (state.camOffset && state.camOffset.x) || 0;
  camY += (state.camOffset && state.camOffset.y) || 0;

  let shakeX = 0, shakeY = 0;
  if (state.shakeUntil > now) {
    shakeX = Math.round((Math.random() - 0.5) * 5);
    shakeY = Math.round((Math.random() - 0.5) * 4);
  }

  ctx.save();
  if (shakeX || shakeY) ctx.translate(shakeX, shakeY);

  const startX = Math.max(0, Math.floor(camX));
  const endX = Math.min(m.width - 1, Math.ceil(camX + viewCols));
  const startY = Math.max(0, Math.floor(camY));
  const endY = Math.min(m.height - 1, Math.ceil(camY + viewRows));

  // 1) Sub-tiles + Layer 1 + Lower Layer 2 (layer2_above == 0)
  for (let my = startY; my <= endY; my++) {
    const dy = (my - camY) * 24;
    for (let mx = startX; mx <= endX; mx++) {
      const dx = (mx - camX) * 24;
      if (subAtlas && m.sub_mode === 1 && m.sub_tile_map) {
        const stid = m.sub_tile_map[(mx % 13) + (my % 10) * 13];
        drawTileFromAtlas(ctx, subAtlas, stid, dx, dy);
      }
      const tid1 = m.layer1[my][mx];
      if (m.sub_mode !== 1 || tid1 !== 0) {
        drawTileFromAtlas(ctx, atlas, tid1, dx, dy);
      }
      const tid2 = m.layer2[my][mx];
      const isAbove = m.layer2_above && m.layer2_above[my] && m.layer2_above[my][mx] === 1;
      if (tid2 >= 0 && !isAbove) {
        drawTileFromAtlas(ctx, tid2 < 200 ? gl2Atlas : atlas, tid2, dx, dy, tid2 < 200);
      }
    }
  }

  // 2) Y-sorted Actors (Hero + non-ghost Events)
  const actors = [];
  const ghosts = [];
  for (let idx = 0; idx < m.events.length; idx++) {
    const ev = m.events[idx];
    const rt = state.evRuntime[idx];
    if (rt && rt.hidden) continue;
    if (rt && rt.flashUntil > now && Math.floor(now / 60) % 2 === 0) continue;
    syncEventRuntimePage(ev, idx);
    const pg = getActivePage(ev);
    if (!pg) continue;
    const wp = rt && typeof rt.walkProgress === "number" ? rt.walkProgress : 1.0;
    const ex = rt && typeof rt.walkFromX === "number" ? (rt.walkFromX + (rt.x - rt.walkFromX) * wp) : (rt ? rt.x : ev.x);
    const ey = rt && typeof rt.walkFromY === "number" ? (rt.walkFromY + (rt.y - rt.walkFromY) * wp) : (rt ? rt.y : ev.y);
    if (ex < camX - 2 || ex > camX + viewCols + 2 || ey < camY - 2 || ey > camY + viewRows + 2) continue;
    const meta = getEventRenderMeta(ev, idx, pg);
    const stype = meta.stype;
    const sfile = meta.sfile;
    if (!sfile || stype === "none") continue;
    const item = { kind: "ev", y: ey, x: ex, stype, sfile, facing: rt ? rt.facing : (pg.initial_facing || 2), frame: rt ? rt.animFrame : 1 };
    if (pg.is_ghost) ghosts.push(item);
    else actors.push(item);
  }

  const leader = state.party[0];
  if (leader && state.heroVisible && state.screen !== "battle") {
    const heroFlashSkip = state.heroFlashUntil > now && Math.floor(now / 60) % 2 === 0;
    if (!heroFlashSkip) {
      const gfxName = state.heroGfxOverride[leader.id] || leader.sprite_file;
      const hItem = { kind: "hero", y: hy, x: hx, stype: "hero", sfile: gfxName, facing: state.facing, frame: state.animFrame % 3 };
      if (state.heroGhost) ghosts.push(hItem);
      else actors.push(hItem);
    }
  }

  actors.sort((a, b) => (a.y - b.y) || (a.kind === "ev" ? -1 : 1));
  const drawActorItem = (it) => {
    const img = getImg(IMGS.sprites[it.sfile]);
    if (!img || !img.complete) return;
    const sx = (it.x - camX) * 24;
    const sy = (it.y - camY) * 24;
    if (it.stype === "hero" || it.stype === "builtin_char" || it.stype === "custom_char") {
      drawCharSprite(ctx, img, it.frame, it.facing, sx, sy - 8);
    } else {
      ctx.drawImage(img, Math.round(sx), Math.round(sy - (img.height - 24)));
    }
  };
  actors.forEach(drawActorItem);

  // 3) Overhead Layer 2 tiles (layer2_above == 1) drawn OVER characters
  for (let my = startY; my <= endY; my++) {
    const dy = (my - camY) * 24;
    for (let mx = startX; mx <= endX; mx++) {
      const tid2 = m.layer2[my][mx];
      const isAbove = m.layer2_above && m.layer2_above[my] && m.layer2_above[my][mx] === 1;
      if (tid2 >= 0 && isAbove) {
        drawTileFromAtlas(ctx, tid2 < 200 ? gl2Atlas : atlas, tid2, (mx - camX) * 24, dy, tid2 < 200);
      }
    }
  }

  // 4) Ghost actors drawn over overhead layer
  if (ghosts.length) {
    ctx.save();
    ctx.globalAlpha = 0.55;
    ghosts.forEach(drawActorItem);
    ctx.restore();
  }

  // 5) Screen Effects & Rain Weather Overlay
  state.activeEffects = state.activeEffects.filter(fx => drawEffectOverlay(ctx, fx, camX, camY, now));
  if (state.weatherSub === 10) {
    ctx.save();
    ctx.strokeStyle = "rgba(180, 210, 255, 0.45)";
    ctx.lineWidth = 1;
    const tick = Math.floor(now / 28);
    for (let i = 0; i < 28; i++) {
      const rx = ((i * 47 + tick * 7) % 320) - 4;
      const ry = ((i * 31 + tick * 11) % 220) - 4;
      ctx.beginPath();
      ctx.moveTo(rx, ry);
      ctx.lineTo(rx - 4, ry + 9);
      ctx.stroke();
    }
    ctx.restore();
  }

  // 6) Tint, Flash & Map Transition Overlays
  const t = state.tint;
  if (t.r === 0 && t.g === 0 && t.b === 0) {
    ctx.fillStyle = "#000000";
    ctx.fillRect(0, 0, canvas.width, canvas.height);
  } else if (t.r !== 128 || t.g !== 128 || t.b !== 128) {
    ctx.save();
    ctx.globalCompositeOperation = "multiply";
    ctx.fillStyle = `rgb(${Math.min(255, Math.round(t.r * 2))}, ${Math.min(255, Math.round(t.g * 2))}, ${Math.min(255, Math.round(t.b * 2))})`;
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.restore();
  }
  if (state.flashUntil > now) {
    ctx.fillStyle = state.flashColor === "#ff6644" ? "rgba(255, 100, 60, 0.55)" : "rgba(255, 255, 255, 0.65)";
    ctx.fillRect(0, 0, canvas.width, canvas.height);
  }
  if (state.transitionAnim) {
    const tr = state.transitionAnim;
    const elapsed = (now - tr.startAt) / Math.max(1, tr.dur);
    if (elapsed >= 1) {
      state.transitionAnim = null;
    } else {
      const rem = 1.0 - elapsed;
      ctx.save();
      if (tr.type === 1) {
        ctx.fillStyle = "#000000";
        const sliceH = Math.ceil(canvas.height / 8);
        for (let s = 0; s < 8; s++) {
          ctx.fillRect(0, s * sliceH, canvas.width, Math.ceil(sliceH * rem));
        }
      } else if (tr.type === 2 || tr.type === 3) {
        ctx.fillStyle = "#000000";
        const halfH = Math.ceil((canvas.height / 2) * rem);
        ctx.fillRect(0, 0, canvas.width, halfH);
        ctx.fillRect(0, canvas.height - halfH, canvas.width, halfH);
      } else {
        ctx.fillStyle = `rgba(0, 0, 0, ${rem.toFixed(3)})`;
        ctx.fillRect(0, 0, canvas.width, canvas.height);
      }
      ctx.restore();
    }
  }

  ctx.restore();
  return { camX, camY };
}

function renderBattleScene(now) {
  renderMapScene(now);
  // Darken map behind battle — NO battle background image, Hero hidden
  ctx.fillStyle = "rgba(0, 0, 0, 0.62)";
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  const term = SYS.terminology || {};
  const b = state.battle;
  const alive = b.enemies.filter(e => e.hp > 0);
  const drawList = alive.length ? alive : [b.enemies[0]];
  const slotW = canvas.width / drawList.length;
  const enemyCenters = [];

  drawList.forEach((en, idx) => {
    const cx = slotW * idx + slotW / 2;
    const cy = 62;
    enemyCenters[b.enemies.indexOf(en)] = { x: cx, y: cy };
    const mImg = getImg(IMGS.monsters[en.mon.sprite_file]);
    if (mImg && mImg.complete) {
      const scale = Math.min(1.0, (slotW - 14) / Math.max(1, mImg.width), 98 / Math.max(1, mImg.height));
      const mw = Math.round(mImg.width * scale);
      const mh = Math.round(mImg.height * scale);
      const hitJitter = en.hitUntil > now ? (Math.floor(now / 45) % 2 === 0 ? -4 : 4) : 0;
      if (!(en.hitUntil > now && Math.floor(now / 40) % 2 === 1)) {
        ctx.drawImage(mImg, Math.round(cx - mw / 2 + hitJitter), Math.round(cy - mh / 2), mw, mh);
      }
    }
  });

  // Battle slashes & magic pattern animations + damage numbers
  b.fx = (b.fx || []).filter(fx => {
    const t = (now - fx.startAt) / fx.dur;
    if (t < 0 || t > 1) return false;
    const pos = fx.tgtIdx >= 0 && enemyCenters[fx.tgtIdx] ? enemyCenters[fx.tgtIdx] : { x: 156, y: 66 };
    const sheetName = fx.kind === "slash" ? "battle_slashes.png" : "magic_patterns.png";
    const sImg = IMGS.effects && getImg(IMGS.effects[sheetName]);
    if (sImg && sImg.complete) {
      const cols = Math.max(1, Math.floor(sImg.width / 32));
      const cell = fx.cell % Math.max(1, cols * Math.floor(sImg.height / 32));
      const sx = (cell % cols) * 32;
      const sy = Math.floor(cell / cols) * 32;
      ctx.drawImage(sImg, sx, sy, 32, 32, Math.round(pos.x - 20), Math.round(pos.y - 20), 40, 40);
    }
    if (fx.dmg > 0) {
      ctx.fillStyle = "#000";
      ctx.font = "bold 12px monospace";
      ctx.fillText(String(fx.dmg), Math.round(pos.x - 9), Math.round(pos.y - 16 - t * 14));
      ctx.fillStyle = "#f0c654";
      ctx.fillText(String(fx.dmg), Math.round(pos.x - 10), Math.round(pos.y - 17 - t * 14));
    }
    return true;
  });

  drawPs1Box(ctx, 4, 130, 304, 82);
  const leadEn = alive[0] || b.enemies[0];
  ctx.fillStyle = "#f0c654";
  ctx.font = "bold 9.5px monospace";
  const hero = state.party[0];
  const pInfo = hero ? `${hero.name} HP:${hero.hp}/${hero.maxHp} MP:${hero.mp}` : "";
  ctx.fillText(`${leadEn.mon.name} (${leadEn.hp}/${leadEn.maxHp})`, 10, 144);
  ctx.fillStyle = "#9fe8c8";
  ctx.textAlign = "right";
  ctx.fillText(pInfo, 302, 144);
  ctx.textAlign = "left";

  ctx.fillStyle = "#eef2ff";
  ctx.font = "9px monospace";
  (b.log || []).slice(0, 2).forEach((ln, idx) => ctx.fillText(String(ln).slice(0, 48), 10, 159 + idx * 12));

  if (b.subMenu === "moves" && !b.victory) {
    drawPs1Box(ctx, 16, 106, 280, 102, { goldBorder: true });
    ctx.fillStyle = "#54c6f0";
    ctx.font = "bold 9.5px monospace";
    ctx.fillText(`${(term.moves || "Moves").toUpperCase()} (MP:${hero ? hero.mp : 0})`, 24, 121);
    ctx.fillStyle = "#f0c654";
    ctx.textAlign = "right";
    ctx.fillText("[Back (Esc)]", 288, 121);
    ctx.textAlign = "left";
    const mgs = (hero && hero.magics) || [];
    if (!mgs.length) {
      ctx.fillStyle = "#9aa4b8";
      ctx.font = "9px monospace";
      ctx.fillText(`(No ${term.moves || "Moves"} learned yet)`, 26, 146);
    } else {
      const start = Math.max(0, Math.min(mgs.length - 5, (b.subCursor || 0) - 2));
      ctx.font = "9px monospace";
      mgs.slice(start, start + 5).forEach((mid, vi) => {
        const idx = start + vi;
        const mg = SYS.magics.find(x => x.id === mid);
        const ry = 136 + vi * 14;
        const canCast = mg && hero && hero.mp >= mg.mp_cost;
        if (idx === (b.subCursor || 0)) {
          ctx.fillStyle = "rgba(84, 198, 240, 0.25)";
          ctx.fillRect(24, ry - 10, 264, 13);
        }
        ctx.fillStyle = idx === (b.subCursor || 0) ? "#f0c654" : (canCast ? "#fff" : "#77829a");
        ctx.fillText(`${idx === (b.subCursor || 0) ? "▶" : " "} ${(mg ? mg.name : "#" + mid).slice(0, 22)}`, 26, ry);
        ctx.textAlign = "right";
        ctx.fillText(`MP ${mg ? mg.mp_cost : 0}`, 286, ry);
        ctx.textAlign = "left";
      });
    }
    return;
  }

  if (b.subMenu === "stuff" && !b.victory) {
    drawPs1Box(ctx, 16, 106, 280, 102, { goldBorder: true });
    ctx.fillStyle = "#54c6f0";
    ctx.font = "bold 9.5px monospace";
    ctx.fillText(`${(term.stuff || "Stuff").toUpperCase()} (Use Item)`, 24, 121);
    ctx.fillStyle = "#f0c654";
    ctx.textAlign = "right";
    ctx.fillText("[Back (Esc)]", 288, 121);
    ctx.textAlign = "left";
    const entries = getConsumableInventoryEntries();
    if (!entries.length) {
      ctx.fillStyle = "#9aa4b8";
      ctx.font = "9px monospace";
      ctx.fillText("(No usable Stuff in inventory)", 26, 146);
    } else {
      const start = Math.max(0, Math.min(entries.length - 5, (b.subCursor || 0) - 2));
      ctx.font = "9px monospace";
      entries.slice(start, start + 5).forEach(([idStr, qty], vi) => {
        const idx = start + vi;
        const it = SYS.items.find(x => x.id === parseInt(idStr));
        const ry = 136 + vi * 14;
        if (idx === (b.subCursor || 0)) {
          ctx.fillStyle = "rgba(84, 198, 240, 0.25)";
          ctx.fillRect(24, ry - 10, 264, 13);
        }
        ctx.fillStyle = idx === (b.subCursor || 0) ? "#f0c654" : "#fff";
        ctx.fillText(`${idx === (b.subCursor || 0) ? "▶" : " "} ${(it ? it.name : "#" + idStr).slice(0, 22)}`, 26, ry);
        ctx.textAlign = "right";
        ctx.fillText(`x${qty}`, 286, ry);
        ctx.textAlign = "left";
      });
    }
    return;
  }

  const btns = b.victory
    ? [["Continue (Space/Tap)", "done"]]
    : [
        [`1.${(term.attack || "Attack").slice(0, 6)}`, "attack"],
        [`2.${(term.moves || "Moves").slice(0, 6)}`, "moves_menu"],
        [`3.${(term.juke || "Juke").slice(0, 6)}`, "juke"],
        [`4.${(term.stuff || "Stuff").slice(0, 6)}`, "stuff_menu"],
        ["5.Flee", "flee"],
      ];
  const bw = b.victory ? 286 : 57;
  btns.forEach(([label], idx) => {
    const bx = b.victory ? 12 : (8 + idx * 59);
    const by = 186;
    const sel = !b.victory && (b.cmdCursor || 0) === idx;
    ctx.fillStyle = sel ? "#34548c" : "#1d2842";
    ctx.fillRect(bx, by, bw, 18);
    ctx.strokeStyle = sel ? "#f0c654" : "#8094c4";
    ctx.lineWidth = 1;
    ctx.strokeRect(bx + 0.5, by + 0.5, bw - 1, 17);
    ctx.fillStyle = "#fff";
    ctx.font = "bold 8.5px monospace";
    ctx.fillText(label, bx + 4, by + 12);
  });
}

function renderMenuOverlay(now) {
  renderMapScene(now);
  ctx.fillStyle = "rgba(0, 0, 0, 0.52)";
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  drawPs1Box(ctx, 6, 6, 300, 204);

  const term = SYS.terminology || {};
  const mState = state.menu;
  const tabs = [
    ["stuff", term.stuff || "Stuff"],
    ["moves", term.moves || "Moves"],
    ["equip", term.equip || "Equip"],
    ["status", "Status"],
    ["system", "System"],
  ];
  ctx.strokeStyle = "#626d8a";
  ctx.beginPath();
  ctx.moveTo(78, 10);
  ctx.lineTo(78, 206);
  ctx.stroke();

  tabs.forEach(([key, label], idx) => {
    const ty = 14 + idx * 24;
    const active = mState.tab === key || (mState.tab === "main" && mState.mainCursor === idx);
    if (active) {
      ctx.fillStyle = "rgba(84, 198, 240, 0.22)";
      ctx.fillRect(10, ty, 64, 19);
    }
    ctx.fillStyle = mState.tab === key ? "#f0c654" : (active ? "#54c6f0" : "#e8ecf4");
    ctx.font = "bold 9.5px monospace";
    ctx.fillText(`${active ? "▶" : " "} ${label.slice(0, 7)}`, 12, ty + 13);
  });

  ctx.fillStyle = "#f0c654";
  ctx.font = "9px monospace";
  ctx.fillText(`${term.currency || "Change"}:`, 12, 182);
  ctx.fillStyle = "#fff";
  ctx.fillText(String(state.gold), 12, 194);

  const rx = 84;
  ctx.font = "9px monospace";
  if (mState.tab === "main") {
    ctx.fillStyle = "#54c6f0";
    ctx.fillText("NSK PARTY (Esc/M Close)", rx, 20);
    state.party.slice(0, 4).forEach((p, idx) => {
      const py = 30 + idx * 42;
      const pimg = getImg(IMGS.sprites[state.heroGfxOverride[p.id] || p.sprite_file]);
      if (pimg && pimg.complete) drawCharSprite(ctx, pimg, 1, 2, rx, py);
      ctx.fillStyle = "#f0c654";
      ctx.fillText(`${p.name} ${term.level ? term.level.slice(0, 2) : "Lv"}.${p.level}`, rx + 28, py + 11);
      ctx.fillStyle = "#e8ecf4";
      ctx.fillText(`${p.class_name}`, rx + 130, py + 11);
      ctx.fillText(`${term.hp || "HP"} ${p.hp}/${p.maxHp}  ${term.mp || "MP"} ${p.mp}/${p.maxMp}`, rx + 28, py + 25);
    });
  } else if (mState.tab === "stuff") {
    ctx.fillStyle = "#54c6f0";
    ctx.fillText(`${(term.stuff || "Stuff").toUpperCase()} (Enter/Tap Use)`, rx, 20);
    const entries = Object.entries(state.inventory).filter(([, q]) => q > 0);
    if (!entries.length) {
      ctx.fillStyle = "#9aa4b8";
      ctx.fillText("(Empty)", rx, 40);
    } else {
      const start = Math.max(0, Math.min(entries.length - 8, mState.subCursor - 4));
      entries.slice(start, start + 8).forEach(([idStr, qty], vi) => {
        const idx = start + vi;
        const it = SYS.items.find(x => x.id === parseInt(idStr));
        const ry = 32 + vi * 18;
        if (idx === mState.subCursor) {
          ctx.fillStyle = "rgba(240, 198, 84, 0.2)";
          ctx.fillRect(rx, ry - 10, 214, 15);
        }
        ctx.fillStyle = idx === mState.subCursor ? "#f0c654" : "#fff";
        ctx.fillText(`${idx === mState.subCursor ? "▶" : " "} ${(it ? it.name : "#" + idStr).slice(0, 20)}`, rx + 2, ry);
        ctx.textAlign = "right";
        ctx.fillText(`x${qty}`, 296, ry);
        ctx.textAlign = "left";
      });
    }
  } else if (mState.tab === "moves") {
    const h = state.party[mState.heroIdx] || state.party[0];
    ctx.fillStyle = "#54c6f0";
    ctx.fillText(`${(term.moves || "Moves").toUpperCase()}: < ${h ? h.name : "Hero"} >`, rx, 20);
    const mgs = (h && h.magics) || [];
    if (!mgs.length) {
      ctx.fillStyle = "#9aa4b8";
      ctx.fillText(`(No ${term.moves || "Moves"} learned yet)`, rx, 40);
    } else {
      const start = Math.max(0, Math.min(mgs.length - 8, mState.subCursor - 4));
      mgs.slice(start, start + 8).forEach((mid, vi) => {
        const idx = start + vi;
        const mg = SYS.magics.find(x => x.id === mid);
        const ry = 34 + vi * 18;
        if (idx === mState.subCursor) {
          ctx.fillStyle = "rgba(240, 198, 84, 0.2)";
          ctx.fillRect(rx, ry - 10, 214, 15);
        }
        ctx.fillStyle = idx === mState.subCursor ? "#f0c654" : "#fff";
        ctx.fillText(`${idx === mState.subCursor ? "▶" : " "} ${(mg ? mg.name : "#" + mid).slice(0, 18)}`, rx + 2, ry);
        ctx.textAlign = "right";
        ctx.fillText(`${term.mp || "MP"} ${mg ? mg.mp_cost : 0}`, 296, ry);
        ctx.textAlign = "left";
      });
    }
  } else if (mState.tab === "equip") {
    const h = state.party[mState.heroIdx] || state.party[0];
    ctx.fillStyle = "#54c6f0";
    ctx.fillText(`${(term.equip || "Equip").toUpperCase()}: < ${h ? h.name : "Hero"} >`, rx, 20);
    if (h) {
      const slots = [
        ["head", "HD"], ["body", "BD"],
        ["rhand", "RH"], ["lhand", "LH"],
        ["acc1", "A1"], ["acc2", "A2"],
      ];
      slots.forEach(([s, lbl], i) => {
        const it = h.equip && h.equip[s] ? SYS.items.find(x => x.id === h.equip[s]) : null;
        const sx = i % 2 === 0 ? rx : rx + 108;
        const sy = 34 + Math.floor(i / 2) * 13;
        ctx.fillStyle = "#9aa4b8";
        ctx.fillText(`${lbl}:${it ? it.name.slice(0, 10) : (term.none || "None")}`, sx, sy);
      });
      const gear = Object.entries(state.inventory).filter(([id, q]) => {
        if (q <= 0) return false;
        const it = SYS.items.find(x => x.id === parseInt(id));
        return it && isEquippableSlot(getItemSlotKind(it));
      });
      if (!gear.length) {
        ctx.fillStyle = "#9aa4b8";
        ctx.fillText("(No gear in Stuff)", rx, 92);
      } else {
        const start = Math.max(0, Math.min(gear.length - 5, mState.subCursor - 2));
        gear.slice(start, start + 5).forEach(([idStr], vi) => {
          const idx = start + vi;
          const it = SYS.items.find(x => x.id === parseInt(idStr));
          const allowed = it && canHeroEquip(h, it);
          const ry = 88 + vi * 17;
          if (idx === mState.subCursor) {
            ctx.fillStyle = "rgba(240, 198, 84, 0.2)";
            ctx.fillRect(rx, ry - 10, 214, 14);
          }
          ctx.fillStyle = idx === mState.subCursor ? "#f0c654" : (allowed ? "#fff" : "#727b91");
          ctx.fillText(`${idx === mState.subCursor ? "▶" : " "} ${(it ? it.name : idStr).slice(0, 19)}${allowed ? "" : " (X)"}`, rx, ry);
        });
      }
    }
  } else if (mState.tab === "status") {
    const h = state.party[mState.heroIdx] || state.party[0];
    ctx.fillStyle = "#54c6f0";
    ctx.fillText(`STATUS: < ${h ? h.name : "Hero"} >`, rx, 20);
    if (h) {
      const lines = [
        `${h.class_name}  ${term.level ? term.level.slice(0, 2) : "Lv"}.${h.level}  EXP:${h.exp}`,
        `${term.hp || "HP"}: ${h.hp}/${h.maxHp}   ${term.mp || "MP"}: ${h.mp}/${h.maxMp}`,
        `${term.attack || "ATK"}: ${getHeroAtk(h)}  ${term.def || "DEF"}: ${getHeroDef(h)}`,
        `${term.str || "STR"}:${h.str} ${term.def || "DEF"}:${h.def} ${term.sta || "STA"}:${h.sta}`,
        `${term.int || "INT"}:${h.int} ${term.agi || "AGI"}:${h.agi} ${term.mojo || "Mojo"}:${h.mojo}`,
      ];
      ctx.fillStyle = "#fff";
      lines.forEach((ln, i) => ctx.fillText(ln, rx, 38 + i * 18));
    }
  } else if (mState.tab === "system") {
    ctx.fillStyle = "#54c6f0";
    ctx.fillText("SYSTEM", rx, 20);
    const opts = [
      "Save Progress to Browser",
      "Load Saved Game",
      `Audio: ${state.audioEnabled ? "ON" : "OFF"}`,
      `Random Battles: ${state.encountersEnabled ? "ON" : "OFF"}`,
    ];
    opts.forEach((label, idx) => {
      const ry = 40 + idx * 22;
      ctx.fillStyle = idx === mState.subCursor ? "#f0c654" : "#fff";
      ctx.fillText(`${idx === mState.subCursor ? "▶" : " "} ${label}`, rx, ry);
    });
  }
  if (mState.msg) {
    ctx.fillStyle = "#9fe8c8";
    ctx.fillText(mState.msg.slice(0, 34), rx, 198);
  }
}

function renderNskWarriorTitle(targetCtx, elapsedMs, showStartHint) {
  const te = SYS.title_edit || {};
  const titleStr = te.title_text || "- W A R R I O R -";
  targetCtx.fillStyle = "#000";
  targetCtx.fillRect(0, 0, canvas.width, canvas.height);

  // Fade in NSK title artwork (0..600ms)
  const bgAlpha = Math.min(1, Math.max(0, elapsedMs / 600));
  const timg = getImg(IMGS.title);
  if (timg && timg.complete) {
    targetCtx.save();
    targetCtx.globalAlpha = bgAlpha;
    targetCtx.drawImage(timg, 12, 4, 288, 208);
    targetCtx.restore();
  }

  // Slide "- W A R R I O R -" horizontally from Left & Right across NSK (place=0 Center, effect=5 L/R)
  if (te.text_enabled !== false) {
    const rawSlide = Math.min(1, Math.max(0, (elapsedMs - 550) / 900));
    const ease = 1 - Math.pow(1 - rawSlide, 3);
    targetCtx.save();
    targetCtx.font = "bold 15px monospace";
    targetCtx.textAlign = "left";
    const mid = Math.ceil(titleStr.length / 2);
    const leftStr = titleStr.slice(0, mid);
    const rightStr = titleStr.slice(mid);
    const fullW = targetCtx.measureText(titleStr).width;
    const leftW = targetCtx.measureText(leftStr).width;
    const finalLeftX = Math.round(canvas.width / 2 - fullW / 2);
    const finalRightX = Math.round(finalLeftX + leftW);
    const leftX = Math.round(finalLeftX * ease + (-leftW - 24) * (1 - ease));
    const rightX = Math.round(finalRightX * ease + (canvas.width + 24) * (1 - ease));
    const ty = 112; // Center vertically across giant red NSK artwork

    const grad = targetCtx.createLinearGradient(0, ty - 14, 0, ty + 2);
    grad.addColorStop(0, "#fff8d6");
    grad.addColorStop(0.55, "#f8d048");
    grad.addColorStop(1, "#e89224");

    const drawHalf = (txt, x) => {
      targetCtx.fillStyle = "#000";
      [[-1, -1], [1, -1], [-1, 1], [1, 1], [0, 2]].forEach(([ox, oy]) => {
        targetCtx.fillText(txt, x + ox, ty + oy);
      });
      targetCtx.fillStyle = grad;
      targetCtx.fillText(txt, x, ty);
    };
    targetCtx.globalAlpha = Math.min(1, Math.max(0, (elapsedMs - 450) / 250));
    drawHalf(leftStr, leftX);
    drawHalf(rightStr, rightX);
    targetCtx.restore();
  }

  if (showStartHint) {
    const hintAlpha = Math.min(1, Math.max(0, (elapsedMs - 950) / 400));
    targetCtx.save();
    targetCtx.globalAlpha = hintAlpha;
    targetCtx.fillStyle = "rgba(0, 0, 0, 0.72)";
    targetCtx.fillRect(0, 184, canvas.width, 32);
    targetCtx.textAlign = "center";
    targetCtx.fillStyle = "#e8ecf4";
    targetCtx.font = "8.5px monospace";
    targetCtx.fillText("KEEN FINE Edition • molasses prod.", 156, 195);
    targetCtx.fillStyle = "#54c6f0";
    targetCtx.font = "bold 9px monospace";
    targetCtx.fillText("[ Press SPACE / ENTER or Tap to Start ]", 156, 209);
    targetCtx.textAlign = "left";
    targetCtx.restore();
  }
}

function renderDialogueOverlay(camInfo, targetCtx = ctx, targetCanvas = canvas) {
  const cur = state.dialogueQueue[0];
  if (!cur || !targetCtx || !targetCanvas) return;

  if (cur.isTitleCard) {
    const nowMs = Date.now();
    renderNskWarriorTitle(targetCtx, nowMs - (cur.startedAt || nowMs), false);
    drawMoreArrow(targetCtx, 294, 202);
    return;
  }

  if (cur.choices) {
    const chs = cur.choices;
    const h = 24 + chs.length * 16;
    const y = Math.max(8, 210 - h);
    drawPs1Box(targetCtx, 18, y, 276, h);
    targetCtx.font = "9.5px monospace";
    chs.forEach((ch, idx) => {
      const cy = y + 18 + idx * 16;
      const sel = idx === state.uiChoiceCursor;
      if (sel) {
        targetCtx.fillStyle = "rgba(84, 198, 240, 0.25)";
        targetCtx.fillRect(26, cy - 10, 260, 14);
      }
      targetCtx.fillStyle = sel ? "#f0c654" : "#fff";
      targetCtx.fillText(`${sel ? "▶" : " "} ${idx + 1}. ${String(ch).slice(0, 34)}`, 28, cy);
    });
    return;
  }

  if (cur.style === 3) {
    // Vertical Crawl
    const lines = cur.lines || [];
    cur.scrollOffset = (typeof cur.scrollOffset === "number" ? cur.scrollOffset : 216) - 0.38;
    targetCtx.save();
    targetCtx.font = "bold 9.5px monospace";
    targetCtx.textAlign = "center";
    lines.forEach((ln, idx) => {
      const ly = cur.scrollOffset + idx * 16;
      if (ly > -10 && ly < 226) {
        targetCtx.fillStyle = "#000";
        targetCtx.fillText(ln, 157, ly + 1);
        targetCtx.fillStyle = "#f4f6ff";
        targetCtx.fillText(ln, 156, ly);
      }
    });
    targetCtx.textAlign = "left";
    targetCtx.restore();
    if (cur.scrollOffset + lines.length * 16 < 10) advanceDialogue(0);
    return;
  }

  const lines = (cur.lines || String(cur.text || "").split("\n")).slice(0, 4);

  if (cur.style === 1 || cur.style === 2) {
    // Hero or Event speech balloon
    const sx = cur.style === 2 && cur.event ? cur.event.x : state.x;
    const sy = cur.style === 2 && cur.event ? cur.event.y : state.y;
    const px = Math.round((sx - camInfo.camX) * 24 + 12);
    const py = Math.round((sy - camInfo.camY) * 24);
    const bw = Math.min(284, Math.max(120, Math.max(...lines.map(l => l.length), 10) * 6 + 22));
    const bh = 16 + lines.length * 13;
    const bx = Math.max(6, Math.min(targetCanvas.width - bw - 6, Math.round(px - bw / 2)));
    const placeBelow = py - bh - 14 < 6;
    const by = placeBelow ? Math.min(targetCanvas.height - bh - 6, py + 26) : Math.max(6, py - bh - 14);
    drawPs1Box(targetCtx, bx, by, bw, bh);
    targetCtx.fillStyle = "#fff";
    targetCtx.font = "9px monospace";
    lines.forEach((ln, idx) => targetCtx.fillText(ln.slice(0, 44), bx + 10, by + 16 + idx * 13));
    drawMoreArrow(targetCtx, bx + bw - 10, by + bh - 8);
    return;
  }

  if (cur.style === 4) {
    // Message 2: Borderless, dark translucent horizontal banner (~33% viewport height), centered text
    const nowMs = Date.now();
    if (!cur.shownAt) cur.shownAt = nowMs;
    const fadeIn = Math.min(1, (nowMs - cur.shownAt) / 280);
    const fadeOut = cur.closingAt ? Math.max(0, 1 - (nowMs - cur.closingAt) / 240) : 1;
    if (cur.closingAt && fadeOut <= 0) {
      state.dialogueQueue.shift();
      pumpScript();
      return;
    }
    const lineH = 15;
    const bannerH = Math.max(Math.round(targetCanvas.height / 3), lines.length * lineH + 16);
    const bannerY = Math.round((targetCanvas.height - bannerH) / 2);
    const startY = Math.round((targetCanvas.height - lines.length * lineH) / 2 + 11);
    targetCtx.save();
    targetCtx.globalAlpha = fadeIn * fadeOut;
    targetCtx.fillStyle = "rgba(0, 0, 0, 0.72)";
    targetCtx.fillRect(0, bannerY, targetCanvas.width, bannerH);
    targetCtx.font = "bold 9.5px monospace";
    targetCtx.textAlign = "center";
    const midX = Math.round(targetCanvas.width / 2);
    lines.forEach((ln, idx) => {
      const txt = String(ln).trim().slice(0, 44);
      const ly = startY + idx * lineH;
      targetCtx.fillStyle = "#000";
      targetCtx.fillText(txt, midX + 1, ly + 1);
      targetCtx.fillText(txt, midX - 1, ly + 1);
      targetCtx.fillStyle = "#f4f6ff";
      targetCtx.fillText(txt, midX, ly);
    });
    targetCtx.textAlign = "left";
    targetCtx.restore();
    return;
  }

  // Style 0: Standard PS1 Bottom Message Box (<= 4 lines + blinking arrow)
  drawPs1Box(targetCtx, 6, 136, 300, 74);
  targetCtx.fillStyle = "#ffffff";
  targetCtx.font = "9.5px monospace";
  lines.forEach((ln, idx) => targetCtx.fillText(ln.slice(0, 48), 16, 154 + idx * 14));
  drawMoreArrow(targetCtx, 156, 203);
}

function stepCutsceneMotion(now) {
  if (state.bgmVolAnim) {
    const ba = state.bgmVolAnim;
    const t = Math.min(1, Math.max(0, (now - ba.startAt) / Math.max(1, ba.dur)));
    state.bgmVolume = ba.from + (ba.to - ba.from) * t;
    applyBgmAudioProps();
    if (t >= 1) state.bgmVolAnim = null;
  }
  if (state.tintAnim) {
    const ta = state.tintAnim;
    const t = Math.min(1, Math.max(0, (now - ta.startAt) / Math.max(1, ta.dur)));
    state.tint = {
      r: ta.from.r + (ta.to.r - ta.from.r) * t,
      g: ta.from.g + (ta.to.g - ta.from.g) * t,
      b: ta.from.b + (ta.to.b - ta.from.b) * t,
    };
    if (t >= 1) state.tintAnim = null;
  }
  if (state.camOffsetAnim) {
    const ca = state.camOffsetAnim;
    const t = Math.min(1, Math.max(0, (now - ca.startAt) / Math.max(1, ca.dur)));
    const ease = t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
    state.camOffset = {
      x: ca.fromX + (ca.toX - ca.fromX) * ease,
      y: ca.fromY + (ca.toY - ca.fromY) * ease,
    };
    if (t >= 1) state.camOffsetAnim = null;
  }
  if (state.panAnim && now >= state.panAnim.startAt + state.panAnim.dur) {
    state.panAnim = null;
  }
  if (state.heroStepAnim) {
    const sa = state.heroStepAnim;
    const t = Math.min(1, Math.max(0, (now - sa.startAt) / Math.max(1, sa.dur)));
    state.walkProgress = t;
    if (t >= 1) {
      state.walkFromX = state.x;
      state.walkFromY = state.y;
      state.walkProgress = 1.0;
      state.heroStepAnim = null;
      if (state.heroMoveQueue.length > 0) startNextHeroStep(now);
    }
  } else if (state.walkProgress < 1.0) {
    state.walkProgress = Math.min(1.0, state.walkProgress + 0.24);
  }
  if (Array.isArray(state.evRuntime)) {
    state.evRuntime.forEach(rt => {
      if (!rt) return;
      if (rt.stepAnim) {
        const sa = rt.stepAnim;
        const t = Math.min(1, Math.max(0, (now - sa.startAt) / Math.max(1, sa.dur)));
        rt.walkProgress = t;
        if (t >= 1) {
          rt.walkFromX = rt.x;
          rt.walkFromY = rt.y;
          rt.walkProgress = 1.0;
          rt.stepAnim = null;
          if (rt.moveQueue && rt.moveQueue.length > 0) startNextEvStep(rt, now);
        }
      } else if (typeof rt.walkProgress === "number" && rt.walkProgress < 1.0) {
        rt.walkProgress = Math.min(1.0, rt.walkProgress + 0.24);
      }
    });
  }
}

function renderGameFrame() {
  if (!ctx) return;
  const now = Date.now();

  stepCutsceneMotion(now);
  if (state.screen === "map" && state.scriptStack.length > 0 && state.dialogueQueue.length === 0) {
    if ((state.waitUntil > 0 && now >= state.waitUntil) || (state.waitUntil === 0 && !hasPendingCutsceneMotion())) {
      pumpScript();
    }
  }
  if (state.screen === "map") {
    tickNpcs(now);
    if (state.heldDirs.length > 0 && state.walkProgress >= 1.0 && !isScriptBusy() && now - state.lastStepTime >= 122) {
      const dir = state.heldDirs[state.heldDirs.length - 1];
      const [dx, dy] = PS1_DIRS[dir] || [0, 0];
      state.lastStepTime = now;
      moveStep(dx, dy, true);
    }
  }

  ctx.fillStyle = "#000";
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  if (state.screen === "title") {
    renderNskWarriorTitle(ctx, now - (state.titleAnimStart || now), true);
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
      "Events: James Coburn",
      "Special Thanks: Matt Olsen",
      "",
      "Project Shinbun",
      "",
      "[Tap / Enter -> Title]"
    ];
    if (state.credits) state.credits.scrollY = Math.max(-90, state.credits.scrollY - 0.35);
    const baseY = state.credits ? state.credits.scrollY : 20;
    ctx.textAlign = "center";
    lines.forEach((ln, idx) => {
      const ly = baseY + idx * 18;
      if (ly > -10 && ly < 224) {
        ctx.fillStyle = idx === 0 ? "#f0c654" : (idx === lines.length - 1 ? "#54c6f0" : "#e8ecf4");
        ctx.font = idx < 2 ? "bold 11px monospace" : "9.5px monospace";
        ctx.fillText(ln, 156, ly);
      }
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
    ctx.font = "bold 18px monospace";
    ctx.fillText("GAME OVER", 156, 98);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "9.5px monospace";
    ctx.fillText("[ Press ENTER / Tap for Title ]", 156, 130);
    ctx.textAlign = "left";
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "battle" && state.battle) {
    renderBattleScene(now);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "menu") {
    renderMenuOverlay(now);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  const camInfo = renderMapScene(now);

  if (state.screen === "shop" && state.shop) {
    const curTerm = (SYS.terminology && SYS.terminology.currency) || "Change";
    drawPs1Box(ctx, 14, 14, 284, 188, { goldBorder: true });
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 9.5px monospace";
    ctx.fillText(`SHOP (${curTerm}: ${state.gold})`, 24, 30);
    state.shop.itemIds.slice(0, 6).forEach((iid, idx) => {
      const it = SYS.items.find(x => x.id === iid);
      const ry = 42 + idx * 21;
      const sel = idx === state.shop.cursor;
      ctx.fillStyle = sel ? "#34548c" : "#1d2842";
      ctx.fillRect(24, ry, 264, 18);
      ctx.strokeStyle = sel ? "#f0c654" : "#54c6f0";
      ctx.strokeRect(24.5, ry + 0.5, 263, 17);
      ctx.fillStyle = "#fff";
      ctx.font = "9px monospace";
      ctx.fillText(`${sel ? "▶" : " "} ${(it ? it.name : "#" + iid).slice(0, 22)} — ${it ? it.price : 0}`, 28, ry + 12);
    });
    ctx.fillStyle = "#6b2424";
    ctx.fillRect(24, 174, 108, 20);
    ctx.strokeStyle = "#e05252";
    ctx.strokeRect(24.5, 174.5, 107, 19);
    ctx.fillStyle = "#fff";
    ctx.fillText("Exit Shop (Esc)", 32, 187);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.screen === "save") {
    const curTerm = (SYS.terminology && SYS.terminology.currency) || "Change";
    drawPs1Box(ctx, 26, 48, 260, 114);
    ctx.fillStyle = "#f0c654";
    ctx.font = "bold 10px monospace";
    ctx.fillText("SAVE PROGRESS TO BROWSER", 42, 70);
    ctx.fillStyle = "#e8ecf4";
    ctx.font = "9px monospace";
    ctx.fillText(`Map ${state.mapId} (${state.x},${state.y}) • ${curTerm}: ${state.gold}`, 42, 92);
    ctx.fillStyle = "#2b4c7e";
    ctx.fillRect(42, 116, 102, 24);
    ctx.strokeStyle = "#54c6f0";
    ctx.strokeRect(42.5, 116.5, 101, 23);
    ctx.fillStyle = "#fff";
    ctx.fillText("Confirm Save", 56, 131);
    ctx.fillStyle = "#384158";
    ctx.fillRect(162, 116, 102, 24);
    ctx.strokeRect(162.5, 116.5, 101, 23);
    ctx.fillText("Cancel (Esc)", 176, 131);
    requestAnimationFrame(renderGameFrame);
    return;
  }

  if (state.dialogueQueue.length > 0) {
    renderDialogueOverlay(camInfo);
  }

  requestAnimationFrame(renderGameFrame);
}

if (canvas) {
  canvas.addEventListener("contextmenu", (e) => e.preventDefault());
  canvas.addEventListener("click", (e) => {
    unlockAudio();
    const rect = canvas.getBoundingClientRect();
    const cx = (e.clientX - rect.left) * (canvas.width / rect.width);
    const cy = (e.clientY - rect.top) * (canvas.height / rect.height);

    if (state.screen === "title") { startNewGame(); return; }
    if (state.screen === "credits" || state.screen === "gameover") { resetToTitle(); return; }
    if (state.screen === "save") {
      if (cx >= 42 && cx <= 144 && cy >= 116 && cy <= 140) performSaveSlot();
      else if (cx >= 162 && cx <= 264 && cy >= 116 && cy <= 140) { state.screen = "map"; pumpScript(); }
      return;
    }
    if (state.screen === "shop" && state.shop) {
      if (cy >= 174 && cy <= 194 && cx >= 24 && cx <= 132) { closeShop(); return; }
      const idx = Math.floor((cy - 42) / 21);
      if (idx >= 0 && idx < state.shop.itemIds.length && idx < 6) {
        state.shop.cursor = idx;
        buyShopItem(state.shop.itemIds[idx]);
      }
      return;
    }
    if (state.screen === "menu") {
      if (cx >= 10 && cx <= 74 && cy >= 14 && cy <= 134) {
        const idx = Math.floor((cy - 14) / 24);
        const tabs = ["stuff", "moves", "equip", "status", "system"];
        if (tabs[idx]) {
          state.menu.mainCursor = idx;
          state.menu.tab = tabs[idx];
          state.menu.subCursor = 0;
          state.menu.msg = "";
          playSfxWav(1, 10);
        }
        return;
      }
      if (cx >= 82 && cx <= 298 && state.menu.tab === "stuff") {
        const entries = Object.entries(state.inventory).filter(([, q]) => q > 0);
        const start = Math.max(0, Math.min(entries.length - 8, state.menu.subCursor - 4));
        const vi = Math.floor((cy - 22) / 18);
        if (vi >= 0 && start + vi < entries.length) {
          state.menu.subCursor = start + vi;
          confirmMenuAction();
        }
        return;
      }
      if (cx >= 82 && cx <= 298 && state.menu.tab === "moves") {
        const h = state.party[state.menu.heroIdx] || state.party[0];
        const mgs = (h && h.magics) || [];
        const start = Math.max(0, Math.min(mgs.length - 8, state.menu.subCursor - 4));
        const vi = Math.floor((cy - 24) / 18);
        if (vi >= 0 && start + vi < mgs.length) {
          state.menu.subCursor = start + vi;
          confirmMenuAction();
        }
        return;
      }
      if (cx >= 82 && cx <= 298 && state.menu.tab === "equip") {
        const gear = Object.entries(state.inventory).filter(([id, q]) => {
          if (q <= 0) return false;
          const it = SYS.items.find(x => x.id === parseInt(id));
          return it && isEquippableSlot(getItemSlotKind(it));
        });
        const start = Math.max(0, Math.min(gear.length - 5, state.menu.subCursor - 2));
        const vi = Math.floor((cy - 78) / 17);
        if (vi >= 0 && start + vi < gear.length) {
          state.menu.subCursor = start + vi;
          confirmMenuAction();
        }
        return;
      }
      if (cx >= 82 && cx <= 298 && state.menu.tab === "system") {
        const idx = Math.floor((cy - 30) / 22);
        if (idx >= 0 && idx < 4) {
          state.menu.subCursor = idx;
          confirmMenuAction();
        }
        return;
      }
      return;
    }
    if (state.screen === "battle" && state.battle) {
      const b = state.battle;
      if (b.victory) { battleAction("done"); return; }
      if (b.subMenu === "moves" || b.subMenu === "stuff") {
        if (cy >= 106 && cy <= 126 && cx >= 210) {
          b.subMenu = null;
          playSfxWav(2, 10);
          return;
        }
        const vi = Math.floor((cy - 126) / 14);
        if (b.subMenu === "moves") {
          const mgs = (state.party[0] && state.party[0].magics) || [];
          const start = Math.max(0, Math.min(mgs.length - 5, (b.subCursor || 0) - 2));
          if (vi >= 0 && vi < 5 && start + vi < mgs.length) {
            b.subCursor = start + vi;
            battleAction("cast_magic", mgs[start + vi]);
          }
        } else {
          const entries = getConsumableInventoryEntries();
          const start = Math.max(0, Math.min(entries.length - 5, (b.subCursor || 0) - 2));
          if (vi >= 0 && vi < 5 && start + vi < entries.length) {
            b.subCursor = start + vi;
            battleAction("use_item", parseInt(entries[start + vi][0]));
          }
        }
        return;
      }
      if (cy >= 182) {
        const idx = Math.floor((cx - 8) / 59);
        const acts = ["attack", "moves_menu", "juke", "stuff_menu", "flee"];
        if (acts[idx]) battleAction(acts[idx]);
      }
      return;
    }
    if (state.dialogueQueue.length > 0) {
      const cur = state.dialogueQueue[0];
      if (cur.choices) {
        const h = 24 + cur.choices.length * 16;
        const y0 = Math.max(8, 210 - h);
        const idx = Math.floor((cy - (y0 + 6)) / 16);
        if (idx >= 0 && idx < cur.choices.length) { advanceDialogue(idx); return; }
      }
      advanceDialogue(cur.choices ? state.uiChoiceCursor : 0);
      return;
    }
    const dx = cx - canvas.width / 2;
    const dy = cy - canvas.height / 2;
    if (Math.abs(dx) < 24 && Math.abs(dy) < 24) gameAction();
    else if (Math.abs(dx) > Math.abs(dy)) moveStep(dx > 0 ? 1 : -1, 0, true);
    else moveStep(0, dy > 0 ? 1 : -1, true);
  });
}

function pushHeldDir(dir) {
  unlockAudio();
  if (!state.heldDirs.includes(dir)) state.heldDirs.push(dir);
  const [dx, dy] = PS1_DIRS[dir] || [0, 0];
  state.lastStepTime = Date.now();
  moveStep(dx, dy, true);
}

function releaseHeldDir(dir) {
  state.heldDirs = state.heldDirs.filter(d => d !== dir);
}

if (typeof document !== "undefined") {
  // Disable mobile long-press browser context menu / text selection on touch controls
  document.querySelectorAll(".controls-bar, .dpad-grid, .action-pad, .dpad-btn, .controls-bar .btn").forEach(el => {
    el.addEventListener("contextmenu", (e) => e.preventDefault());
    el.addEventListener("selectstart", (e) => e.preventDefault());
  });
  document.querySelectorAll(".dpad-btn[data-dir]").forEach(btn => {
    const dir = parseInt(btn.getAttribute("data-dir"));
    const startHold = (e) => {
      e.preventDefault();
      btn.classList.add("held");
      pushHeldDir(dir);
    };
    const endHold = (e) => {
      e.preventDefault();
      btn.classList.remove("held");
      releaseHeldDir(dir);
    };
    btn.addEventListener("pointerdown", startHold);
    btn.addEventListener("pointerup", endHold);
    btn.addEventListener("pointercancel", endHold);
    btn.addEventListener("pointerleave", endHold);
  });
}

function keyToDir(key) {
  if (key === "ArrowUp" || key === "w" || key === "W") return 0;
  if (key === "ArrowRight" || key === "d" || key === "D") return 1;
  if (key === "ArrowDown" || key === "s" || key === "S") return 2;
  if (key === "ArrowLeft" || key === "a" || key === "A") return 3;
  return -1;
}

if (typeof window !== "undefined") {
  window.addEventListener("blur", () => { state.heldDirs = []; });
  window.addEventListener("keyup", (e) => {
    const dir = keyToDir(e.key);
    if (dir >= 0) releaseHeldDir(dir);
  });
  window.addEventListener("keydown", (e) => {
    if (document.activeElement && document.activeElement.tagName === "INPUT") return;
    unlockAudio();
    if (e.key === "m" || e.key === "M") { toggleGameMenu(); e.preventDefault(); return; }
    if (e.key === "Escape") { handleBackCancel(); e.preventDefault(); return; }

    if (state.screen === "shop" && state.shop) {
      if (/^[1-6]$/.test(e.key)) {
        const iid = state.shop.itemIds[parseInt(e.key) - 1];
        if (iid) buyShopItem(iid);
        e.preventDefault();
        return;
      }
    }
    if (state.screen === "save") {
      if (e.key === "Enter" || e.key === " ") { performSaveSlot(); e.preventDefault(); return; }
    }
    if (state.screen === "battle" && state.battle) {
      const b = state.battle;
      if (e.key === "Enter" || e.key === " ") {
        if (b.victory) battleAction("done");
        else gameAction();
        e.preventDefault();
        return;
      }
      if (!b.victory && !b.subMenu) {
        if (e.key === "1") { battleAction("attack"); e.preventDefault(); return; }
        if (e.key === "2") { battleAction("moves_menu"); e.preventDefault(); return; }
        if (e.key === "3") { battleAction("juke"); e.preventDefault(); return; }
        if (e.key === "4") { battleAction("stuff_menu"); e.preventDefault(); return; }
        if (e.key === "5") { battleAction("flee"); e.preventDefault(); return; }
      }
    }
    if (state.dialogueQueue.length > 0 && state.dialogueQueue[0].choices && /^[1-9]$/.test(e.key)) {
      const idx = parseInt(e.key) - 1;
      if (idx < state.dialogueQueue[0].choices.length) {
        advanceDialogue(idx);
        e.preventDefault();
        return;
      }
    }
    const dir = keyToDir(e.key);
    if (dir >= 0) {
      e.preventDefault();
      if (!e.repeat) {
        pushHeldDir(dir);
      } else if (state.screen !== "map" || state.dialogueQueue.length > 0) {
        const [dx, dy] = PS1_DIRS[dir];
        moveStep(dx, dy, true);
      }
      return;
    }
    if (e.key === " " || e.key === "Enter" || e.key === "z" || e.key === "Z") {
      gameAction();
      e.preventDefault();
    }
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
  const itemEntries = Object.entries(state.inventory).filter(([, v]) => v > 0);
  if (!itemEntries.length) {
    invCont.textContent = "No items.";
  } else {
    invCont.innerHTML = itemEntries.map(([id, qty]) => {
      const it = SYS.items.find(x => x.id === parseInt(id));
      const name = it ? it.name : `Item #${id}`;
      return `<div style="display:flex; justify-content:space-between; align-items:center; padding:2px 0; gap:6px;">
        <span>${name}</span>
        <span>x${qty} <button class="btn" style="padding:1px 5px;font-size:10px;" onclick="useInventoryItem(${id})">Use</button></span>
      </div>`;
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
      if (showL2 && m.layer2[y][x] >= 0 && !(m.layer2_above && m.layer2_above[y] && m.layer2_above[y][x] === 1)) {
        const tid2 = m.layer2[y][x];
        drawTileFromAtlas(ictx, tid2 < 200 ? gl2Atlas : atlas, tid2, x * 24, y * 24, tid2 < 200);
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
            drawCharSprite(ictx, simg, 1, pg.initial_facing ?? 2, ev.x * 24, ev.y * 24 - 8);
          } else {
            ictx.drawImage(simg, ev.x * 24, ev.y * 24 - (simg.height - 24));
          }
        }
      }
      const om = pg && pg.sprite_type === "map_object" ? getMapObjectMeta(pg.sprite_id) : null;
      const wTiles = pg && pg.sprite_type === "map_object" && ((om && om.width >= 48) || (pg.sprite_id >= 0x72)) ? 2 : 1;
      ictx.strokeStyle = idx === state.inspSelectedEvIdx ? "#54c6f0" : "#f0c654";
      ictx.lineWidth = idx === state.inspSelectedEvIdx ? 2.5 : 1.2;
      ictx.strokeRect(ev.x * 24 + 1, ev.y * 24 + 1, wTiles * 24 - 2, 22);
      ictx.fillStyle = "rgba(0,0,0,0.75)";
      ictx.fillRect(ev.x * 24 + 1, ev.y * 24 + 1, 18, 10);
      ictx.fillStyle = "#f0c654";
      ictx.font = "9px monospace";
      ictx.fillText(String(ev.event_id), ev.x * 24 + 2, ev.y * 24 + 9);
    });
  }

  if (showL2) {
    for (let y = 0; y < m.height; y++) {
      for (let x = 0; x < m.width; x++) {
        if (m.layer2[y][x] >= 0 && m.layer2_above && m.layer2_above[y] && m.layer2_above[y][x] === 1) {
          const tid2 = m.layer2[y][x];
          drawTileFromAtlas(ictx, tid2 < 200 ? gl2Atlas : atlas, tid2, x * 24, y * 24, tid2 < 200);
        }
      }
    }
  }
}

function formatCmdLine(c) {
  if (c.op === "MESSAGE") return `[MESSAGE style=${c.style || 0}] (${(c.lines || []).length} lines)`;
  if (c.op === "TELEPORT") return `[TELEPORT] -> Map ${c.map_id} (${c.map_name}) @ (${c.x}, ${c.y}) dir=${c.dir}`;
  if (c.op === "SET_SWITCH") return `[SET_SWITCH] Switch[${c.switch_id}] = ON`;
  if (c.op === "CLEAR_SWITCH") return `[CLEAR_SWITCH] Switch[${c.switch_id}] = OFF`;
  if (c.op === "CALL_EVENT") return `[CALL_EVENT] Ev#${c.event_id} page_num=${c.page_num}`;
  if (c.op === "CHANGE_GOLD") return `[CHANGE_GOLD] ${c.amount >= 0 ? "+" : ""}${c.amount} Change`;
  if (c.op === "GIVE_ITEM" || c.op === "TAKE_ITEM") return `[${c.op}] ${c.item_name || c.item_id}`;
  if (c.op === "CHOICE" || c.op === "CHOICE_CONT") return `[${c.op}] ${(c.choices || []).join(" / ")} -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "CHOICE_YES_NO") return `[CHOICE_YES_NO] -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "CHOICE_KEY") return `[CHOICE_KEY] Win/Loss -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "RAND_BRANCH_2" || c.op === "RAND_BRANCH_3") return `[${c.op}] -> ${JSON.stringify(c.branch_indices)}`;
  if (c.op === "SCREEN_EFFECT") return `[SCREEN_EFFECT] ${EFFECT_NAMES[c.sub] || ("sub=" + c.sub)} sfx=${c.sfx_id || 0}`;
  if (c.op === "DISPLAY_TITLE") return `[DISPLAY_TITLE] B_Title Screen (NSK WARRIOR)`;
  if (c.op === "MOVE_SELF") return `[MOVE_SELF] dir=${c.dir} steps=${c.steps}`;
  if (c.op === "BATTLE" || c.op === "BOSS_BATTLE") return `[${c.op}] ${(c.monster_names || []).join(", ")}`;
  return `[${c.op}]`;
}

function renderPagesHtml(pages) {
  const facNames = ["Up", "Right", "Down", "Left"];
  return (pages || []).map(pg => {
    const conds = (pg.conditions || []).map(c => `<span class="badge">${c.desc}</span>`).join(" ") || `<span class="badge">Unconditional (Default)</span>`;
    const dlgs = (pg.dialogues || []).map(d => `<div class="dlg-quote">${d.replace(/</g,'&lt;')}</div>`).join("");
    const ops = (pg.commands || []).slice(0, 40).map(formatCmdLine).join("\n");
    const reqTxt = pg.required_item_id ? ` • reqItem=#${pg.required_item_id}` : "";
    const ghostTxt = pg.is_ghost ? " • Ghost" : "";
    const fixTxt = pg.fixed_facing ? " • FixedFacing" : "";
    return `
      <div class="panel-box" style="margin-bottom:8px;">
        <div class="panel-title">
          <span>P${pg.page_index} (${pg.sprite_type} • fac=${facNames[pg.initial_facing ?? 2]} • mv=${pg.move_name || "still"} • ${pg.trigger_kind || ("0x" + pg.trigger_byte.toString(16))} mask=0x${(pg.trigger_dir_mask ?? 0x78).toString(16)}${reqTxt}${ghostTxt}${fixTxt})</span>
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
  const initEnv = { switches: {}, inventory: {}, party: [{ id: 1 }], gold: 0 };
  const idx = m.events.findIndex(ev => {
    if (ev.y !== ty) return false;
    if (ev.x === tx) return true;
    const pg = getActivePage(ev, initEnv);
    const om = pg && pg.sprite_type === "map_object" ? getMapObjectMeta(pg.sprite_id) : null;
    const wTiles = pg && pg.sprite_type === "map_object" && ((om && om.width >= 48) || (pg.sprite_id >= 0x72)) ? 2 : 1;
    return wTiles > 1 && ev.x + 1 === tx;
  });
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
  const term = SYS.terminology || {};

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
          <span>EXP: <strong>${m.exp}</strong></span><span>${term.currency || "Change"}: <strong>${m.gold}</strong></span>
        </div>
        <div style="font-size:11px;">Drop: <span class="badge">${m.drop_item_name}</span></div>
        <button class="btn danger" onclick="switchTab('play'); startBattleByIds([${m.id}], 1, false);">Fight in Battle Engine</button>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "heroes") {
    area.innerHTML = `<div class="db-grid">` + SYS.heroes.map(h => {
      const mnames = (h.initial_magic_ids || []).map(mid => {
        const mg = SYS.magics.find(x => x.id === mid);
        return mg ? mg.name : `#${mid}`;
      });
      return `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between;">
          <strong>Hero #${h.id}: ${h.name}</strong>
          <span class="badge custom">${h.class_name}</span>
        </div>
        <img src="${IMGS.sprites[h.sprite_file] || ''}" style="width:72px; height:96px;">
        <div style="font-size:11px; color:var(--text-dim);">
          Lv.${h.initial_level} • Equip: ${h.initial_equip_names.join(", ") || "None"}${mnames.length ? ` • ${term.moves || "Moves"}: ${mnames.join(", ")}` : ""}
        </div>
      </div>
    `;
    }).join("") + `</div>`;
  } else if (sec === "items") {
    area.innerHTML = `<div class="db-grid">` + SYS.items.map(it => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between;">
          <strong>#${String(it.id).padStart(3,'0')} ${it.name}</strong>
          <span class="badge">${it.price} ${term.currency || "Change"}</span>
        </div>
        <div style="font-size:11px; color:var(--text-dim);">Power/Mod: ${it.power} • Slot: ${it.slot_kind || getItemSlotKind(it)} • Type: 0x${it.type.toString(16)}</div>
      </div>
    `).join("") + `</div>`;
  } else if (sec === "magics") {
    area.innerHTML = `<div class="db-grid">` + SYS.magics.map(mg => `
      <div class="db-card">
        <div style="display:flex; justify-content:space-between; align-items:center; gap:6px;">
          <strong>#${String(mg.id).padStart(2,'0')} ${mg.name}</strong>
          <span>
            ${mg.is_satk ? `<span class="badge custom">${term.s_atk || "S ATK"}</span> ` : ""}
            <span class="badge">${term.mp || "MP"} ${mg.mp_cost}</span>
          </span>
        </div>
        <div style="font-size:11px; color:var(--text-dim);">Power: ${mg.power} • Mode: ${mg.magic_mode || "status"} • Effect: 0x${mg.effect_type.toString(16)}</div>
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
  state.titleAnimStart = Date.now();
  state.party = (su.initial_party_hero_ids || [1]).map(createHeroInstance);
  state.gold = su.initial_gold || 0;
  state.x = su.x;
  state.y = su.y;
  state.facing = su.facing;
  playTitleBgm();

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
    state, SYS, MAPS, AUDIO_META, startNewGame, resetToTitle, playTitleBgm, warpToMap, moveStep, gameAction,
    advanceDialogue, pumpScript, executeEvent, getActivePage, evalPageConditions, getFirstMatchingIntroPage,
    toggleGameMenu, handleBackCancel, useInventoryItem, startBattleByIds, battleAction,
    canHeroEquip, applyHeroLevelUps, resolveCallEventTarget, getConsumableInventoryEntries,
    tickNpcs, enqueueMessageChunks, triggerDirAllows, syncEventRuntimePage,
    isBlockingEvent, findEventsAt, getEventRenderMeta, getMapObjectMeta, isTilePassable,
    hasPendingCutsceneMotion, stepCutsceneMotion, flushCutsceneMotion, renderDialogueOverlay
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
const PLAY_W := 312
const PLAY_H := 216
const PLAY_COLS := 13
const PLAY_ROWS := 9

const BGM_VOL_TABLE: Array = [9, 19, 28, 38, 47, 57, 66, 76, 85, 95]
const BGM_TEMPO_PCT: Array = [5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200]

# --- GAME DATA & ASSETS ---
var system_data: Dictionary = {}
var maps_cache: Dictionary = {}
var map_file_by_id: Dictionary = {}
var tex_cache: Dictionary = {}
var audio_pitch_table: Array = []
var sfx_min_pitch: Dictionary = {}
var global_l2_coords: Array = []

# --- AUDIO ---
var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var audio_enabled: bool = true
var current_bgm_id: int = 0
var bgm_volume_db: float = -4.0
var bgm_volume: float = 1.0
var bgm_vol_anim: Dictionary = {}
var bgm_rate: float = 1.0
var bgm_reverb: Dictionary = {"type": 0, "depth": 0}

# --- RUNTIME STATE ---
var editor_mode: bool = false
var screen_mode: String = "title" # title | map | battle | menu | shop | save | credits | gameover
var current_map: Dictionary = {}
var current_map_id: int = 1
var player_pos: Vector2i = Vector2i(18, 2)
var walk_from: Vector2 = Vector2(18, 2)
var walk_progress: float = 1.0
var player_facing: int = 2
var hero_visible: bool = true
var hero_ghost: bool = false
var hero_flash_timer: float = 0.0
var hero_gfx_override: Dictionary = {}
var anim_frame: int = 0
var party: Array = []
var gold: int = 0
var switches: Dictionary = {}
var inventory: Dictionary = {}
var ev_runtime: Dictionary = {}
var disabled_events: Dictionary = {}
var script_stack: Array = []
var dialogue_queue: Array = []
var choice_cursor: int = 0
var title_anim_time: float = 0.0
var wait_timer: float = 0.0
var screen_tint: Color = Color(0.5, 0.5, 0.5, 1.0)
var tint_anim: Dictionary = {}
var cam_offset: Vector2 = Vector2.ZERO
var cam_offset_anim: Dictionary = {}
var pan_anim: Dictionary = {}
var hero_move_queue: Array = []
var hero_step_anim: Dictionary = {}
var transition_anim: Dictionary = {}
var flash_timer: float = 0.0
var flash_color: Color = Color(1.0, 1.0, 1.0, 0.65)
var shake_timer: float = 0.0
var weather_sub: int = 0
var active_effects: Array = []
var last_battle_won: bool = true
var battle_state: Dictionary = {}
var shop_state: Dictionary = {}
var menu_state: Dictionary = {"tab": "main", "main_cursor": 0, "sub_cursor": 0, "hero_idx": 0, "msg": ""}
var credits_scroll_y: float = 216.0
var step_count: int = 0
var last_step_ms: int = 0
var encounters_enabled: bool = true
var noclip: bool = false
var fx_clock: float = 0.0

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
var chk_fixed_facing: CheckBox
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
    _setup_audio()
    _load_system()
    _build_ui()
    _reset_to_title()
    _sync_editor_ui_visibility()
    queue_redraw()

func _term(key: String, fallback: String) -> String:
    var t: Dictionary = system_data.get("terminology", {})
    var v := String(t.get(key, ""))
    return v if v != "" else fallback

func _setup_audio() -> void:
    bgm_player = AudioStreamPlayer.new()
    bgm_player.volume_db = bgm_volume_db
    add_child(bgm_player)
    bgm_player.finished.connect(func():
        if audio_enabled and current_bgm_id > 0:
            bgm_player.play()
    )
    for _i in range(4):
        var sp := AudioStreamPlayer.new()
        sp.volume_db = -6.0
        add_child(sp)
        sfx_players.append(sp)
    var af := FileAccess.open("res://audio/manifest.json", FileAccess.READ)
    if af:
        var parsed: Variant = JSON.parse_string(af.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            audio_pitch_table = parsed.get("pitch_table_semitones", [])
            for s in parsed.get("sfx_samples", []):
                sfx_min_pitch[int(s.get("sfx_id", 0))] = int(s.get("min_pitch", 0))

func _apply_bgm_audio_props() -> void:
    if not bgm_player:
        return
    bgm_player.volume_db = linear_to_db(maxf(0.0001, bgm_volume)) + bgm_volume_db
    bgm_player.pitch_scale = clampf(bgm_rate, 0.05, 2.0)

func _load_audio_stream(res_path: String) -> AudioStream:
    if ResourceLoader.exists(res_path):
        var s := ResourceLoader.load(res_path)
        if s is AudioStream:
            return s
    if res_path.ends_with(".ogg") and FileAccess.file_exists(res_path):
        var abs_p := ProjectSettings.globalize_path(res_path)
        var ogg := AudioStreamOggVorbis.load_from_file(abs_p)
        if ogg:
            return ogg
    return null

func _play_bgm(bgm_id: int) -> void:
    if bgm_id <= 0:
        bgm_player.stop()
        current_bgm_id = 0
        bgm_vol_anim.clear()
        return
    bgm_volume = 1.0
    bgm_vol_anim.clear()
    bgm_rate = 1.0
    if current_bgm_id == bgm_id and bgm_player.playing:
        _apply_bgm_audio_props()
        return
    current_bgm_id = bgm_id
    if not audio_enabled:
        return
    var path := "res://audio/bgm/bgm_%02d.ogg" % bgm_id
    var stream := _load_audio_stream(path)
    if stream:
        bgm_player.stream = stream
        _apply_bgm_audio_props()
        bgm_player.play()

func _play_sfx(sfx_id: int, param: int = 10) -> void:
    if not audio_enabled or sfx_id <= 0:
        return
    var id_clamp := clampi(sfx_id, 1, 78)
    var min_p := int(sfx_min_pitch.get(id_clamp, 0))
    var p_clamp := clampi(param, min_p, 18)
    var path := "res://audio/sfx/sfx_%03d.wav" % id_clamp
    var stream := _load_audio_stream(path)
    if stream == null:
        return
    var semitones := 0.0
    if p_clamp >= 0 and p_clamp < audio_pitch_table.size():
        semitones = float(audio_pitch_table[p_clamp])
    var player := sfx_players[0]
    for sp in sfx_players:
        if not sp.playing:
            player = sp
            break
    player.stream = stream
    player.pitch_scale = clampf(pow(2.0, semitones / 12.0), 0.125, 4.0)
    player.play()

func _load_system() -> void:
    var f := FileAccess.open("res://data/system.json", FileAccess.READ)
    if f:
        var parsed: Variant = JSON.parse_string(f.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            system_data = parsed
    global_l2_coords = system_data.get("global_l2_coords", [])
    for m in system_data.get("map_directory", []):
        map_file_by_id[int(m["map_id"])] = String(m["json_file"])

func _gl2_tid_at(c: int, r: int) -> int:
    if global_l2_coords.is_empty():
        return r * 10 + c
    for tid in range(global_l2_coords.size()):
        var cr: Array = global_l2_coords[tid]
        if cr.size() >= 2 and int(cr[0]) == c and int(cr[1]) == r:
            return tid
    return -1

func _get_tex(rel_path: String) -> Texture2D:
    if rel_path == "":
        return null
    if not tex_cache.has(rel_path):
        var full := "res://assets/" + rel_path
        if ResourceLoader.exists(full):
            tex_cache[rel_path] = load(full)
        elif FileAccess.file_exists(full):
            var img := Image.load_from_file(ProjectSettings.globalize_path(full))
            tex_cache[rel_path] = ImageTexture.create_from_image(img) if img else null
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

func _get_item_dict(iid: int) -> Dictionary:
    for it in system_data.get("items", []):
        if int(it["id"]) == iid:
            return it
    return {}

func _get_magic_dict(mid: int) -> Dictionary:
    for mg in system_data.get("magics", []):
        if int(mg["id"]) == mid:
            return mg
    return {}

func _get_item_slot_kind(it: Dictionary) -> String:
    if it.is_empty(): return "key_item"
    var sk := String(it.get("slot_kind", ""))
    if sk != "": return sk
    var lo := int(it.get("type", 0)) & 0x0F
    if lo == 1: return "rhand"
    if lo == 2: return "body"
    if lo == 3: return "lhand"
    if lo == 4: return "head"
    if lo == 5: return "acc"
    if lo == 6 or lo == 7 or lo == 10: return "consumable"
    return "consumable" if int(it.get("power", 0)) > 0 else "key_item"

func _is_equippable_slot(kind: String) -> bool:
    return kind in ["rhand", "body", "lhand", "head", "acc"]

func _can_hero_equip(h: Dictionary, it: Dictionary) -> bool:
    if h.is_empty() or it.is_empty(): return false
    if not _is_equippable_slot(_get_item_slot_kind(it)): return false
    var mask := int(it.get("equip_mask", 0))
    if mask == 0: return true
    return (mask & (1 << (int(h.get("id", 1)) - 1))) != 0

func _get_hero_atk(h: Dictionary) -> int:
    var bonus := 0
    var eq: Dictionary = h.get("equip", {})
    for iid in eq.values():
        if int(iid) > 0:
            var it := _get_item_dict(int(iid))
            if not it.is_empty() and (int(it.get("type", 0)) & 0x0F) == 1:
                bonus += maxi(0, int(it.get("power", 0)))
    return int(h.get("str", 10)) + bonus

func _get_hero_def(h: Dictionary) -> int:
    var bonus := 0
    var eq: Dictionary = h.get("equip", {})
    for iid in eq.values():
        if int(iid) > 0:
            var it := _get_item_dict(int(iid))
            if not it.is_empty() and (int(it.get("type", 0)) & 0x0F) in [2, 3, 4, 5]:
                bonus += maxi(0, int(it.get("power", 0)))
    return int(h.get("def", 10)) + bonus

func _create_hero(hero_id: int) -> Dictionary:
    for h in system_data.get("heroes", []):
        if int(h["id"]) == hero_id:
            var bs: Dictionary = h["base_stats"]
            var slots: Dictionary = h.get("initial_equip_slots", {})
            var init_eq: Array = h.get("initial_equip_ids", [])
            var eq := {
                "head": int(slots.get("head", init_eq[0] if init_eq.size() > 0 else 0)),
                "body": int(slots.get("body", init_eq[1] if init_eq.size() > 1 else 0)),
                "rhand": int(slots.get("rhand", init_eq[2] if init_eq.size() > 2 else 0)),
                "lhand": int(slots.get("lhand", init_eq[3] if init_eq.size() > 3 else 0)),
                "acc1": int(slots.get("acc1", init_eq[4] if init_eq.size() > 4 else 0)),
                "acc2": int(slots.get("acc2", init_eq[5] if init_eq.size() > 5 else 0)),
            }
            var mgs: Array = []
            for mid in h.get("initial_magic_ids", []):
                mgs.append(int(mid))
            return {
                "id": int(h["id"]), "name": String(h["name"]),
                "class_id": int(h.get("class_id", 1)), "class_name": String(h["class_name"]),
                "level": int(h.get("initial_level", 1)), "sprite_file": String(h["sprite_file"]),
                "hp": int(bs["hp"]), "maxHp": int(bs["hp"]), "mp": int(bs["mp"]), "maxMp": int(bs["mp"]),
                "str": int(bs["str"]), "def": int(bs["def"]), "sta": int(bs.get("sta", bs["hp"])),
                "int": int(bs.get("int", bs["mp"])), "agi": int(bs["agi"]), "mojo": int(bs.get("mojo", 10)),
                "mdef": int(bs.get("mdef", 0)),
                "growth": h.get("growth", [2, 2, 4, 1, 1, 1, 1]),
                "learn_table": h.get("learn_table", []),
                "exp": 0, "equip": eq, "magics": mgs
            }
    return {
        "id": 1, "name": "Tim", "class_id": 1, "class_name": "Janitor", "level": 1,
        "sprite_file": "char_custom_45_Tim.png", "hp": 36, "maxHp": 36, "mp": 2, "maxMp": 2,
        "str": 14, "def": 12, "sta": 36, "int": 2, "agi": 2, "mojo": 1, "mdef": 3,
        "growth": [4, 2, 6, 2, 2, 1, 3], "learn_table": [], "exp": 0,
        "equip": {"head": 0, "body": 0, "rhand": 0, "lhand": 0, "acc1": 0, "acc2": 0}, "magics": []
    }

func _apply_hero_level_ups(h: Dictionary) -> void:
    var leveled := false
    var cid := int(h.get("class_id", 1))
    var smods: Array = [0, 0, 0, 0, 0, 0, 0]
    for c in system_data.get("classes", []):
        if int(c.get("id", -1)) == cid:
            smods = c.get("stat_mods", smods)
            break
    var gr: Array = h.get("growth", [2, 2, 4, 1, 1, 1, 1])
    while int(h["level"]) < 99 and int(h["exp"]) >= int(h["level"]) * int(h["level"]) * 20:
        h["level"] = int(h["level"]) + 1
        leveled = true
        var d_str := maxi(0, (int(gr[0]) if gr.size() > 0 else 2) + (int(smods[0]) if smods.size() > 0 else 0))
        var d_def := maxi(0, (int(gr[1]) if gr.size() > 1 else 2) + (int(smods[1]) if smods.size() > 1 else 0))
        var d_hp := maxi(1, (int(gr[2]) if gr.size() > 2 else 4) + (int(smods[2]) if smods.size() > 2 else 0))
        var d_mp := maxi(0, (int(gr[3]) if gr.size() > 3 else 1) + (int(smods[3]) if smods.size() > 3 else 0))
        var d_agi := maxi(0, (int(gr[4]) if gr.size() > 4 else 1) + (int(smods[4]) if smods.size() > 4 else 0))
        var d_mojo := maxi(0, (int(gr[5]) if gr.size() > 5 else 1) + (int(smods[5]) if smods.size() > 5 else 0))
        var d_mdef := maxi(0, (int(gr[6]) if gr.size() > 6 else 1) + (int(smods[6]) if smods.size() > 6 else 0))
        h["str"] = int(h["str"]) + d_str
        h["def"] = int(h["def"]) + d_def
        h["maxHp"] = int(h["maxHp"]) + d_hp
        h["hp"] = mini(int(h["maxHp"]), int(h["hp"]) + d_hp)
        h["maxMp"] = int(h["maxMp"]) + d_mp
        h["mp"] = mini(int(h["maxMp"]), int(h["mp"]) + d_mp)
        h["sta"] = int(h.get("sta", h["maxHp"])) + d_hp
        h["int"] = int(h.get("int", h["maxMp"])) + d_mp
        h["agi"] = int(h["agi"]) + d_agi
        h["mojo"] = int(h.get("mojo", 0)) + d_mojo
        h["mdef"] = int(h.get("mdef", 0)) + d_mdef
        for entry in h.get("learn_table", []):
            var mid := int(entry.get("magic_id", 0))
            if int(entry.get("level", 99)) <= int(h["level"]) and mid > 0:
                var mgs: Array = h["magics"]
                if not mgs.has(mid): mgs.append(mid)
    if leveled:
        var lu_sfx := int(system_data.get("config", {}).get("level_up_sfx", 75))
        _play_sfx(lu_sfx, 10)

func _reset_to_title() -> void:
    screen_mode = "title"
    title_anim_time = 0.0
    dialogue_queue.clear()
    script_stack.clear()
    active_effects.clear()
    weather_sub = 0
    wait_timer = 0.0
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    tint_anim.clear()
    cam_offset_anim.clear()
    pan_anim.clear()
    hero_move_queue.clear()
    hero_step_anim.clear()
    transition_anim.clear()
    bgm_vol_anim.clear()
    var title_bgm := int(system_data.get("title_edit", {}).get("bgm_id", 0))
    _play_bgm(title_bgm)
    queue_redraw()

func start_new_game() -> void:
    var title_bgm := int(system_data.get("title_edit", {}).get("bgm_id", 0))
    if title_bgm > 0 and (screen_mode != "title" or current_bgm_id != title_bgm):
        _play_bgm(title_bgm)
    var su: Dictionary = system_data.get("startup", {})
    switches.clear()
    inventory.clear()
    hero_visible = true
    hero_ghost = false
    hero_flash_timer = 0.0
    hero_gfx_override.clear()
    gold = int(su.get("initial_gold", 0))
    step_count = 0
    last_battle_won = true
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    tint_anim.clear()
    cam_offset = Vector2.ZERO
    cam_offset_anim.clear()
    pan_anim.clear()
    hero_move_queue.clear()
    hero_step_anim.clear()
    transition_anim.clear()
    flash_timer = 0.0
    shake_timer = 0.0
    weather_sub = 0
    active_effects.clear()
    dialogue_queue.clear()
    script_stack.clear()
    party.clear()
    for hid in su.get("initial_party_hero_ids", [1]):
        party.append(_create_hero(int(hid)))
    load_map(int(su.get("map_id", 1)), Vector2i(int(su.get("x", 18)), int(su.get("y", 2))), int(su.get("facing", 2)), true, 0)

func load_map(map_id: int, spawn: Vector2i, facing: int = -1, run_intro: bool = true, transition: int = -1) -> void:
    var md := _get_map_dict(map_id)
    if md.is_empty():
        return
    current_map = md
    current_map_id = map_id
    screen_mode = "map"
    script_stack.clear()
    dialogue_queue.clear()
    disabled_events.clear()
    active_effects.clear()
    cam_offset = Vector2.ZERO
    cam_offset_anim.clear()
    pan_anim.clear()
    hero_move_queue.clear()
    hero_step_anim.clear()
    weather_sub = 0
    wait_timer = 0.0
    if not editor_mode and transition >= 0:
        var ttype := transition & 3
        var dur := 0.18 if ttype == 0 else (0.45 if ttype == 1 else 0.42)
        transition_anim = {"type": ttype, "t": 0.0, "dur": dur}
    else:
        transition_anim.clear()
    ev_runtime.clear()
    var map_evs: Array = current_map.get("events", [])
    for idx in range(map_evs.size()):
        var ev: Dictionary = map_evs[idx]
        var pg := _get_active_page(ev)
        var mt := int(pg.get("move_type", 0)) if not pg.is_empty() else 0
        var ifc := int(pg.get("initial_facing", 2)) & 3 if not pg.is_empty() else 2
        ev_runtime[idx] = {
            "x": int(ev["x"]), "y": int(ev["y"]),
            "walk_from": Vector2(int(ev["x"]), int(ev["y"])), "walk_progress": 1.0,
            "move_queue": [], "step_anim": {},
            "facing": ifc,
            "gfx_file": "", "sprite_type": "", "sprite_id": -1, "hidden": false,
            "anim_frame": 1, "flash_timer": 0.0,
            "move_dir": (1 if mt == 2 else 2),
            "move_timer": 0.45 + float(idx % 7) * 0.14,
            "last_page_idx": int(pg.get("page_index", -1)) if not pg.is_empty() else -1,
        }
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    player_pos = Vector2i(clampi(spawn.x, 0, w - 1), clampi(spawn.y, 0, h - 1))
    walk_from = Vector2(player_pos)
    walk_progress = 1.0
    if facing >= 0 and facing <= 3:
        player_facing = facing
    if opt_map_select:
        for i in range(opt_map_select.item_count):
            if opt_map_select.get_item_id(i) == map_id:
                opt_map_select.select(i)
                break
    _refresh_editor_for_map()
    var mbgm := int(current_map.get("bgm_id", 0))
    if mbgm > 0 and not editor_mode:
        _play_bgm(mbgm)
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
        elif ct == "party_size_eq":
            if party.size() != int(c.get("amount", 1)): return false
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

func _get_map_object_meta(sprite_id: int) -> Dictionary:
    var tbl: Dictionary = system_data.get("map_objects", {})
    var v: Variant = tbl.get(str(sprite_id), null)
    return v if typeof(v) == TYPE_DICTIONARY else {}

func _get_ev_render_meta(ev: Dictionary, idx: int = -1, pg_override: Variant = null) -> Dictionary:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    var rt: Dictionary = ev_runtime.get(ev_idx, {})
    var pg: Dictionary = pg_override if typeof(pg_override) == TYPE_DICTIONARY else _get_active_page(ev)
    if pg.is_empty():
        return {"pg": {}, "stype": "none", "spr_id": 0, "sfile": "", "obj_meta": {}, "width_tiles": 1}
    var rt_st := String(rt.get("sprite_type", ""))
    var has_ov := rt_st != ""
    var stype := rt_st if has_ov else String(pg.get("sprite_type", "none"))
    var spr_id := int(rt.get("sprite_id", 0)) if (has_ov and int(rt.get("sprite_id", -1)) >= 0) else int(pg.get("sprite_id", 0))
    var sfile := String(rt.get("gfx_file", "")) if has_ov else (String(pg.get("sprite_file", "")) if pg.get("sprite_file") != null else "")
    var obj_meta := _get_map_object_meta(spr_id) if stype == "map_object" else {}
    var w_tiles := 2 if (stype == "map_object" and ((int(obj_meta.get("width", 24)) >= 48) or spr_id >= 0x72)) else 1
    return {"pg": pg, "stype": stype, "spr_id": spr_id, "sfile": sfile, "obj_meta": obj_meta, "width_tiles": w_tiles}

func _sync_ev_runtime_page(ev: Dictionary, idx: int) -> void:
    if not ev_runtime.has(idx): return
    var rt: Dictionary = ev_runtime[idx]
    var pg := _get_active_page(ev)
    var pidx := int(pg.get("page_index", -1)) if not pg.is_empty() else -1
    if int(rt.get("last_page_idx", -1)) != pidx:
        rt["last_page_idx"] = pidx
        rt["gfx_file"] = ""
        rt["sprite_type"] = ""
        rt["sprite_id"] = -1
        rt["hidden"] = false
        var is_speaking := (not dialogue_queue.is_empty()) and (dialogue_queue[0].get("event", {}) == ev)
        if not is_speaking and not pg.is_empty() and pg.has("initial_facing"):
            rt["facing"] = int(pg["initial_facing"]) & 3

func _trigger_dir_allows(pg: Dictionary, move_dir: int) -> bool:
    if pg.is_empty() or move_dir < 0 or move_dir > 3:
        return true
    var mask := int(pg.get("trigger_dir_mask", 0))
    if mask == 0:
        return true
    var req_bit := 0x08 << ((move_dir + 2) & 3)
    return (mask & req_bit) != 0

func _is_ev_blocking(ev: Dictionary, idx: int = -1, check_x: int = -999) -> bool:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    if ev_runtime.has(ev_idx) and bool(ev_runtime[ev_idx].get("hidden", false)):
        return false
    var meta := _get_ev_render_meta(ev, ev_idx)
    var pg: Dictionary = meta["pg"]
    var st := String(meta["stype"])
    if pg.is_empty() or st == "" or st == "none": return false
    if bool(pg.get("is_ghost", false)): return false
    if st == "map_object":
        var om: Dictionary = meta["obj_meta"]
        if om.is_empty(): return true
        var epos := _get_ev_pos(ev, ev_idx)
        if check_x != -999 and int(meta["width_tiles"]) > 1 and check_x == epos.x + 1:
            return not bool(om.get("passable_right", false))
        return not bool(om.get("passable", false))
    var tr := int(pg.get("trigger_byte", 0)) & 7
    if tr == 3 or tr == 4: return false
    return st == "builtin_char" or st == "custom_char"

func _find_events_at(pos: Vector2i) -> Array:
    var hits: Array = []
    var evs: Array = current_map.get("events", [])
    for idx in range(evs.size()):
        var ev: Dictionary = evs[idx]
        _sync_ev_runtime_page(ev, idx)
        var epos := _get_ev_pos(ev, idx)
        var pg := _get_active_page(ev)
        var meta := _get_ev_render_meta(ev, idx, pg)
        var hits_x := (epos.x == pos.x) or (int(meta["width_tiles"]) > 1 and epos.x + 1 == pos.x)
        if hits_x and epos.y == pos.y:
            hits.append({"ev": ev, "idx": idx, "pg": pg, "meta": meta})
    return hits

func _find_ev_at(pos: Vector2i) -> Dictionary:
    var hits := _find_events_at(pos)
    for h in hits:
        var pg: Dictionary = h["pg"]
        if not pg.is_empty() and ((int(pg.get("trigger_byte", 0)) & 7) > 0 or not pg.get("commands", []).is_empty()):
            return h["ev"]
    return hits[0]["ev"] if not hits.is_empty() else {}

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
        var epos := _get_ev_pos(ev, idx)
        var meta := _get_ev_render_meta(ev, idx)
        var hits_x := (epos.x == pos.x) or (int(meta["width_tiles"]) > 1 and epos.x + 1 == pos.x)
        if hits_x and epos.y == pos.y and _is_ev_blocking(ev, idx, pos.x):
            return false
    return true

func _is_npc_tile_passable(pos: Vector2i, self_idx: int) -> bool:
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if pos.x < 0 or pos.y < 0 or pos.x >= w or pos.y >= h:
        return false
    if pos == player_pos:
        return false
    var pass_grid: Array = current_map.get("passable", [])
    if pos.y < pass_grid.size() and pos.x < pass_grid[pos.y].size():
        if int(pass_grid[pos.y][pos.x]) == 0:
            return false
    var evs: Array = current_map.get("events", [])
    for idx in range(evs.size()):
        if idx == self_idx: continue
        var ev: Dictionary = evs[idx]
        var epos := _get_ev_pos(ev, idx)
        var meta := _get_ev_render_meta(ev, idx)
        var hits_x := (epos.x == pos.x) or (int(meta["width_tiles"]) > 1 and epos.x + 1 == pos.x)
        if hits_x and epos.y == pos.y and _is_ev_blocking(ev, idx, pos.x):
            return false
    return true

func _tick_npcs(delta: float) -> void:
    if screen_mode != "map" or not script_stack.is_empty() or not dialogue_queue.is_empty() or _has_pending_cutscene_motion():
        return
    var evs: Array = current_map.get("events", [])
    for idx in range(evs.size()):
        if not ev_runtime.has(idx): continue
        var rt: Dictionary = ev_runtime[idx]
        if float(rt.get("flash_timer", 0.0)) > 0.0:
            rt["flash_timer"] = maxf(0.0, float(rt["flash_timer"]) - delta)
        if bool(rt.get("hidden", false)): continue
        var ev: Dictionary = evs[idx]
        _sync_ev_runtime_page(ev, idx)
        var pg := _get_active_page(ev)
        if pg.is_empty(): continue
        var mt := int(pg.get("move_type", 0))
        if mt == 0: continue
        rt["move_timer"] = float(rt.get("move_timer", 0.5)) - delta
        if float(rt["move_timer"]) > 0.0: continue
        rt["move_timer"] = 0.26 if mt == 6 else (0.30 if mt == 7 else 0.65 + randf() * 0.55)
        if mt == 6:
            rt["anim_frame"] = (int(rt.get("anim_frame", 1)) + 1) % 3
            continue
        if mt == 7:
            rt["flash_timer"] = 0.18 if float(rt.get("flash_timer", 0.0)) <= 0.0 else 0.0
            continue
        var dir := int(rt.get("facing", 2))
        if mt == 1:
            dir = randi() % 4
        elif mt == 2:
            var md2 := int(rt.get("move_dir", 1))
            dir = md2 if (md2 == 1 or md2 == 3) else 1
        elif mt == 3:
            var md3 := int(rt.get("move_dir", 2))
            dir = md3 if (md3 == 0 or md3 == 2) else 2
        elif mt == 4 or mt == 5:
            var dx := player_pos.x - int(rt["x"])
            var dy := player_pos.y - int(rt["y"])
            var sgn := 1 if mt == 4 else -1
            if absi(dx) > absi(dy):
                dir = 1 if (dx * sgn) > 0 else 3
            elif dy != 0:
                dir = 2 if (dy * sgn) > 0 else 0
            else:
                continue
        var np := Vector2i(int(rt["x"]), int(rt["y"])) + PS1_DIRS[dir]
        rt["facing"] = dir
        if _is_npc_tile_passable(np, idx):
            rt["walk_from"] = Vector2(int(rt["x"]), int(rt["y"]))
            rt["x"] = np.x
            rt["y"] = np.y
            rt["walk_progress"] = 1.0
            rt["anim_frame"] = (int(rt.get("anim_frame", 1)) + 1) % 3
        elif mt == 2:
            rt["move_dir"] = 3 if dir == 1 else 1
            rt["facing"] = rt["move_dir"]
        elif mt == 3:
            rt["move_dir"] = 0 if dir == 2 else 2
            rt["facing"] = rt["move_dir"]

func _use_inventory_item(item_id: int) -> bool:
    var it := _get_item_dict(item_id)
    var iname := String(it.get("name", "Item#%d" % item_id))
    var check_coords := [player_pos, player_pos + PS1_DIRS[player_facing]]
    for cp in check_coords:
        for h in _find_events_at(cp):
            var pg: Dictionary = h["pg"]
            var tr := int(pg.get("trigger_byte", 0)) & 7 if not pg.is_empty() else 0
            if not pg.is_empty() and (tr == 3 or tr == 4) and int(pg.get("required_item_id", -1)) == item_id:
                screen_mode = "map"
                menu_state["msg"] = ""
                _execute_event(h["ev"])
                return true
    var kind := _get_item_slot_kind(it)
    if (kind == "consumable" or kind == "tool") and int(inventory.get(item_id, 0)) > 0:
        if kind == "consumable":
            inventory[item_id] = int(inventory[item_id]) - 1
        var heal := maxi(15, absi(int(it.get("power", 25))))
        for p in party:
            p["hp"] = mini(int(p["maxHp"]), int(p["hp"]) + heal)
        menu_state["msg"] = "Used %s: +%d HP!" % [iname, heal]
        _play_sfx(10, 10)
        queue_redraw()
        return true
    menu_state["msg"] = "Used %s, nothing happened." % iname
    queue_redraw()
    return false

func _get_usable_inventory_ids() -> Array:
    var res: Array = []
    for iid in _get_positive_inventory():
        var k := _get_item_slot_kind(_get_item_dict(iid))
        if k == "consumable" or k == "tool":
            res.append(iid)
    return res

func _has_pending_cutscene_motion() -> bool:
    if not tint_anim.is_empty() or not cam_offset_anim.is_empty() or not pan_anim.is_empty() or not hero_step_anim.is_empty() or not hero_move_queue.is_empty():
        return true
    for rt in ev_runtime.values():
        if typeof(rt) == TYPE_DICTIONARY:
            if not rt.get("step_anim", {}).is_empty() or not rt.get("move_queue", []).is_empty():
                return true
    return false

func _start_next_hero_step() -> bool:
    if not hero_step_anim.is_empty() or hero_move_queue.is_empty():
        return false
    var st: Dictionary = hero_move_queue.pop_front()
    var sdir := int(st.get("dir", -1))
    if sdir >= 0 and sdir <= 3:
        player_facing = sdir
    walk_from = Vector2(player_pos)
    player_pos = Vector2i(int(st["toX"]), int(st["toY"]))
    walk_progress = 0.0
    anim_frame = (anim_frame + 1) % 3
    hero_step_anim = {
        "from": walk_from,
        "to": Vector2(player_pos),
        "t": 0.0,
        "dur": float(st.get("dur", 0.145)),
    }
    return true

func _start_next_ev_step(rt: Dictionary) -> bool:
    var mq: Array = rt.get("move_queue", [])
    if not rt.get("step_anim", {}).is_empty() or mq.is_empty():
        return false
    var st: Dictionary = mq.pop_front()
    var sdir := int(st.get("dir", -1))
    if String(rt.get("sprite_type", "")) != "map_object" and sdir >= 0 and sdir <= 3:
        rt["facing"] = sdir
    var wf := Vector2(int(rt["x"]), int(rt["y"]))
    rt["walk_from"] = wf
    rt["x"] = int(st["toX"])
    rt["y"] = int(st["toY"])
    rt["walk_progress"] = 0.0
    rt["anim_frame"] = (int(rt.get("anim_frame", 1)) + 1) % 3
    rt["step_anim"] = {
        "from": wf,
        "to": Vector2(int(rt["x"]), int(rt["y"])),
        "t": 0.0,
        "dur": float(st.get("dur", 0.160)),
    }
    return true

func _step_cutscene_motion(delta: float) -> bool:
    var redraw := false
    if not bgm_vol_anim.is_empty():
        bgm_vol_anim["t"] = float(bgm_vol_anim.get("t", 0.0)) + delta
        var bt := clampf(float(bgm_vol_anim["t"]) / maxf(0.01, float(bgm_vol_anim.get("dur", 0.667))), 0.0, 1.0)
        bgm_volume = lerpf(float(bgm_vol_anim["from"]), float(bgm_vol_anim["to"]), bt)
        _apply_bgm_audio_props()
        if bt >= 1.0:
            bgm_vol_anim.clear()
    if not tint_anim.is_empty():
        redraw = true
        tint_anim["t"] = float(tint_anim.get("t", 0.0)) + delta
        var tt := clampf(float(tint_anim["t"]) / maxf(0.01, float(tint_anim.get("dur", 0.45))), 0.0, 1.0)
        var fc: Color = tint_anim["from"]
        var tc: Color = tint_anim["to"]
        screen_tint = fc.lerp(tc, tt)
        if tt >= 1.0:
            tint_anim.clear()
    if not cam_offset_anim.is_empty():
        redraw = true
        cam_offset_anim["t"] = float(cam_offset_anim.get("t", 0.0)) + delta
        var ct := clampf(float(cam_offset_anim["t"]) / maxf(0.01, float(cam_offset_anim.get("dur", 0.3))), 0.0, 1.0)
        var ease := 2.0 * ct * ct if ct < 0.5 else 1.0 - pow(-2.0 * ct + 2.0, 2.0) * 0.5
        var fv: Vector2 = cam_offset_anim["from"]
        var tv: Vector2 = cam_offset_anim["to"]
        cam_offset = fv.lerp(tv, ease)
        if ct >= 1.0:
            cam_offset_anim.clear()
    if not pan_anim.is_empty():
        redraw = true
        pan_anim["t"] = float(pan_anim.get("t", 0.0)) + delta
        if float(pan_anim["t"]) >= maxf(0.01, float(pan_anim.get("dur", 0.3))):
            pan_anim.clear()
    if not hero_step_anim.is_empty():
        redraw = true
        hero_step_anim["t"] = float(hero_step_anim.get("t", 0.0)) + delta
        var ht := clampf(float(hero_step_anim["t"]) / maxf(0.01, float(hero_step_anim.get("dur", 0.145))), 0.0, 1.0)
        walk_progress = ht
        if ht >= 1.0:
            walk_from = Vector2(player_pos)
            walk_progress = 1.0
            hero_step_anim.clear()
            if not hero_move_queue.is_empty():
                _start_next_hero_step()
    elif walk_progress < 1.0:
        redraw = true
        walk_progress = minf(1.0, walk_progress + delta * 8.0)
    for rt_v in ev_runtime.values():
        if typeof(rt_v) != TYPE_DICTIONARY:
            continue
        var rt: Dictionary = rt_v
        var sa: Dictionary = rt.get("step_anim", {})
        if not sa.is_empty():
            redraw = true
            sa["t"] = float(sa.get("t", 0.0)) + delta
            var et := clampf(float(sa["t"]) / maxf(0.01, float(sa.get("dur", 0.160))), 0.0, 1.0)
            rt["walk_progress"] = et
            if et >= 1.0:
                rt["walk_from"] = Vector2(int(rt["x"]), int(rt["y"]))
                rt["walk_progress"] = 1.0
                rt["step_anim"] = {}
                if not rt.get("move_queue", []).is_empty():
                    _start_next_ev_step(rt)
        elif float(rt.get("walk_progress", 1.0)) < 1.0:
            redraw = true
            rt["walk_progress"] = minf(1.0, float(rt["walk_progress"]) + delta * 8.0)
    if not transition_anim.is_empty():
        redraw = true
        transition_anim["t"] = float(transition_anim.get("t", 0.0)) + delta
        if float(transition_anim["t"]) >= maxf(0.01, float(transition_anim.get("dur", 0.25))):
            transition_anim.clear()
    return redraw

func _process(delta: float) -> void:
    fx_clock += delta
    if screen_mode == "title":
        title_anim_time += delta
        queue_redraw()
    if not dialogue_queue.is_empty():
        var front: Dictionary = dialogue_queue[0]
        if bool(front.get("is_title_card", false)):
            front["anim_time"] = float(front.get("anim_time", 0.0)) + delta
            queue_redraw()
        elif int(front.get("style", 0)) == 4 and not front.has("choices"):
            front["shown_time"] = float(front.get("shown_time", 0.0)) + delta
            if bool(front.get("closing", false)):
                front["close_time"] = float(front.get("close_time", 0.0)) + delta
                if float(front["close_time"]) >= 0.24:
                    dialogue_queue.pop_front()
                    _pump_script()
            queue_redraw()
    if _step_cutscene_motion(delta):
        queue_redraw()
    if hero_flash_timer > 0.0:
        hero_flash_timer = maxf(0.0, hero_flash_timer - delta)
        queue_redraw()
    if flash_timer > 0.0:
        flash_timer = maxf(0.0, flash_timer - delta)
        queue_redraw()
    if shake_timer > 0.0:
        shake_timer = maxf(0.0, shake_timer - delta)
        queue_redraw()
    if not editor_mode:
        if screen_mode == "credits":
            credits_scroll_y = maxf(-90.0, credits_scroll_y - delta * 22.0)
            queue_redraw()
        elif screen_mode == "battle" and not battle_state.get("fx", []).is_empty():
            queue_redraw()
        elif screen_mode == "map":
            _tick_npcs(delta)
            if not active_effects.is_empty() or weather_sub == 10:
                queue_redraw()
            if not dialogue_queue.is_empty() and int(dialogue_queue[0].get("style", 0)) == 3:
                queue_redraw()
            if wait_timer > 0.0:
                wait_timer -= delta
                if wait_timer <= 0.0:
                    wait_timer = 0.0
                    _pump_script()
                    queue_redraw()
            elif not script_stack.is_empty() and dialogue_queue.is_empty() and not _has_pending_cutscene_motion():
                _pump_script()
                queue_redraw()
            elif script_stack.is_empty() and dialogue_queue.is_empty() and walk_progress >= 1.0 and not _has_pending_cutscene_motion():
                var now_ms := Time.get_ticks_msec()
                if now_ms - last_step_ms >= 125:
                    var hdir := -1
                    if Input.is_action_pressed("ui_up"): hdir = 0
                    elif Input.is_action_pressed("ui_right"): hdir = 1
                    elif Input.is_action_pressed("ui_down"): hdir = 2
                    elif Input.is_action_pressed("ui_left"): hdir = 3
                    if hdir >= 0:
                        last_step_ms = now_ms
                        _attempt_move_dir(hdir, true)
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
        if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
            _reset_to_title()
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
        _toggle_game_menu()
        get_viewport().set_input_as_handled()
        return

    if screen_mode == "menu":
        if event.is_action_pressed("ui_cancel"):
            _handle_menu_cancel()
        elif event.is_action_pressed("ui_up"):
            _navigate_menu(0, -1)
        elif event.is_action_pressed("ui_down"):
            _navigate_menu(0, 1)
        elif event.is_action_pressed("ui_left"):
            _navigate_menu(-1, 0)
        elif event.is_action_pressed("ui_right"):
            _navigate_menu(1, 0)
        elif event.is_action_pressed("ui_accept"):
            _confirm_menu_action()
        queue_redraw()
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
            _play_sfx(1, 10)
            queue_redraw()
        elif event.is_action_pressed("ui_down"):
            var sz: int = shop_state.get("item_ids", []).size()
            if sz > 0:
                shop_state["cursor"] = mini(sz - 1, int(shop_state.get("cursor", 0)) + 1)
                _play_sfx(1, 10)
            queue_redraw()
        elif event.is_action_pressed("ui_accept"):
            _buy_selected_shop_item()
        return

    if screen_mode == "battle":
        var subm := String(battle_state.get("sub_menu", ""))
        var bvic := bool(battle_state.get("victory", false))
        if event is InputEventKey and event.pressed:
            if bvic:
                if event.keycode in [KEY_ENTER, KEY_SPACE, KEY_Z, KEY_1]:
                    _battle_action("done")
                return
            if event.is_action_pressed("ui_cancel"):
                if subm != "":
                    battle_state["sub_menu"] = ""
                    _play_sfx(2, 10)
                    queue_redraw()
                else:
                    _battle_action("flee")
                return
            if subm != "":
                var list_sz := 1
                if subm == "moves" and not party.is_empty():
                    list_sz = maxi(1, party[0].get("magics", []).size())
                elif subm == "stuff":
                    list_sz = maxi(1, _get_usable_inventory_ids().size())
                if event.is_action_pressed("ui_up"):
                    battle_state["sub_cursor"] = (int(battle_state.get("sub_cursor", 0)) - 1 + list_sz) % list_sz
                    _play_sfx(1, 10)
                    queue_redraw()
                elif event.is_action_pressed("ui_down"):
                    battle_state["sub_cursor"] = (int(battle_state.get("sub_cursor", 0)) + 1) % list_sz
                    _play_sfx(1, 10)
                    queue_redraw()
                elif event.is_action_pressed("ui_accept"):
                    if subm == "moves" and not party.is_empty():
                        var mgs: Array = party[0].get("magics", [])
                        if not mgs.is_empty():
                            _battle_action("cast_magic", int(mgs[mini(int(battle_state.get("sub_cursor", 0)), mgs.size() - 1)]))
                    elif subm == "stuff":
                        var u_ids := _get_usable_inventory_ids()
                        if not u_ids.is_empty():
                            _battle_action("use_item", int(u_ids[mini(int(battle_state.get("sub_cursor", 0)), u_ids.size() - 1)]))
                return
            if event.keycode == KEY_1: _battle_action("attack")
            elif event.keycode == KEY_2: _battle_action("moves_menu")
            elif event.keycode == KEY_3: _battle_action("juke")
            elif event.keycode == KEY_4: _battle_action("stuff_menu")
            elif event.keycode == KEY_5: _battle_action("flee")
            elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
                battle_state["cmd_cursor"] = (int(battle_state.get("cmd_cursor", 0)) + 4) % 5
                _play_sfx(1, 10)
                queue_redraw()
            elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
                battle_state["cmd_cursor"] = (int(battle_state.get("cmd_cursor", 0)) + 1) % 5
                _play_sfx(1, 10)
                queue_redraw()
            elif event.is_action_pressed("ui_accept"):
                var acts := ["attack", "moves_menu", "juke", "stuff_menu", "flee"]
                _battle_action(acts[int(battle_state.get("cmd_cursor", 0)) % 5])
        elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            var mp := (event.position - Vector2(16, 56)) * 0.5
            if Rect2(0, 0, PLAY_W, PLAY_H).has_point(mp):
                if bvic:
                    _battle_action("done")
                elif subm != "":
                    if mp.y >= 106 and mp.y <= 126 and mp.x >= 210:
                        battle_state["sub_menu"] = ""
                        _play_sfx(2, 10)
                        queue_redraw()
                    else:
                        var vi := int((mp.y - 126.0) / 14.0)
                        if subm == "moves" and not party.is_empty():
                            var mgs: Array = party[0].get("magics", [])
                            var start := maxi(0, mini(mgs.size() - 5, int(battle_state.get("sub_cursor", 0)) - 2))
                            if vi >= 0 and vi < 5 and start + vi < mgs.size():
                                battle_state["sub_cursor"] = start + vi
                                _battle_action("cast_magic", int(mgs[start + vi]))
                        elif subm == "stuff":
                            var u_ids := _get_usable_inventory_ids()
                            var start_u := maxi(0, mini(u_ids.size() - 5, int(battle_state.get("sub_cursor", 0)) - 2))
                            if vi >= 0 and vi < 5 and start_u + vi < u_ids.size():
                                battle_state["sub_cursor"] = start_u + vi
                                _battle_action("use_item", int(u_ids[start_u + vi]))
                elif mp.y >= 182:
                    var idx := clampi(int((mp.x - 8.0) / 59.0), 0, 4)
                    var acts := ["attack", "moves_menu", "juke", "stuff_menu", "flee"]
                    _battle_action(acts[idx])
        return

    if not dialogue_queue.is_empty():
        var cur: Dictionary = dialogue_queue[0]
        if cur.has("choices"):
            var chs: Array = cur["choices"]
            if event.is_action_pressed("ui_up"):
                choice_cursor = (choice_cursor - 1 + chs.size()) % chs.size()
                _play_sfx(1, 10)
                queue_redraw()
                return
            elif event.is_action_pressed("ui_down"):
                choice_cursor = (choice_cursor + 1) % chs.size()
                _play_sfx(1, 10)
                queue_redraw()
                return
        if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.position.y > 44):
            _advance_dialogue(choice_cursor)
            get_viewport().set_input_as_handled()
        return

    # WAIT command / cutscene motion blocks controller input until finished
    if not script_stack.is_empty() or _has_pending_cutscene_motion():
        return

    if event.is_action_pressed("ui_accept"):
        _interact()
        return

    var hdir := -1
    if event.is_action_pressed("ui_up"): hdir = 0
    elif event.is_action_pressed("ui_right"): hdir = 1
    elif event.is_action_pressed("ui_down"): hdir = 2
    elif event.is_action_pressed("ui_left"): hdir = 3
    if hdir >= 0:
        last_step_ms = Time.get_ticks_msec()
        _attempt_move_dir(hdir, true)
        queue_redraw()

func _attempt_move_dir(move_dir: int, animate_walk: bool) -> void:
    if screen_mode != "map" or not script_stack.is_empty() or not dialogue_queue.is_empty() or _has_pending_cutscene_motion():
        return
    player_facing = move_dir
    anim_frame = (anim_frame + 1) % 3
    var np := player_pos + PS1_DIRS[move_dir]
    # Touch trigger (trigger_byte & 7 == 1)
    if not noclip:
        for h in _find_events_at(np):
            var pg: Dictionary = h["pg"]
            if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 1 and _trigger_dir_allows(pg, move_dir):
                if not _is_tile_passable(np) or _is_ev_blocking(h["ev"], int(h["idx"]), np.x):
                    _execute_event(h["ev"])
                    return
    if _is_tile_passable(np):
        walk_from = Vector2(player_pos)
        walk_progress = 0.0 if animate_walk else 1.0
        player_pos = np
        step_count += 1
        for h in _find_events_at(np):
            var pg2: Dictionary = h["pg"]
            if not pg2.is_empty():
                var st := int(pg2.get("trigger_byte", 0)) & 7
                if st == 1 and _trigger_dir_allows(pg2, move_dir):
                    _execute_event(h["ev"])
                    return
        if encounters_enabled and current_map_id >= 3 and step_count % 18 == 0:
            var ez: Variant = current_map.get("encounter_zone", null)
            if typeof(ez) == TYPE_DICTIONARY and not ez.get("monster_ids", []).is_empty():
                var mids: Array = ez["monster_ids"]
                var mid := int(mids[randi() % mids.size()])
                _start_battle([mid], int(ez.get("battle_bg_id", 2)), false)

func _interact() -> void:
    # Check trigger (trigger_byte & 7 == 2)
    var target := player_pos + PS1_DIRS[player_facing]
    var picked: Dictionary = {}
    for h in _find_events_at(target):
        var pg: Dictionary = h["pg"]
        if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 2 and _trigger_dir_allows(pg, player_facing):
            picked = h
            break
    if picked.is_empty():
        for h in _find_events_at(player_pos):
            var pg2: Dictionary = h["pg"]
            if not pg2.is_empty() and (int(pg2.get("trigger_byte", 0)) & 7) == 2:
                picked = h
                break
    if not picked.is_empty():
        var eidx := int(picked["idx"])
        var pgp: Dictionary = picked["pg"]
        var is_fixed := bool(pgp.get("fixed_facing", false))
        if ev_runtime.has(eidx) and not is_fixed:
            var st := String(ev_runtime[eidx].get("sprite_type", ""))
            if st == "": st = String(pgp.get("sprite_type", "none"))
            if st == "builtin_char" or st == "custom_char":
                ev_runtime[eidx]["facing"] = (player_facing + 2) & 3
        _execute_event(picked["ev"])

func _toggle_game_menu() -> void:
    if screen_mode == "menu":
        screen_mode = "map"
        _play_sfx(2, 10)
    elif screen_mode == "map" and script_stack.is_empty() and dialogue_queue.is_empty() and not _has_pending_cutscene_motion():
        screen_mode = "menu"
        menu_state = {"tab": "main", "main_cursor": 0, "sub_cursor": 0, "hero_idx": 0, "msg": ""}
        _play_sfx(1, 10)
    queue_redraw()

func _handle_menu_cancel() -> void:
    if String(menu_state.get("tab", "main")) != "main":
        menu_state["tab"] = "main"
        menu_state["msg"] = ""
    else:
        screen_mode = "map"
    _play_sfx(2, 10)
    queue_redraw()

func _get_positive_inventory() -> Array:
    var res: Array = []
    for k in inventory.keys():
        if int(inventory[k]) > 0:
            res.append(int(k))
    res.sort()
    return res

func _get_equip_gear_ids() -> Array:
    var res: Array = []
    for iid in _get_positive_inventory():
        var it := _get_item_dict(iid)
        if _is_equippable_slot(_get_item_slot_kind(it)):
            res.append(iid)
    return res

func _navigate_menu(dx: int, dy: int) -> void:
    var tab := String(menu_state.get("tab", "main"))
    if dx != 0 and party.size() > 1 and tab in ["equip", "status", "moves"]:
        menu_state["hero_idx"] = (int(menu_state.get("hero_idx", 0)) + (1 if dx > 0 else -1) + party.size()) % party.size()
        _play_sfx(1, 10)
        return
    if dy == 0: return
    var max_len := 5
    if tab == "stuff":
        max_len = maxi(1, _get_positive_inventory().size())
    elif tab == "moves":
        var hi := clampi(int(menu_state.get("hero_idx", 0)), 0, maxi(0, party.size() - 1))
        var mgs: Array = party[hi].get("magics", []) if not party.is_empty() else []
        max_len = maxi(1, mgs.size())
    elif tab == "equip":
        max_len = maxi(1, _get_equip_gear_ids().size())
    elif tab == "system":
        max_len = 4
    if tab == "main":
        menu_state["main_cursor"] = (int(menu_state.get("main_cursor", 0)) + dy + max_len) % max_len
    else:
        menu_state["sub_cursor"] = (int(menu_state.get("sub_cursor", 0)) + dy + max_len) % max_len
    _play_sfx(1, 10)

func _confirm_menu_action() -> void:
    var tab := String(menu_state.get("tab", "main"))
    if tab == "main":
        var tabs := ["stuff", "moves", "equip", "status", "system"]
        menu_state["tab"] = tabs[int(menu_state.get("main_cursor", 0)) % 5]
        menu_state["sub_cursor"] = 0
        menu_state["msg"] = ""
        _play_sfx(1, 10)
        return
    if tab == "stuff":
        var ids := _get_positive_inventory()
        if ids.is_empty(): return
        var iid := int(ids[mini(int(menu_state.get("sub_cursor", 0)), ids.size() - 1)])
        _use_inventory_item(iid)
        return
    if tab == "moves":
        if party.is_empty(): return
        var h: Dictionary = party[clampi(int(menu_state.get("hero_idx", 0)), 0, party.size() - 1)]
        var mgs: Array = h.get("magics", [])
        if mgs.is_empty(): return
        var mid := int(mgs[mini(int(menu_state.get("sub_cursor", 0)), mgs.size() - 1)])
        var mg := _get_magic_dict(mid)
        if not mg.is_empty():
            var is_heal := (String(mg.get("magic_mode", "")) == "heal" or int(mg.get("effect_type", 0)) == 8)
            if int(h["mp"]) >= int(mg["mp_cost"]) and is_heal and int(mg["power"]) > 0:
                h["mp"] = int(h["mp"]) - int(mg["mp_cost"])
                for p in party:
                    p["hp"] = mini(int(p["maxHp"]), int(p["hp"]) + int(mg["power"]))
                menu_state["msg"] = "Cast %s: +%d HP!" % [String(mg["name"]), int(mg["power"])]
                _play_sfx(10, 10)
            else:
                menu_state["msg"] = "Not enough MP." if int(h["mp"]) < int(mg["mp_cost"]) else "Battle-only %s." % _term("moves", "Move")
                _play_sfx(3, 10)
        return
    if tab == "equip":
        var gids := _get_equip_gear_ids()
        if party.is_empty() or gids.is_empty(): return
        var h2: Dictionary = party[clampi(int(menu_state.get("hero_idx", 0)), 0, party.size() - 1)]
        var giid := int(gids[mini(int(menu_state.get("sub_cursor", 0)), gids.size() - 1)])
        var it := _get_item_dict(giid)
        if not _can_hero_equip(h2, it):
            menu_state["msg"] = "%s can't equip %s!" % [String(h2["name"]), String(it.get("name", ""))]
            _play_sfx(3, 10)
            return
        var kind := _get_item_slot_kind(it)
        var slot := kind
        if kind == "acc":
            slot = "acc2" if (int(h2["equip"].get("acc1", 0)) > 0 and int(h2["equip"].get("acc2", 0)) == 0) else "acc1"
        h2["equip"][slot] = giid
        menu_state["msg"] = "%s equipped %s!" % [String(h2["name"]), String(it.get("name", ""))]
        _play_sfx(1, 12)
        return
    if tab == "system":
        var sc := int(menu_state.get("sub_cursor", 0))
        if sc == 0:
            _perform_save()
            screen_mode = "menu"
            menu_state["msg"] = "Saved to user://save_slot_0.json!"
        elif sc == 1:
            menu_state["msg"] = "Loaded Save!" if _load_save() else "No Save found."
        elif sc == 2:
            audio_enabled = not audio_enabled
            if not audio_enabled and bgm_player: bgm_player.stop()
            elif audio_enabled and current_bgm_id > 0:
                var bid := current_bgm_id
                current_bgm_id = 0
                _play_bgm(bid)
        elif sc == 3:
            encounters_enabled = not encounters_enabled

func _execute_event(ev: Dictionary) -> void:
    var eidx := _get_ev_idx(ev)
    if eidx >= 0 and bool(disabled_events.get(eidx, false)): return
    var pg := _get_active_page(ev)
    if pg.is_empty(): return
    if bool(ev.get("is_treasure", false)) or (int(ev.get("flags", 0)) & 3) == 2:
        if eidx >= 0: disabled_events[eidx] = true
        var pages_t: Array = ev.get("pages", [])
        if not pages_t.is_empty():
            var p0: Dictionary = pages_t[0]
            for c in p0.get("conditions", []):
                if String(c.get("type", "")) == "switch_on" and c.has("switch_id"):
                    switches[int(c["switch_id"])] = true
        if eidx >= 0: _sync_ev_runtime_page(ev, eidx)
    var cmds: Array = pg.get("commands", [])
    if cmds.is_empty(): return
    script_stack.append({"cmds": cmds, "pc": 0, "event": ev, "page": pg, "is_intro": false})
    _pump_script()

func _enqueue_message_chunks(cmd: Dictionary, frame: Dictionary) -> void:
    var style := int(cmd.get("style", 0))
    var all_lines: Array = []
    if cmd.has("lines") and not cmd["lines"].is_empty():
        for ln in cmd["lines"]:
            all_lines.append(String(ln))
    else:
        for ln2 in String(cmd.get("text", "")).split("\n"):
            all_lines.append(String(ln2))
    var ev_obj: Dictionary = frame.get("event", {})
    if style == 3:
        dialogue_queue.append({
            "lines": all_lines,
            "text": "\n".join(all_lines),
            "style": 3,
            "scroll_offset": float(PLAY_H),
            "event": ev_obj,
        })
        return
    if style == 4:
        while all_lines.size() > 1 and String(all_lines[0]).strip_edges() == "":
            all_lines.pop_front()
        while all_lines.size() > 1 and String(all_lines[all_lines.size() - 1]).strip_edges() == "":
            all_lines.pop_back()
        for k in range(all_lines.size()):
            all_lines[k] = String(all_lines[k]).strip_edges()
    for i in range(0, maxi(1, all_lines.size()), 4):
        var chunk: Array = all_lines.slice(i, i + 4)
        dialogue_queue.append({
            "lines": chunk,
            "text": "\n".join(chunk),
            "style": style,
            "shown_time": 0.0,
            "closing": false,
            "close_time": 0.0,
            "event": ev_obj,
        })

func _resolve_call_event_target(ev_id: int, page_num: int) -> Dictionary:
    var evs: Array = current_map.get("events", [])
    for pass_i in range(2):
        var allow_treasure := (pass_i == 1)
        for i in range(evs.size()):
            var tev: Dictionary = evs[i]
            if int(tev.get("event_id", -1)) != ev_id: continue
            if not allow_treasure and (bool(tev.get("is_treasure", false)) or bool(disabled_events.get(i, false))):
                continue
            var tpages: Array = tev.get("pages", [])
            if tpages.is_empty(): continue
            var idx := tpages.size() - page_num if tpages.size() >= page_num else 0
            var tpg: Dictionary = tpages[clampi(idx, 0, tpages.size() - 1)]
            if not tpg.get("commands", []).is_empty():
                return {"ev": tev, "pg": tpg}
    return {}

# --- ASYNC BYTECODE SCRIPT VM ---
func _pump_script() -> void:
    var guard := 0
    while not script_stack.is_empty() and dialogue_queue.is_empty() and screen_mode == "map" and wait_timer <= 0.0 and not _has_pending_cutscene_motion():
        guard += 1
        if guard > 2500:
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

        if op == "END_BRANCH" or op == "ELSE_BRANCH" or op == "END" or op == "EXIT_EVENT" or op == "OP_0x00":
            if op == "EXIT_EVENT":
                var ev_ex: Dictionary = frame.get("event", {})
                if not ev_ex.is_empty():
                    var ex_idx := _get_ev_idx(ev_ex)
                    if ex_idx >= 0: disabled_events[ex_idx] = true
            script_stack.pop_back()
            continue
        elif op == "MESSAGE":
            _enqueue_message_chunks(cmd, frame)
            choice_cursor = 0
            break
        elif op == "DISPLAY_TITLE":
            var te: Dictionary = system_data.get("title_edit", {})
            dialogue_queue.append({
                "is_title_card": true,
                "anim_time": 0.0,
                "text": String(te.get("title_text", "- W A R R I O R -")),
                "style": 4
            })
            break
        elif op == "CHOICE_YES_NO":
            choice_cursor = 0
            dialogue_queue.append({"choices": ["Yes", "No"], "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "CHOICE_KEY":
            var bi_k: Array = cmd.get("branch_indices", [])
            var tgt_k: int = int(bi_k[0]) if (last_battle_won and bi_k.size() >= 1) else (int(bi_k[1]) if bi_k.size() >= 2 else -1)
            if tgt_k >= 0: frame["pc"] = tgt_k
        elif op == "CHOICE" or op == "CHOICE_CONT":
            choice_cursor = 0
            var chs: Array = cmd.get("choices", ["Option 1", "Option 2"])
            dialogue_queue.append({"choices": chs, "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "RAND_BRANCH_2":
            var bi: Array = cmd.get("branch_indices", [])
            if bi.size() >= 2:
                frame["pc"] = int(bi[1]) if (randf() * 100.0 < float(cmd.get("chance", 50))) else int(bi[0])
        elif op == "RAND_BRANCH_3":
            var bi3: Array = cmd.get("branch_indices", [])
            if bi3.size() >= 3:
                var r := randf() * 100.0
                var c1 := float(cmd.get("chance1", 33))
                var c2 := float(cmd.get("chance2", 33))
                var c0 := maxf(0.0, 100.0 - c1 - c2)
                frame["pc"] = int(bi3[0]) if r < c0 else (int(bi3[1]) if r < c0 + c1 else int(bi3[2]))
        elif op == "CALL_EVENT":
            var resolved := _resolve_call_event_target(int(cmd.get("event_id", -1)), int(cmd.get("page_num", 1)))
            if not resolved.is_empty():
                script_stack.append({"cmds": resolved["pg"]["commands"], "pc": 0, "event": resolved["ev"], "page": resolved["pg"], "is_intro": false})
        elif op == "TELEPORT":
            var dst_map := int(cmd.get("map_id", 0))
            if dst_map > 0 and map_file_by_id.has(dst_map):
                var trans := int(cmd.get("transition", cmd.get("dir", 0)))
                load_map(dst_map, Vector2i(int(cmd.get("x", 0)), int(cmd.get("y", 0))), -1, true, trans)
                return
        elif op == "WAIT":
            var fr := int(cmd.get("frames", 0))
            if fr > 0:
                wait_timer = float(fr) * 0.1
                break
        elif op == "SET_SWITCH":
            switches[int(cmd["switch_id"])] = int(cmd.get("value", 1)) > 0
        elif op == "CLEAR_SWITCH":
            switches[int(cmd["switch_id"])] = false
        elif op == "SET_SWITCH_RANGE":
            for sid in range(int(cmd["start_id"]), int(cmd["end_id"]) + 1):
                switches[sid] = true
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
                _apply_hero_level_ups(p)
        elif op == "CHANGE_STAT":
            var shid_s := int(cmd.get("hero_id", 1))
            var st_name := String(cmd.get("stat", ""))
            var delta_s := int(cmd.get("amount", 0))
            for p in party:
                if int(p["id"]) == shid_s:
                    if st_name == "str": p["str"] = maxi(1, int(p["str"]) + delta_s)
                    elif st_name == "def": p["def"] = maxi(1, int(p["def"]) + delta_s)
                    elif st_name == "maxHp" or st_name == "sta":
                        p["maxHp"] = maxi(1, int(p["maxHp"]) + delta_s)
                        p["hp"] = mini(int(p["maxHp"]), int(p["hp"]) + delta_s)
                        p["sta"] = int(p["maxHp"])
                    elif st_name == "maxMp" or st_name == "int":
                        p["maxMp"] = maxi(0, int(p["maxMp"]) + delta_s)
                        p["mp"] = mini(int(p["maxMp"]), int(p["mp"]) + delta_s)
                        p["int"] = int(p["maxMp"])
                    elif st_name == "agi": p["agi"] = maxi(1, int(p["agi"]) + delta_s)
                    elif st_name == "mojo": p["mojo"] = maxi(0, int(p.get("mojo", 0)) + delta_s)
        elif op == "CHANGE_CLASS":
            var chid_c := int(cmd.get("hero_id", 1))
            var clid := int(cmd.get("class_id", 1))
            for c in system_data.get("classes", []):
                if int(c.get("id", -1)) == clid:
                    for p in party:
                        if int(p["id"]) == chid_c:
                            p["class_id"] = clid
                            p["class_name"] = String(c["name"])
                    break
        elif op == "REMOVE_EQUIP":
            var rhid := int(cmd.get("hero_id", 1))
            for p in party:
                if int(p["id"]) == rhid:
                    p["equip"] = {"head": 0, "body": 0, "rhand": 0, "lhand": 0, "acc1": 0, "acc2": 0}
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
            hero_ghost = false
        elif op == "SHOW_PORTRAIT":
            var pa := int(cmd.get("arg", 0))
            if pa == 5 or pa == 7: hero_flash_timer = 0.9
            elif pa == 10: hero_ghost = not hero_ghost
        elif op == "TOGGLE_HERO":
            hero_visible = not hero_visible
        elif op == "SET_HERO_FACING":
            var fc := int(cmd.get("facing", 2))
            if fc <= 3: player_facing = fc
        elif op == "STEP_HERO":
            var sd := int(cmd.get("dir", 2))
            var steps := maxi(0, int(cmd.get("steps", 1)))
            if sd >= 0 and sd <= 3:
                player_facing = sd
                var dv: Vector2i = PS1_DIRS[sd]
                var mw := int(current_map.get("width", 24))
                var mh := int(current_map.get("height", 20))
                var start_p := player_pos
                if not hero_visible:
                    var np := Vector2i(clampi(start_p.x + dv.x * steps, 0, mw - 1), clampi(start_p.y + dv.y * steps, 0, mh - 1))
                    player_pos = np
                    walk_from = Vector2(np)
                    walk_progress = 1.0
                    if np != start_p:
                        var dist := Vector2(np - start_p).length()
                        pan_anim = {"from": Vector2(start_p), "to": Vector2(np), "t": 0.0, "dur": clampf(dist * 0.2, 0.22, 2.6)}
                        break
                else:
                    var cx := start_p.x
                    var cy := start_p.y
                    var queued := false
                    for _si in range(steps):
                        var nx := clampi(cx + dv.x, 0, mw - 1)
                        var ny := clampi(cy + dv.y, 0, mh - 1)
                        if nx != cx or ny != cy:
                            hero_move_queue.append({"toX": nx, "toY": ny, "dir": sd, "dur": 0.145})
                            cx = nx
                            cy = ny
                            queued = true
                    if queued:
                        _start_next_hero_step()
                        break
        elif op == "MOVE_PARTY_TO":
            var mw2 := int(current_map.get("width", 24))
            var mh2 := int(current_map.get("height", 20))
            var start_p2 := player_pos
            var tx2 := clampi(int(cmd.get("x", start_p2.x)), 0, mw2 - 1)
            var ty2 := clampi(int(cmd.get("y", start_p2.y)), 0, mh2 - 1)
            if tx2 != start_p2.x or ty2 != start_p2.y:
                if not hero_visible:
                    player_pos = Vector2i(tx2, ty2)
                    walk_from = Vector2(player_pos)
                    walk_progress = 1.0
                    var dist2 := Vector2(player_pos - start_p2).length()
                    pan_anim = {"from": Vector2(start_p2), "to": Vector2(player_pos), "t": 0.0, "dur": clampf(dist2 * 0.2, 0.22, 2.6)}
                    break
                else:
                    var cx2 := start_p2.x
                    var cy2 := start_p2.y
                    var queued2 := false
                    while cx2 != tx2:
                        var d_x := 1 if tx2 > cx2 else 3
                        cx2 += (1 if tx2 > cx2 else -1)
                        hero_move_queue.append({"toX": cx2, "toY": cy2, "dir": d_x, "dur": 0.145})
                        queued2 = true
                    while cy2 != ty2:
                        var d_y := 2 if ty2 > cy2 else 0
                        cy2 += (1 if ty2 > cy2 else -1)
                        hero_move_queue.append({"toX": cx2, "toY": cy2, "dir": d_y, "dur": 0.145})
                        queued2 = true
                    if queued2:
                        _start_next_hero_step()
                        break
        elif op == "SHIFT_CAMERA":
            var target_cam := Vector2(float(cmd.get("dx", 0)), float(cmd.get("dy", 0)))
            if target_cam != cam_offset:
                var cdist := (target_cam - cam_offset).length()
                cam_offset_anim = {"from": cam_offset, "to": target_cam, "t": 0.0, "dur": clampf(cdist * 0.18, 0.24, 1.4)}
                break
        elif op == "RESET_CAMERA":
            if cam_offset != Vector2.ZERO:
                var cdist0 := cam_offset.length()
                cam_offset_anim = {"from": cam_offset, "to": Vector2.ZERO, "t": 0.0, "dur": clampf(cdist0 * 0.18, 0.24, 1.4)}
                break
        elif op == "SET_EVENT_DIR":
            var ev_d: Dictionary = frame.get("event", {})
            if not ev_d.is_empty():
                var didx := _get_ev_idx(ev_d)
                var dval := int(cmd.get("dir", 2))
                if ev_runtime.has(didx) and dval >= 0 and dval <= 3:
                    ev_runtime[didx]["facing"] = dval
        elif op == "TURN_RIGHT" or op == "TURN_LEFT":
            var ev_t: Dictionary = frame.get("event", {})
            if not ev_t.is_empty():
                var tidx := _get_ev_idx(ev_t)
                if ev_runtime.has(tidx):
                    ev_runtime[tidx]["facing"] = (int(ev_runtime[tidx]["facing"]) + (1 if op == "TURN_RIGHT" else 3)) & 3
        elif op == "MOVE_SELF":
            var ev_obj: Dictionary = frame.get("event", {})
            if not ev_obj.is_empty():
                var eidx := _get_ev_idx(ev_obj)
                var d := int(cmd.get("dir", 2))
                var stp := maxi(0, int(cmd.get("steps", 1)))
                var step_dur := 0.095 if int(cmd.get("speed", 0)) >= 16 else 0.160
                if ev_runtime.has(eidx) and d >= 0 and d <= 3:
                    var rt: Dictionary = ev_runtime[eidx]
                    if String(rt.get("sprite_type", "")) != "map_object":
                        rt["facing"] = d
                    var dv_e := PS1_DIRS[d]
                    if stp > 0 and dv_e != Vector2i.ZERO:
                        var ecx := int(rt["x"])
                        var ecy := int(rt["y"])
                        var eq: Array = rt.get("move_queue", [])
                        for _sei in range(stp):
                            ecx += dv_e.x
                            ecy += dv_e.y
                            eq.append({"toX": ecx, "toY": ecy, "dir": d, "dur": step_dur})
                        rt["move_queue"] = eq
                        _start_next_ev_step(rt)
                        break
        elif op == "MOVE_EVENT_TO":
            var ev_obj2: Dictionary = frame.get("event", {})
            if not ev_obj2.is_empty():
                var eidx2 := _get_ev_idx(ev_obj2)
                var step_dur2 := 0.095 if int(cmd.get("speed", 0)) >= 16 else 0.160
                if ev_runtime.has(eidx2):
                    var rt2: Dictionary = ev_runtime[eidx2]
                    var etx := int(cmd.get("x", int(rt2["x"])))
                    var ety := int(cmd.get("y", int(rt2["y"])))
                    var ecx2 := int(rt2["x"])
                    var ecy2 := int(rt2["y"])
                    var eq2: Array = rt2.get("move_queue", [])
                    var queued_e := false
                    while ecx2 != etx:
                        var edx := 1 if etx > ecx2 else 3
                        ecx2 += (1 if etx > ecx2 else -1)
                        eq2.append({"toX": ecx2, "toY": ecy2, "dir": edx, "dur": step_dur2})
                        queued_e = true
                    while ecy2 != ety:
                        var edy := 2 if ety > ecy2 else 0
                        ecy2 += (1 if ety > ecy2 else -1)
                        eq2.append({"toX": ecx2, "toY": ecy2, "dir": edy, "dur": step_dur2})
                        queued_e = true
                    if queued_e:
                        rt2["move_queue"] = eq2
                        _start_next_ev_step(rt2)
                        break
        elif op == "FLASH_EVENT":
            var ev_f: Dictionary = frame.get("event", {})
            if not ev_f.is_empty():
                var fidx := _get_ev_idx(ev_f)
                if ev_runtime.has(fidx):
                    ev_runtime[fidx]["flash_timer"] = float(int(cmd.get("frames", 10))) * 0.055
        elif op == "HIDE_EVENT" or op == "SHOW_EVENT":
            var ev_h: Dictionary = frame.get("event", {})
            if not ev_h.is_empty():
                var hidx := _get_ev_idx(ev_h)
                if ev_runtime.has(hidx):
                    ev_runtime[hidx]["hidden"] = (op == "HIDE_EVENT")
        elif op == "SET_EVENT_GFX":
            var ev_obj3: Dictionary = frame.get("event", {})
            if not ev_obj3.is_empty():
                var eidx3 := _get_ev_idx(ev_obj3)
                if ev_runtime.has(eidx3):
                    var rt3: Dictionary = ev_runtime[eidx3]
                    var stype3 := String(cmd.get("sprite_type", "none"))
                    var spr_id3 := int(cmd.get("sprite_id", -1))
                    rt3["sprite_type"] = stype3
                    rt3["sprite_id"] = spr_id3
                    if stype3 == "map_object" and spr_id3 >= 0:
                        var om3 := _get_map_object_meta(spr_id3)
                        var vfiles: Array = om3.get("variant_files", [])
                        var pal3 := int(cmd.get("pal", cmd.get("facing", 0))) & 3
                        if pal3 < vfiles.size() and String(vfiles[pal3]) != "":
                            rt3["gfx_file"] = String(vfiles[pal3])
                        else:
                            rt3["gfx_file"] = String(cmd.get("sprite_file", ""))
                    else:
                        rt3["gfx_file"] = String(cmd.get("sprite_file", ""))
                        var efc := int(cmd.get("facing", 255))
                        if efc <= 3: rt3["facing"] = efc
        elif op == "SET_SCREEN_TINT":
            screen_tint = Color(float(cmd.get("r", 128)) / 255.0, float(cmd.get("g", 128)) / 255.0, float(cmd.get("b", 128)) / 255.0, 1.0)
            tint_anim.clear()
        elif op == "FADE_SCREEN_TINT":
            var tgt_c := Color(float(cmd.get("r", 128)) / 255.0, float(cmd.get("g", 128)) / 255.0, float(cmd.get("b", 128)) / 255.0, 1.0)
            var dur_t := clampf(float(cmd.get("speed", 4)) * 0.09, 0.30, 1.40)
            tint_anim = {"from": screen_tint, "to": tgt_c, "t": 0.0, "dur": dur_t}
            break
        elif op == "FADE_OUT":
            tint_anim = {"from": screen_tint, "to": Color(0, 0, 0, 1), "t": 0.0, "dur": 0.45}
            break
        elif op == "RESTORE_SCREEN":
            tint_anim = {"from": screen_tint, "to": Color(0.5, 0.5, 0.5, 1), "t": 0.0, "dur": 0.45}
            break
        elif op == "SCREEN_SHAKE":
            shake_timer = 0.65
        elif op == "SCREEN_FLASH" or op == "FLASH_BRIEF":
            flash_color = Color(1, 1, 1, 0.65) if (int(cmd.get("color", 2)) == 2 or op == "FLASH_BRIEF") else Color(1.0, 0.4, 0.25, 0.55)
            flash_timer = 0.18
        elif op == "SCREEN_EFFECT":
            if int(cmd.get("sfx_id", 0)) > 0:
                _play_sfx(int(cmd["sfx_id"]), 10)
            var sub := int(cmd.get("sub", 0))
            if sub == 10:
                weather_sub = 10
            else:
                active_effects.append({"sub": sub, "target": int(cmd.get("target", 0)), "t": 0.0, "dur": 0.8})
        elif op == "PLAY_BGM":
            _play_bgm(int(cmd.get("bgm_id", 0)))
        elif op == "SET_BGM_VOLUME" or op == "PLAY_ME":
            var lvl := int(cmd.get("level", cmd.get("track_id", 10)))
            var target_vol := 1.0 if lvl >= 10 else float(BGM_VOL_TABLE[maxi(0, lvl)]) / 100.0
            bgm_vol_anim = {"from": bgm_volume, "to": target_vol, "t": 0.0, "dur": 0.667}
        elif op == "SET_BGM_TEMPO" or op == "SET_BGM_FADE":
            var raw_idx := int(cmd.get("tempo_idx", cmd.get("arg", 10)))
            var tidx_b := raw_idx if (raw_idx >= 0 and raw_idx < BGM_TEMPO_PCT.size()) else 10
            bgm_rate = float(BGM_TEMPO_PCT[tidx_b]) / 100.0
            _apply_bgm_audio_props()
        elif op == "SET_BGM_REVERB" or op == "SET_BGM_TEMPO_REVERB":
            bgm_reverb = {
                "type": int(cmd.get("reverb_type", cmd.get("tempo", 0))),
                "depth": int(cmd.get("reverb_depth", cmd.get("reverb", 0))),
            }
        elif op == "SPEED_UP" or op == "SLOW_DOWN":
            bgm_rate = clampf(1.0 - float(cmd.get("delta", 0)) * 0.02, 0.5, 1.8)
            _apply_bgm_audio_props()
        elif op == "PLAY_SFX":
            _play_sfx(int(cmd.get("sfx_id", 1)), int(cmd.get("param", 10)))
        elif op == "SFX_TRIGGER":
            _play_sfx(int(cmd.get("sfx_id", cmd.get("track_id", 1))), 10)
        elif op == "BATTLE" or op == "BOSS_BATTLE":
            _start_battle(cmd.get("monster_ids", [1]), int(cmd.get("bg_id", 1)), bool(cmd.get("no_flee", false)))
            break
        elif op == "SHOP" or op == "EQUIP_SHOP":
            shop_state = {"item_ids": cmd.get("item_ids", []), "is_equip": (op == "EQUIP_SHOP"), "cursor": 0}
            screen_mode = "shop"
            break
        elif op == "OPEN_SAVE_MENU":
            screen_mode = "save"
            break
        elif op == "PLAY_CREDITS":
            credits_scroll_y = float(PLAY_H)
            screen_mode = "credits"
            break
        elif op == "GAME_OVER":
            screen_mode = "gameover"
            break
    queue_redraw()

func _advance_dialogue(idx: int) -> void:
    if dialogue_queue.is_empty(): return
    var front: Dictionary = dialogue_queue[0]
    if int(front.get("style", 0)) == 4 and not bool(front.get("is_title_card", false)) and not front.has("choices"):
        if not bool(front.get("closing", false)):
            front["closing"] = true
            front["close_time"] = 0.0
            _play_sfx(1, 10)
            queue_redraw()
        return
    var cur: Dictionary = dialogue_queue.pop_front()
    _play_sfx(1, 10)
    if cur.has("choices") and cur.has("frame"):
        var bi: Array = cur.get("branch_indices", [])
        if idx >= 0 and idx < bi.size():
            cur["frame"]["pc"] = int(bi[idx])
    _pump_script()
    queue_redraw()

func _perform_save() -> void:
    var sf := FileAccess.open("user://save_slot_0.json", FileAccess.WRITE)
    if sf:
        sf.store_string(JSON.stringify({"map_id": current_map_id, "x": player_pos.x, "y": player_pos.y, "facing": player_facing, "hero_visible": hero_visible, "gold": gold, "switches": switches, "inventory": inventory, "party": party}))
    screen_mode = "map"
    _pump_script()
    queue_redraw()

func _load_save() -> bool:
    if not FileAccess.file_exists("user://save_slot_0.json"):
        return false
    var sf := FileAccess.open("user://save_slot_0.json", FileAccess.READ)
    if not sf: return false
    var parsed: Variant = JSON.parse_string(sf.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY: return false
    switches = parsed.get("switches", {})
    inventory = parsed.get("inventory", {})
    if parsed.has("party") and not parsed["party"].is_empty():
        party = parsed["party"]
    gold = int(parsed.get("gold", 0))
    hero_visible = bool(parsed.get("hero_visible", true))
    load_map(int(parsed.get("map_id", 1)), Vector2i(int(parsed.get("x", 18)), int(parsed.get("y", 21))), int(parsed.get("facing", 2)), false)
    return true

func _buy_selected_shop_item() -> void:
    var ids: Array = shop_state.get("item_ids", [])
    var cur := int(shop_state.get("cursor", 0))
    if cur >= 0 and cur < ids.size():
        var iid := int(ids[cur])
        var it := _get_item_dict(iid)
        if not it.is_empty() and gold >= int(it["price"]):
            gold -= int(it["price"])
            inventory[iid] = int(inventory.get(iid, 0)) + 1
            _play_sfx(11, 10)
        else:
            _play_sfx(3, 8)
    queue_redraw()

func _start_battle(mids: Array, bg_id: int, no_flee: bool) -> void:
    var enemies: Array = []
    for mid in mids:
        for m in system_data.get("monsters", []):
            if int(m["id"]) == int(mid):
                enemies.append({"mon": m, "hp": int(m["hp"]), "maxHp": int(m["hp"]), "hit_until": 0.0})
                break
    if enemies.is_empty(): return
    var mnames: Array[String] = []
    for en in enemies:
        mnames.append(String(en["mon"]["name"]))
    battle_state = {
        "enemies": enemies, "bg_id": bg_id, "no_flee": no_flee,
        "cmd_cursor": 0, "sub_menu": "", "sub_cursor": 0, "guarding": false,
        "turn": 0, "fx": [],
        "victory": false, "log": ["%s block the way!" % ", ".join(mnames)]
    }
    screen_mode = "battle"
    _play_sfx(21, 10)
    queue_redraw()

func _battle_action(kind: String, param_id: int = 0) -> void:
    if bool(battle_state.get("victory", false)) or kind == "done":
        last_battle_won = true
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    if kind == "moves_menu":
        battle_state["sub_menu"] = "moves"
        battle_state["sub_cursor"] = 0
        _play_sfx(1, 10)
        queue_redraw()
        return
    if kind == "stuff_menu":
        battle_state["sub_menu"] = "stuff"
        battle_state["sub_cursor"] = 0
        _play_sfx(1, 10)
        queue_redraw()
        return
    if kind == "flee":
        if bool(battle_state.get("no_flee", false)):
            battle_state["log"] = ["Can't flee from this boss!"]
            _play_sfx(3, 10)
            queue_redraw()
            return
        last_battle_won = false
        _play_sfx(18, 10)
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    var enemies: Array = battle_state.get("enemies", [])
    var tgt_idx := -1
    for i in range(enemies.size()):
        if int(enemies[i]["hp"]) > 0:
            tgt_idx = i
            break
    if tgt_idx < 0: return
    var target: Dictionary = enemies[tgt_idx]
    var leader: Dictionary = party[0] if not party.is_empty() else _create_hero(1)
    battle_state["guarding"] = false
    battle_state["sub_menu"] = ""
    var fx_list: Array = battle_state.get("fx", [])
    var turn := int(battle_state.get("turn", 0))

    if kind == "cast_magic":
        var mg := _get_magic_dict(param_id)
        if mg.is_empty():
            battle_state["log"] = ["No %s selected!" % _term("moves", "Move")]
            _play_sfx(3, 10)
            queue_redraw()
            return
        if int(leader["mp"]) < int(mg["mp_cost"]):
            battle_state["log"] = ["Need %d MP for %s!" % [int(mg["mp_cost"]), String(mg["name"])]]
            _play_sfx(3, 10)
            queue_redraw()
            return
        leader["mp"] = int(leader["mp"]) - int(mg["mp_cost"])
        turn += 1
        battle_state["turn"] = turn
        if String(mg.get("magic_mode", "")) == "heal" or int(mg.get("effect_type", 0)) == 8:
            var heal_p := maxi(20, int(mg.get("power", 30)))
            for p in party: p["hp"] = mini(int(p["maxHp"]), int(p["hp"]) + heal_p)
            fx_list.append({"kind": "magic", "cell": 8, "tgt_idx": -1, "start": fx_clock, "dur": 0.44, "dmg": 0})
            battle_state["log"] = ["%s casts %s! +%d HP!" % [String(leader["name"]), String(mg["name"]), heal_p]]
            _play_sfx(10, 11)
        else:
            var bpwr := int(mg["power"]) if int(mg.get("power", 0)) > 0 else 22
            var dmg_m := maxi(8, int(float(bpwr) * 1.15 + float(leader.get("int", 6)) * 1.1 - float(target["mon"].get("mdef", 0)) * 0.25))
            target["hp"] = maxi(0, int(target["hp"]) - dmg_m)
            target["hit_until"] = fx_clock + 0.32
            var cells := [0, 3, 19, 29, 10]
            fx_list.append({"kind": "magic", "cell": cells[turn % 5], "tgt_idx": tgt_idx, "start": fx_clock, "dur": 0.46, "dmg": dmg_m})
            battle_state["log"] = ["%s casts %s! %d dmg!" % [String(leader["name"]), String(mg["name"]), dmg_m]]
            _play_sfx(33, 10)
    elif kind == "use_item":
        var it := _get_item_dict(param_id)
        if it.is_empty() or int(inventory.get(param_id, 0)) <= 0:
            battle_state["log"] = ["No item available!"]
            _play_sfx(3, 10)
            queue_redraw()
            return
        if _get_item_slot_kind(it) == "consumable":
            inventory[param_id] = int(inventory[param_id]) - 1
        turn += 1
        battle_state["turn"] = turn
        var heal_i := maxi(20, absi(int(it.get("power", 25))))
        for p in party: p["hp"] = mini(int(p["maxHp"]), int(p["hp"]) + heal_i)
        fx_list.append({"kind": "magic", "cell": 8, "tgt_idx": -1, "start": fx_clock, "dur": 0.42, "dmg": 0})
        battle_state["log"] = ["Used %s! Party +%d HP!" % [String(it["name"]), heal_i]]
        _play_sfx(10, 11)
    elif kind == "juke":
        # Juke = Guard (halves incoming monster damage this turn)
        turn += 1
        battle_state["turn"] = turn
        battle_state["guarding"] = true
        battle_state["log"] = ["Party %ss (Guard)! Damage halved." % _term("juke", "Juke")]
        _play_sfx(1, 8)
    elif kind == "attack":
        turn += 1
        battle_state["turn"] = turn
        var total_dmg := 0
        for p in party:
            total_dmg += maxi(4, int(float(_get_hero_atk(p)) * 1.5 - float(target["mon"]["def"]) * 0.35 + randf() * 7.0))
        target["hp"] = maxi(0, int(target["hp"]) - total_dmg)
        target["hit_until"] = fx_clock + 0.28
        fx_list.append({"kind": "slash", "cell": 8 + (turn % 3), "tgt_idx": tgt_idx, "start": fx_clock, "dur": 0.42, "dmg": total_dmg})
        battle_state["log"] = ["Party hits %s for %d!" % [target["mon"]["name"], total_dmg]]
        _play_sfx(25, 10)

    var alive: Array = []
    for e in enemies:
        if int(e["hp"]) > 0: alive.append(e)
    if alive.is_empty():
        battle_state["victory"] = true
        last_battle_won = true
        var tot_exp := 0
        var tot_gold := 0
        for e in enemies:
            tot_exp += int(e["mon"]["exp"])
            tot_gold += int(e["mon"]["gold"])
            var did := int(e["mon"].get("drop_item_id", 0))
            if did > 0:
                inventory[did] = int(inventory.get(did, 0)) + 1
        gold += tot_gold
        for p in party:
            p["exp"] = int(p["exp"]) + tot_exp
            _apply_hero_level_ups(p)
        battle_state["log"] = ["Victory! +%d EXP, +%d %s!" % [tot_exp, tot_gold, _term("currency", "Change")]]
        _play_sfx(66, 10)
        queue_redraw()
        return

    var atk_e: Dictionary = alive[randi() % alive.size()]
    if not party.is_empty():
        var pt: Dictionary = party[randi() % party.size()]
        var mdmg := maxi(1, int(float(atk_e["mon"]["atk"]) * 0.6 - float(_get_hero_def(pt)) * 0.3 + randf() * 5.0))
        if bool(battle_state.get("guarding", false)):
            mdmg = maxi(1, mdmg / 2)
        pt["hp"] = maxi(1, int(pt["hp"]) - mdmg)
        battle_state["log"].append("%s strikes %s for %d!" % [String(atk_e["mon"]["name"]), String(pt["name"]), mdmg])
        while battle_state["log"].size() > 2:
            battle_state["log"].pop_front()
    queue_redraw()

# --- RENDERING ---
func _draw_ps1_box(rx: float, ry: float, rw: float, rh: float, gold_border: bool = false, dark: bool = false) -> void:
    var fill := Color(0.03, 0.04, 0.09, 0.94) if dark else Color(0.08, 0.14, 0.34, 0.94)
    draw_rect(Rect2(rx, ry, rw, rh), fill)
    var wtex := _get_tex("ui/ui_window_blue.png")
    if wtex != null and not dark:
        draw_texture_rect(wtex, Rect2(rx + 2, ry + 2, rw - 4, rh - 4), false, Color(1, 1, 1, 0.55))
    draw_rect(Rect2(rx + 0.5, ry + 0.5, rw - 1.0, rh - 1.0), Color(0.94, 0.78, 0.33) if gold_border else Color(0.82, 0.86, 0.95), false, 1.5)
    draw_rect(Rect2(rx + 2.5, ry + 2.5, rw - 5.0, rh - 5.0), Color(0.29, 0.35, 0.54), false, 1.0)

func _draw_more_arrow(cx: float, cy: float) -> void:
    if int(fx_clock * 3.0) % 2 == 0:
        var f := ThemeDB.fallback_font
        draw_string(f, Vector2(cx - 4.0, cy + 3.0), "▼", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))

func _draw_map_viewport(cols: int, rows: int, view_w: int, view_h: int, is_edit: bool) -> Vector2:
    var w := int(current_map["width"])
    var h := int(current_map["height"])
    var l1: Array = current_map["layer1"]
    var l2: Array = current_map["layer2"]
    var l2_above: Array = current_map.get("layer2_above", [])
    var pass_grid: Array = current_map.get("passable", [])
    var atlas := _get_tex("tilesets/" + String(current_map["tileset_atlas"]))
    var gl2_atlas := _get_tex("tilesets/" + String(system_data.get("global_l2_atlas", "tileset_global_l2.png")))
    var sub_atlas: Texture2D = null
    if int(current_map.get("sub_mode", 0)) == 1 and current_map.get("sub_tileset_file") != null:
        sub_atlas = _get_tex("tilesets/" + String(current_map["sub_tileset_file"]))
    var sub_map: Variant = current_map.get("sub_tile_map", null)

    var hx := float(player_pos.x) if walk_progress >= 1.0 else lerpf(walk_from.x, float(player_pos.x), walk_progress)
    var hy := float(player_pos.y) if walk_progress >= 1.0 else lerpf(walk_from.y, float(player_pos.y), walk_progress)
    if not is_edit and not pan_anim.is_empty():
        var pt := clampf(float(pan_anim.get("t", 0.0)) / maxf(0.01, float(pan_anim.get("dur", 0.3))), 0.0, 1.0)
        var ease_p := 2.0 * pt * pt if pt < 0.5 else 1.0 - pow(-2.0 * pt + 2.0, 2.0) * 0.5
        var pf: Vector2 = pan_anim["from"]
        var pto: Vector2 = pan_anim["to"]
        hx = lerpf(pf.x, pto.x, ease_p)
        hy = lerpf(pf.y, pto.y, ease_p)

    var cam_x := float(edit_cam.x) if is_edit else clampf(hx - float(cols) * 0.5 + 0.5, 0.0, float(maxi(0, w - cols))) + cam_offset.x
    var cam_y := float(edit_cam.y) if is_edit else clampf(hy - float(rows) * 0.5 + 0.5, 0.0, float(maxi(0, h - rows))) + cam_offset.y

    var sx0 := clampi(int(floor(cam_x)), 0, maxi(0, w - 1))
    var sy0 := clampi(int(floor(cam_y)), 0, maxi(0, h - 1))
    var sx1 := mini(w - 1, sx0 + cols + 1)
    var sy1 := mini(h - 1, sy0 + rows + 1)

    # 1) Ground L1 + Non-overhead L2
    for my in range(sy0, sy1 + 1):
        var dy := (float(my) - cam_y) * 24.0
        for mx in range(sx0, sx1 + 1):
            var dp := Vector2((float(mx) - cam_x) * 24.0, dy)
            if sub_atlas != null and typeof(sub_map) == TYPE_ARRAY:
                var stid := int(sub_map[(mx % 13) + (my % 10) * 13])
                _draw_atlas_tile(sub_atlas, stid, dp)
            var t1 := int(l1[my][mx])
            if int(current_map.get("sub_mode", 0)) != 1 or t1 != 0:
                _draw_atlas_tile(atlas, t1, dp)
            var t2 := int(l2[my][mx])
            var above := (my < l2_above.size() and mx < l2_above[my].size() and int(l2_above[my][mx]) == 1)
            if t2 >= 0 and not above:
                _draw_atlas_tile(gl2_atlas if t2 < 200 else atlas, t2, dp, t2 < 200)
            if is_edit and edit_show_collision and my < pass_grid.size() and int(pass_grid[my][mx]) == 0:
                draw_rect(Rect2(dp, Vector2(24, 24)), Color(0.9, 0.2, 0.2, 0.35))

    # 2) Collect Y-sorted events & player (and ghost actors)
    var actors: Array = []
    var ghosts: Array = []
    var events: Array = current_map.get("events", [])
    for idx in range(events.size()):
        var ev: Dictionary = events[idx]
        if not is_edit and ev_runtime.has(idx):
            var rt_chk: Dictionary = ev_runtime[idx]
            if bool(rt_chk.get("hidden", false)): continue
            if float(rt_chk.get("flash_timer", 0.0)) > 0.0 and int(fx_clock * 14.0) % 2 == 0: continue
        if not is_edit:
            _sync_ev_runtime_page(ev, idx)
        var pg := _get_active_page(ev)
        if pg.is_empty() and is_edit and not ev.get("pages", []).is_empty():
            pg = ev["pages"][ev["pages"].size() - 1]
        var rt_ev: Dictionary = ev_runtime.get(idx, {})
        var wp := float(rt_ev.get("walk_progress", 1.0)) if not is_edit else 1.0
        var epos := Vector2i(int(ev["x"]), int(ev["y"])) if is_edit else _get_ev_pos(ev, idx)
        var wf: Vector2 = rt_ev.get("walk_from", Vector2(epos)) if not is_edit else Vector2(epos)
        var ex := float(epos.x) if (is_edit or wp >= 1.0) else lerpf(wf.x, float(epos.x), wp)
        var ey := float(epos.y) if (is_edit or wp >= 1.0) else lerpf(wf.y, float(epos.y), wp)
        if ex < cam_x - 2.0 or ex > cam_x + float(cols) + 2.0 or ey < cam_y - 2.0 or ey > cam_y + float(rows) + 2.0:
            continue
        var rmeta := _get_ev_render_meta(ev, idx, pg)
        if is_edit:
            var edp := Vector2((ex - cam_x) * 24.0, (ey - cam_y) * 24.0)
            var sel := (edit_target_mode == "event" and idx == edit_event_idx)
            var box_w := float(int(rmeta["width_tiles"]) * 24 - 2)
            draw_rect(Rect2(edp + Vector2(1, 1), Vector2(box_w, 22)), Color.CYAN if sel else Color(1, 0.82, 0.25, 0.9), false, 2.0 if sel else 1.0)
        if pg.is_empty(): continue
        var stype := String(rmeta["stype"])
        var sfile := String(rmeta["sfile"])
        if stype != "none" and sfile != "":
            var item := {
                "y": ey, "x": ex, "kind": "ev",
                "stype": stype, "sfile": sfile,
                "facing": int(rt_ev.get("facing", pg.get("initial_facing", 2))),
                "frame": int(rt_ev.get("anim_frame", 1)),
            }
            if bool(pg.get("is_ghost", false)): ghosts.append(item)
            else: actors.append(item)

    if not is_edit and hero_visible and screen_mode != "battle" and not party.is_empty():
        if hero_flash_timer <= 0.0 or int(fx_clock * 15.0) % 2 == 1:
            var lead_id := int(party[0]["id"])
            var pfile := String(hero_gfx_override.get(lead_id, party[0]["sprite_file"]))
            var hitem := {
                "y": hy, "x": hx, "kind": "hero", "stype": "hero", "sfile": pfile,
                "facing": player_facing, "frame": anim_frame % 3,
            }
            if hero_ghost: ghosts.append(hitem)
            else: actors.append(hitem)

    actors.sort_custom(func(a, b):
        if a["y"] != b["y"]: return a["y"] < b["y"]
        return a["kind"] == "ev" and b["kind"] != "ev"
    )
    for it in actors:
        _draw_actor_item(it, cam_x, cam_y, 1.0)

    # 3) Overhead L2 tiles (layer2_above == 1) drawn OVER characters
    for my2 in range(sy0, sy1 + 1):
        var dy2 := (float(my2) - cam_y) * 24.0
        for mx2 in range(sx0, sx1 + 1):
            var above2 := (my2 < l2_above.size() and mx2 < l2_above[my2].size() and int(l2_above[my2][mx2]) == 1)
            if above2:
                var t2b := int(l2[my2][mx2])
                if t2b >= 0:
                    _draw_atlas_tile(gl2_atlas if t2b < 200 else atlas, t2b, Vector2((float(mx2) - cam_x) * 24.0, dy2), t2b < 200)

    # 4) Ghost actors drawn over overhead layer
    for g in ghosts:
        _draw_actor_item(g, cam_x, cam_y, 0.55)

    # 5) Effects, rain weather, tint, flash, map transition
    if not is_edit:
        var next_fx: Array = []
        for fx in active_effects:
            fx["t"] = float(fx.get("t", 0.0)) + get_process_delta_time()
            var prog := float(fx["t"]) / maxf(0.1, float(fx.get("dur", 0.8)))
            if prog <= 1.0:
                next_fx.append(fx)
                var epath := "effects/event_fx_%02d.png" % clampi(int(fx.get("sub", 0)), 0, 17)
                var etex := _get_tex(epath)
                if etex:
                    draw_texture_rect(etex, Rect2((hx - cam_x) * 24.0 - 12.0, (hy - cam_y) * 24.0 - 18.0, 48, 48), false, Color(1, 1, 1, 1.0 - prog * 0.5))
                else:
                    draw_arc(Vector2((hx - cam_x) * 24.0 + 12.0, (hy - cam_y) * 24.0 + 8.0), 8.0 + prog * 26.0, 0.0, TAU, 16, Color(0.55, 0.85, 1.0, 1.0 - prog), 1.5)
        active_effects = next_fx

        if weather_sub == 10:
            var tick := int(fx_clock * 35.0)
            for i in range(26):
                var rx := float(((i * 47 + tick * 7) % (view_w + 8)) - 4)
                var ry := float(((i * 31 + tick * 11) % (view_h + 8)) - 4)
                draw_line(Vector2(rx, ry), Vector2(rx - 4.0, ry + 9.0), Color(0.7, 0.84, 1.0, 0.45), 1.0)

        if screen_tint.r <= 0.005 and screen_tint.g <= 0.005 and screen_tint.b <= 0.005:
            draw_rect(Rect2(0, 0, view_w, view_h), Color.BLACK)
        elif is_equal_approx(screen_tint.r, screen_tint.g) and is_equal_approx(screen_tint.g, screen_tint.b) and screen_tint.r < 0.495:
            var dark_a := clampf(1.0 - screen_tint.r * 2.0, 0.0, 1.0)
            draw_rect(Rect2(0, 0, view_w, view_h), Color(0.0, 0.0, 0.0, dark_a))
        elif not is_equal_approx(screen_tint.r, 0.5) or not is_equal_approx(screen_tint.g, 0.5) or not is_equal_approx(screen_tint.b, 0.5):
            draw_rect(Rect2(0, 0, view_w, view_h), Color(screen_tint.r, screen_tint.g, screen_tint.b, 0.45))
        if flash_timer > 0.0:
            draw_rect(Rect2(0, 0, view_w, view_h), flash_color)
        if not transition_anim.is_empty():
            var tr_t := clampf(float(transition_anim.get("t", 0.0)) / maxf(0.01, float(transition_anim.get("dur", 0.25))), 0.0, 1.0)
            if tr_t < 1.0:
                var rem := 1.0 - tr_t
                var ttype := int(transition_anim.get("type", 0))
                if ttype == 1:
                    var slice_h := ceilf(float(view_h) / 8.0)
                    for s in range(8):
                        draw_rect(Rect2(0, float(s) * slice_h, float(view_w), ceilf(slice_h * rem)), Color.BLACK)
                elif ttype == 2 or ttype == 3:
                    var half_h := ceilf(float(view_h) * 0.5 * rem)
                    draw_rect(Rect2(0, 0, float(view_w), half_h), Color.BLACK)
                    draw_rect(Rect2(0, float(view_h) - half_h, float(view_w), half_h), Color.BLACK)
                else:
                    draw_rect(Rect2(0, 0, float(view_w), float(view_h)), Color(0.0, 0.0, 0.0, rem))

    return Vector2(cam_x, cam_y)

func _draw_actor_item(it: Dictionary, cam_x: float, cam_y: float, alpha: float) -> void:
    var stex := _get_tex("sprites/" + String(it["sfile"]))
    if stex == null: return
    var sx := (float(it["x"]) - cam_x) * 24.0
    var sy := (float(it["y"]) - cam_y) * 24.0
    var st := String(it["stype"])
    if st == "hero" or st == "builtin_char" or st == "custom_char":
        _draw_char(stex, int(it["frame"]), int(it["facing"]), Vector2(sx, sy - 8.0), Color(1, 1, 1, alpha))
    else:
        draw_texture(stex, Vector2(sx, sy - float(stex.get_height() - 24)), Color(1, 1, 1, alpha))

var _cur_draw_off: Vector2 = Vector2.ZERO
var _cur_draw_scale: Vector2 = Vector2.ONE

func _draw_nsk_warrior_title(f: Font, t_sec: float, show_hint: bool) -> void:
    var te: Dictionary = system_data.get("title_edit", {})
    var title_str := String(te.get("title_text", "- W A R R I O R -"))
    draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color.BLACK)

    # Fade in NSK title artwork (0..0.6s)
    var bg_alpha := clampf(t_sec / 0.6, 0.0, 1.0)
    var tt := _get_tex("backgrounds/background_00_custom_title.png")
    if tt:
        draw_texture_rect(tt, Rect2(12, 4, 288, 208), false, Color(1, 1, 1, bg_alpha))

    # Slide "- W A R R I O R -" horizontally from Left & Right across NSK (place=0 Center, effect=5 L/R)
    if bool(te.get("text_enabled", true)):
        var raw_slide := clampf((t_sec - 0.55) / 0.9, 0.0, 1.0)
        var ease := 1.0 - pow(1.0 - raw_slide, 3.0)
        var txt_alpha := clampf((t_sec - 0.45) / 0.25, 0.0, 1.0)
        var mid_idx := ceili(float(title_str.length()) / 2.0)
        var left_str := title_str.substr(0, mid_idx)
        var right_str := title_str.substr(mid_idx)
        var full_w := f.get_string_size(title_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
        var left_w := f.get_string_size(left_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
        var final_left_x := roundf(float(PLAY_W) * 0.5 - full_w * 0.5)
        var final_right_x := roundf(final_left_x + left_w)
        var left_x := roundf(lerpf(-left_w - 24.0, final_left_x, ease))
        var right_x := roundf(lerpf(float(PLAY_W) + 24.0, final_right_x, ease))
        var ty := 112.0
        for off in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, 2)]:
            draw_string(f, Vector2(left_x, ty) + off, left_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0, 0, 0, txt_alpha))
            draw_string(f, Vector2(right_x, ty) + off, right_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0, 0, 0, txt_alpha))
        var gold_col := Color(0.97, 0.82, 0.28, txt_alpha)
        draw_string(f, Vector2(left_x, ty), left_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, gold_col)
        draw_string(f, Vector2(right_x, ty), right_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, gold_col)

    if show_hint:
        var hint_alpha := clampf((t_sec - 0.95) / 0.4, 0.0, 1.0)
        draw_rect(Rect2(0, 184, PLAY_W, 32), Color(0, 0, 0, 0.72 * hint_alpha))
        draw_string(f, Vector2(0, 195), "KEEN FINE Edition • molasses prod.", HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 9, Color(0.91, 0.93, 0.96, hint_alpha))
        draw_string(f, Vector2(0, 209), "[ Press ENTER / Tap Start • F5 = Editor ]", HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 9, Color(0.33, 0.78, 0.94, hint_alpha))

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.05, 0.06, 0.08, 1.0))

    if editor_mode:
        var view_off_ed := Vector2(16, 52)
        _cur_draw_off = view_off_ed
        _cur_draw_scale = Vector2.ONE
        draw_set_transform(_cur_draw_off, 0.0, _cur_draw_scale)
        if not current_map.is_empty():
            var ecam := _draw_map_viewport(VIEW_COLS, VIEW_ROWS, VIEW_W, VIEW_H, true)
            var f_ed := ThemeDB.fallback_font
            draw_string(f_ed, Vector2(8, VIEW_H + 22), "Map #%d %s (%dx%d) • Camera (%d,%d) • Arrows/WASD = Pan • Click = Tool" % [current_map_id, String(current_map.get("name", "")), int(current_map["width"]), int(current_map["height"]), int(ecam.x), int(ecam.y)], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.7, 0.85, 1.0))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        return

    # --- PLAY MODE (312x216 PS1 VIEWPORT SCALED 2X AT (16, 56)) ---
    var shake_off := Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0)) if shake_timer > 0.0 else Vector2.ZERO
    var view_off := Vector2(16, 56) + shake_off
    _cur_draw_off = view_off
    _cur_draw_scale = Vector2(2.0, 2.0)
    draw_set_transform(_cur_draw_off, 0.0, _cur_draw_scale)
    draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color.BLACK)
    var f := ThemeDB.fallback_font

    if screen_mode == "title":
        _draw_nsk_warrior_title(f, title_anim_time, true)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        return

    if screen_mode == "credits":
        draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color(0.02, 0.02, 0.04, 1))
        var clines := ["- W A R R I O R -", "KEEN FINE EDITION", "", "A molasses prod. Game", "", "Concept: Colby Shenkle", "Events: James Coburn", "Special Thanks: Matt Olsen", "", "[Enter / Tap -> Title]"]
        for i in range(clines.size()):
            var ly := credits_scroll_y + float(i) * 18.0
            if ly > -10.0 and ly < 224.0:
                var col := Color.GOLD if i == 0 else (Color.CYAN if i == clines.size() - 1 else Color.WHITE)
                draw_string(f, Vector2(64, ly), clines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        return

    if screen_mode == "gameover":
        draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color(0.09, 0.02, 0.03, 1))
        draw_string(f, Vector2(102, 98), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.88, 0.32, 0.32))
        draw_string(f, Vector2(72, 130), "[ Press ENTER for Title ]", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        return

    var cam_info := Vector2.ZERO
    if not current_map.is_empty():
        cam_info = _draw_map_viewport(PLAY_COLS, PLAY_ROWS, PLAY_W, PLAY_H, false)

    if screen_mode == "battle" and not battle_state.is_empty():
        draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color(0, 0, 0, 0.62))
        var enemies: Array = battle_state.get("enemies", [])
        var alive: Array = []
        for e in enemies:
            if int(e["hp"]) > 0: alive.append(e)
        var draw_list := alive if not alive.is_empty() else [enemies[0]]
        var slot_w := float(PLAY_W) / float(maxi(1, draw_list.size()))
        var centers: Dictionary = {}
        for i in range(draw_list.size()):
            var en: Dictionary = draw_list[i]
            var cx := slot_w * float(i) + slot_w * 0.5
            var cy := 62.0
            centers[enemies.find(en)] = Vector2(cx, cy)
            var mt := _get_tex("monsters/" + String(en["mon"]["sprite_file"]))
            if mt:
                var sc := minf(1.0, minf((slot_w - 14.0) / maxf(1.0, mt.get_width()), 98.0 / maxf(1.0, mt.get_height())))
                var mw := mt.get_width() * sc
                var mh := mt.get_height() * sc
                var hitting := float(en.get("hit_until", 0.0)) > fx_clock
                var jitter := (-4.0 if int(fx_clock * 22.0) % 2 == 0 else 4.0) if hitting else 0.0
                if not (hitting and int(fx_clock * 25.0) % 2 == 1):
                    draw_texture_rect(mt, Rect2(cx - mw * 0.5 + jitter, cy - mh * 0.5, mw, mh), false)

        var next_bfx: Array = []
        for fx in battle_state.get("fx", []):
            var bt := (fx_clock - float(fx["start"])) / maxf(0.1, float(fx["dur"]))
            if bt >= 0.0 and bt <= 1.0:
                next_bfx.append(fx)
                var pos: Vector2 = centers.get(int(fx["tgt_idx"]), Vector2(156, 66))
                var sname := "effects/battle_slashes.png" if String(fx["kind"]) == "slash" else "effects/magic_patterns.png"
                var stex := _get_tex(sname)
                if stex:
                    var cols_s := maxi(1, int(stex.get_width()) / 32)
                    var cell_s := int(fx["cell"]) % maxi(1, cols_s * (int(stex.get_height()) / 32))
                    draw_texture_rect_region(stex, Rect2(pos.x - 20.0, pos.y - 20.0, 40, 40), Rect2((cell_s % cols_s) * 32, (cell_s / cols_s) * 32, 32, 32))
                if int(fx["dmg"]) > 0:
                    draw_string(f, Vector2(pos.x - 9.0, pos.y - 16.0 - bt * 14.0), str(int(fx["dmg"])), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.94, 0.78, 0.33))
        battle_state["fx"] = next_bfx

        _draw_ps1_box(4, 130, 304, 82)
        var lead_en: Dictionary = draw_list[0]
        draw_string(f, Vector2(10, 144), "%s (%d/%d)" % [String(lead_en["mon"]["name"]), int(lead_en["hp"]), int(lead_en["maxHp"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
        if not party.is_empty():
            draw_string(f, Vector2(166, 144), "%s HP:%d/%d MP:%d" % [String(party[0]["name"]), int(party[0]["hp"]), int(party[0]["maxHp"]), int(party[0]["mp"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.62, 0.91, 0.78))
        var logs: Array = battle_state.get("log", [])
        for li in range(mini(2, logs.size())):
            draw_string(f, Vector2(10, 159 + li * 12), String(logs[li]).substr(0, 46), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)

        var subm := String(battle_state.get("sub_menu", ""))
        var bvic := bool(battle_state.get("victory", false))
        if subm == "moves" and not bvic:
            _draw_ps1_box(16, 106, 280, 102, true)
            var hmp := int(party[0]["mp"]) if not party.is_empty() else 0
            draw_string(f, Vector2(24, 121), "%s (MP:%d)" % [_term("moves", "Moves").to_upper(), hmp], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
            draw_string(f, Vector2(226, 121), "[Back (Esc)]", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
            var mgs: Array = party[0].get("magics", []) if not party.is_empty() else []
            if mgs.is_empty():
                draw_string(f, Vector2(26, 146), "(No %s learned yet)" % _term("moves", "Moves"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.60, 0.64, 0.72))
            else:
                var sc_m := int(battle_state.get("sub_cursor", 0))
                var start_m := maxi(0, mini(mgs.size() - 5, sc_m - 2))
                for vi in range(mini(5, mgs.size() - start_m)):
                    var idx_m := start_m + vi
                    var mid_m := int(mgs[idx_m])
                    var mg := _get_magic_dict(mid_m)
                    var ry_m := 136.0 + float(vi) * 14.0
                    var can_cast := not mg.is_empty() and hmp >= int(mg["mp_cost"])
                    if idx_m == sc_m:
                        draw_rect(Rect2(24, ry_m - 10, 264, 13), Color(0.33, 0.78, 0.94, 0.25))
                    var col_m := Color(0.94, 0.78, 0.33) if idx_m == sc_m else (Color.WHITE if can_cast else Color(0.47, 0.51, 0.60))
                    draw_string(f, Vector2(26, ry_m), "%s %s" % [("▶" if idx_m == sc_m else " "), String(mg.get("name", "#%d" % mid_m)).substr(0, 22)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_m)
                    draw_string(f, Vector2(244, ry_m), "MP %d" % int(mg.get("mp_cost", 0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_m)
        elif subm == "stuff" and not bvic:
            _draw_ps1_box(16, 106, 280, 102, true)
            draw_string(f, Vector2(24, 121), "%s (Use Item)" % _term("stuff", "Stuff").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
            draw_string(f, Vector2(226, 121), "[Back (Esc)]", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
            var u_ids := _get_usable_inventory_ids()
            if u_ids.is_empty():
                draw_string(f, Vector2(26, 146), "(No usable %s)" % _term("stuff", "Stuff"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.60, 0.64, 0.72))
            else:
                var sc_u := int(battle_state.get("sub_cursor", 0))
                var start_u := maxi(0, mini(u_ids.size() - 5, sc_u - 2))
                for vi in range(mini(5, u_ids.size() - start_u)):
                    var idx_u := start_u + vi
                    var iid_u := int(u_ids[idx_u])
                    var it_u := _get_item_dict(iid_u)
                    var ry_u := 136.0 + float(vi) * 14.0
                    if idx_u == sc_u:
                        draw_rect(Rect2(24, ry_u - 10, 264, 13), Color(0.33, 0.78, 0.94, 0.25))
                    var col_u := Color(0.94, 0.78, 0.33) if idx_u == sc_u else Color.WHITE
                    draw_string(f, Vector2(26, ry_u), "%s %s" % [("▶" if idx_u == sc_u else " "), String(it_u.get("name", "#%d" % iid_u)).substr(0, 22)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_u)
                    draw_string(f, Vector2(252, ry_u), "x%d" % int(inventory.get(iid_u, 0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_u)
        else:
            var bbtns := [["Continue (Space)", "done"]] if bvic else [
                ["1.%s" % _term("attack", "Attack").substr(0, 6), "attack"],
                ["2.%s" % _term("moves", "Moves").substr(0, 6), "moves_menu"],
                ["3.%s" % _term("juke", "Juke").substr(0, 6), "juke"],
                ["4.%s" % _term("stuff", "Stuff").substr(0, 6), "stuff_menu"],
                ["5.Flee", "flee"]
            ]
            var bwidth := 286.0 if bvic else 57.0
            for bi in range(bbtns.size()):
                var bx := 12.0 if bvic else (8.0 + float(bi) * 59.0)
                var sel := not bvic and int(battle_state.get("cmd_cursor", 0)) == bi
                draw_rect(Rect2(bx, 186, bwidth, 18), Color(0.20, 0.33, 0.55) if sel else Color(0.11, 0.16, 0.26))
                draw_rect(Rect2(bx, 186, bwidth, 18), Color(0.94, 0.78, 0.33) if sel else Color(0.50, 0.58, 0.77), false, 1.0)
                draw_string(f, Vector2(bx + 4, 198), String(bbtns[bi][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
    elif screen_mode == "menu":
        _draw_menu_overlay(f)
    elif screen_mode == "shop":
        _draw_ps1_box(14, 14, 284, 188, true)
        draw_string(f, Vector2(24, 30), "SHOP (%s: %d) Up/Down+Enter, Esc" % [_term("currency", "Change"), gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
        var ids: Array = shop_state.get("item_ids", [])
        for i in range(mini(7, ids.size())):
            var iid := int(ids[i])
            var it := _get_item_dict(iid)
            var ry := 44.0 + float(i) * 20.0
            var sel := i == int(shop_state.get("cursor", 0))
            draw_rect(Rect2(24, ry, 264, 17), Color(0.20, 0.33, 0.55) if sel else Color(0.11, 0.16, 0.26))
            draw_string(f, Vector2(28, ry + 12), "%s%s — %d" % [("▶ " if sel else "  "), String(it.get("name", "#%d" % iid)).substr(0, 22), int(it.get("price", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.GOLD if sel else Color.WHITE)
    elif screen_mode == "save":
        _draw_ps1_box(26, 48, 260, 114, true)
        draw_string(f, Vector2(44, 74), "SAVE PROGRESS?", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.94, 0.78, 0.33))
        draw_string(f, Vector2(44, 98), "Map %d (%d,%d) • %s: %d" % [current_map_id, player_pos.x, player_pos.y, _term("currency", "Change"), gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
        draw_string(f, Vector2(44, 128), "[Enter = Save, Esc = Cancel]", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.CYAN)
    elif not dialogue_queue.is_empty():
        _draw_dialogue_overlay(f, cam_info)

    # Reset transform & draw Right Status HUD (x=656..1260)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    var hud_pos := Vector2(656, 56)
    draw_rect(Rect2(hud_pos, Vector2(604, 432)), Color(0.08, 0.10, 0.15, 0.94))
    draw_rect(Rect2(hud_pos, Vector2(604, 432)), Color(0.24, 0.29, 0.40, 1.0), false, 1.5)
    if not current_map.is_empty():
        draw_string(f, hud_pos + Vector2(14, 24), "MAP #%02d: %s   Pos (%d, %d)   %s: %d" % [current_map_id, String(current_map.get("name", "")), player_pos.x, player_pos.y, _term("currency", "Change"), gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
    var py := 54
    for p in party:
        draw_string(f, hud_pos + Vector2(14, py), "%s (%s) Lv.%d   %s %d/%d   %s %d/%d   ATK %d DEF %d" % [String(p["name"]), String(p["class_name"]), int(p["level"]), _term("hp", "HP"), int(p["hp"]), int(p["maxHp"]), _term("mp", "MP"), int(p["mp"]), int(p["maxMp"]), _get_hero_atk(p), _get_hero_def(p)], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
        py += 20
    var inv_items: Array[String] = []
    for k in _get_positive_inventory():
        var it2 := _get_item_dict(int(k))
        inv_items.append("%s x%d" % [String(it2.get("name", "#%d" % int(k))), int(inventory[k])])
    draw_string(f, hud_pos + Vector2(14, 160), "%s: %s" % [_term("stuff", "Stuff"), (", ".join(inv_items.slice(0, 6)) if not inv_items.is_empty() else "Empty")], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.85, 0.98))
    var active_sw: Array[String] = []
    for sk in switches.keys():
        if bool(switches[sk]): active_sw.append(str(sk))
    draw_string(f, hud_pos + Vector2(14, 186), "Switches: %s" % (", ".join(active_sw.slice(0, 14)) if not active_sw.is_empty() else "None"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.88, 0.72))
    draw_string(f, hud_pos + Vector2(14, 224), "Arrows/WASD = Move | Enter/Space = Action | M = Menu | Esc = Back | F5 = Editor", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.65, 0.72, 0.84))

func _draw_menu_overlay(f: Font) -> void:
    draw_rect(Rect2(0, 0, PLAY_W, PLAY_H), Color(0, 0, 0, 0.52))
    _draw_ps1_box(6, 6, 300, 204)
    draw_line(Vector2(78, 10), Vector2(78, 206), Color(0.38, 0.43, 0.54), 1.0)
    var tab := String(menu_state.get("tab", "main"))
    var tabs := [
        ["stuff", _term("stuff", "Stuff")],
        ["moves", _term("moves", "Moves")],
        ["equip", _term("equip", "Equip")],
        ["status", "Status"],
        ["system", "System"]
    ]
    for i in range(tabs.size()):
        var ty := 14.0 + float(i) * 24.0
        var active := (tab == tabs[i][0]) or (tab == "main" and int(menu_state.get("main_cursor", 0)) == i)
        if active:
            draw_rect(Rect2(10, ty, 64, 19), Color(0.33, 0.78, 0.94, 0.22))
        var col := Color(0.94, 0.78, 0.33) if tab == tabs[i][0] else (Color(0.33, 0.78, 0.94) if active else Color.WHITE)
        draw_string(f, Vector2(12, ty + 13), "%s %s" % [("▶" if active else " "), String(tabs[i][1]).substr(0, 7)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col)
    draw_string(f, Vector2(12, 182), "%s:" % _term("currency", "Change"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
    draw_string(f, Vector2(12, 194), str(gold), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
    var rx := 84.0
    if tab == "main":
        draw_string(f, Vector2(rx, 20), "NSK PARTY (Esc/M Close)", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        for i in range(mini(4, party.size())):
            var p: Dictionary = party[i]
            var py := 30.0 + float(i) * 42.0
            var ptex := _get_tex("sprites/" + String(hero_gfx_override.get(int(p["id"]), p["sprite_file"])))
            if ptex: _draw_char(ptex, 1, 2, Vector2(rx, py))
            draw_string(f, Vector2(rx + 28, py + 11), "%s %s.%d  %s" % [String(p["name"]), _term("level", "Lv").substr(0, 2), int(p["level"]), String(p["class_name"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33))
            draw_string(f, Vector2(rx + 28, py + 25), "%s %d/%d  %s %d/%d" % [_term("hp", "HP"), int(p["hp"]), int(p["maxHp"]), _term("mp", "MP"), int(p["mp"]), int(p["maxMp"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
    elif tab == "stuff":
        draw_string(f, Vector2(rx, 20), "%s (Enter Use)" % _term("stuff", "Stuff").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        var ids := _get_positive_inventory()
        if ids.is_empty():
            draw_string(f, Vector2(rx, 40), "(Empty)", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.6, 0.64, 0.72))
        else:
            var sc := int(menu_state.get("sub_cursor", 0))
            var start_s := maxi(0, mini(ids.size() - 8, sc - 4))
            for vi in range(mini(8, ids.size() - start_s)):
                var i := start_s + vi
                var iid := int(ids[i])
                var it := _get_item_dict(iid)
                var ry := 34.0 + float(vi) * 18.0
                if i == sc:
                    draw_rect(Rect2(rx, ry - 10, 214, 15), Color(0.94, 0.78, 0.33, 0.2))
                draw_string(f, Vector2(rx, ry), "%s %s" % [("▶" if i == sc else " "), String(it.get("name", "#%d" % iid)).substr(0, 18)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33) if i == sc else Color.WHITE)
                draw_string(f, Vector2(268, ry), "x%d" % int(inventory[iid]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33) if i == sc else Color.WHITE)
    elif tab == "moves":
        var h: Dictionary = party[clampi(int(menu_state.get("hero_idx", 0)), 0, maxi(0, party.size() - 1))] if not party.is_empty() else {}
        draw_string(f, Vector2(rx, 20), "%s: < %s >" % [_term("moves", "Moves").to_upper(), String(h.get("name", "Hero"))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        var mgs: Array = h.get("magics", [])
        if mgs.is_empty():
            draw_string(f, Vector2(rx, 40), "(No %s learned yet)" % _term("moves", "Moves"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.6, 0.64, 0.72))
        else:
            var sc2 := int(menu_state.get("sub_cursor", 0))
            var start_m := maxi(0, mini(mgs.size() - 8, sc2 - 4))
            for vi in range(mini(8, mgs.size() - start_m)):
                var i := start_m + vi
                var mid_m := int(mgs[i])
                var mg := _get_magic_dict(mid_m)
                var ry_m := 36.0 + float(vi) * 18.0
                if i == sc2:
                    draw_rect(Rect2(rx, ry_m - 10, 214, 15), Color(0.94, 0.78, 0.33, 0.2))
                var col_m := Color(0.94, 0.78, 0.33) if i == sc2 else Color.WHITE
                draw_string(f, Vector2(rx, ry_m), "%s %s" % [("▶" if i == sc2 else " "), String(mg.get("name", "#%d" % mid_m)).substr(0, 18)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_m)
                draw_string(f, Vector2(258, ry_m), "%s %d" % [_term("mp", "MP"), int(mg.get("mp_cost", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_m)
    elif tab == "equip":
        var h2: Dictionary = party[clampi(int(menu_state.get("hero_idx", 0)), 0, maxi(0, party.size() - 1))] if not party.is_empty() else {}
        draw_string(f, Vector2(rx, 20), "%s: < %s >" % [_term("equip", "Equip").to_upper(), String(h2.get("name", "Hero"))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        var slots := [["head", "HD"], ["body", "BD"], ["rhand", "RH"], ["lhand", "LH"], ["acc1", "A1"], ["acc2", "A2"]]
        for i in range(slots.size()):
            var eq_id := int(h2.get("equip", {}).get(slots[i][0], 0))
            var eq_it := _get_item_dict(eq_id) if eq_id > 0 else {}
            var sx := rx if (i % 2 == 0) else (rx + 108.0)
            var sy := 34.0 + float(i / 2) * 13.0
            draw_string(f, Vector2(sx, sy), "%s:%s" % [slots[i][1], String(eq_it.get("name", _term("none", "None"))).substr(0, 10)], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.65, 0.70, 0.78))
        var gids := _get_equip_gear_ids()
        if gids.is_empty():
            draw_string(f, Vector2(rx, 92), "(No gear in %s)" % _term("stuff", "Stuff"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.6, 0.64, 0.72))
        else:
            var sc3 := int(menu_state.get("sub_cursor", 0))
            var start_e := maxi(0, mini(gids.size() - 5, sc3 - 2))
            for vj in range(mini(5, gids.size() - start_e)):
                var j := start_e + vj
                var git := _get_item_dict(int(gids[j]))
                var allowed := _can_hero_equip(h2, git)
                var ry_e := 88.0 + float(vj) * 17.0
                if j == sc3:
                    draw_rect(Rect2(rx, ry_e - 10, 214, 14), Color(0.94, 0.78, 0.33, 0.2))
                var col_e := Color(0.94, 0.78, 0.33) if j == sc3 else (Color.WHITE if allowed else Color(0.45, 0.48, 0.57))
                draw_string(f, Vector2(rx, ry_e), "%s %s%s" % [("▶" if j == sc3 else " "), String(git.get("name", "")).substr(0, 18), ("" if allowed else " (X)")], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col_e)
    elif tab == "status":
        var h3: Dictionary = party[clampi(int(menu_state.get("hero_idx", 0)), 0, maxi(0, party.size() - 1))] if not party.is_empty() else {}
        draw_string(f, Vector2(rx, 20), "STATUS: < %s >" % String(h3.get("name", "Hero")), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        if not h3.is_empty():
            var slines := [
                "%s  %s.%d  EXP:%d" % [String(h3["class_name"]), _term("level", "Lv").substr(0, 2), int(h3["level"]), int(h3["exp"])],
                "%s: %d/%d  %s: %d/%d" % [_term("hp", "HP"), int(h3["hp"]), int(h3["maxHp"]), _term("mp", "MP"), int(h3["mp"]), int(h3["maxMp"])],
                "%s: %d  %s: %d" % [_term("attack", "ATK"), _get_hero_atk(h3), _term("def", "DEF"), _get_hero_def(h3)],
                "%s:%d %s:%d %s:%d" % [_term("str", "STR"), int(h3["str"]), _term("def", "DEF"), int(h3["def"]), _term("sta", "STA"), int(h3.get("sta", 10))],
                "%s:%d %s:%d %s:%d" % [_term("int", "INT"), int(h3.get("int", 10)), _term("agi", "AGI"), int(h3["agi"]), _term("mojo", "Mojo"), int(h3.get("mojo", 10))],
            ]
            for i in range(slines.size()):
                draw_string(f, Vector2(rx, 40.0 + float(i) * 18.0), slines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
    elif tab == "system":
        draw_string(f, Vector2(rx, 20), "SYSTEM", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.33, 0.78, 0.94))
        var sopts := ["Save Progress", "Load Save", "Audio: %s" % ("ON" if audio_enabled else "OFF"), "Encounters: %s" % ("ON" if encounters_enabled else "OFF")]
        var sc4 := int(menu_state.get("sub_cursor", 0))
        for i in range(sopts.size()):
            draw_string(f, Vector2(rx, 42.0 + float(i) * 22.0), "%s %s" % [("▶" if i == sc4 else " "), sopts[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.94, 0.78, 0.33) if i == sc4 else Color.WHITE)
    var msg := String(menu_state.get("msg", ""))
    if msg != "":
        draw_string(f, Vector2(rx, 198), msg.substr(0, 34), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.62, 0.91, 0.78))

func _draw_dialogue_overlay(f: Font, cam_info: Vector2) -> void:
    var cur: Dictionary = dialogue_queue[0]
    if bool(cur.get("is_title_card", false)):
        _draw_nsk_warrior_title(f, float(cur.get("anim_time", 0.0)), false)
        _draw_more_arrow(294, 202)
        return
    if cur.has("choices"):
        var chs: Array = cur["choices"]
        var bh := 24.0 + float(chs.size()) * 16.0
        var by := maxf(8.0, 210.0 - bh)
        _draw_ps1_box(18, by, 276, bh)
        for i in range(chs.size()):
            var col := Color(0.94, 0.78, 0.33) if i == choice_cursor else Color.WHITE
            draw_string(f, Vector2(28, by + 18.0 + float(i) * 16.0), "%s %d. %s" % [("▶" if i == choice_cursor else " "), i + 1, String(chs[i]).substr(0, 34)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col)
        return
    var style := int(cur.get("style", 0))
    var lines: Array = cur.get("lines", String(cur.get("text", "")).split("\n"))
    if style == 3:
        cur["scroll_offset"] = float(cur.get("scroll_offset", float(PLAY_H))) - get_process_delta_time() * 24.0
        var so := float(cur["scroll_offset"])
        for i in range(lines.size()):
            var ly := so + float(i) * 16.0
            if ly > -10.0 and ly < 226.0:
                draw_string(f, Vector2(0, ly), String(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 9, Color.WHITE)
        if so + float(lines.size()) * 16.0 < 10.0:
            _advance_dialogue(0)
        return
    var visible_lines := lines.slice(0, 4)
    if style == 1 or style == 2:
        var ev_ref: Dictionary = cur.get("event", {})
        var sx := float(ev_ref.get("x", player_pos.x)) if (style == 2 and not ev_ref.is_empty()) else float(player_pos.x)
        var sy := float(ev_ref.get("y", player_pos.y)) if (style == 2 and not ev_ref.is_empty()) else float(player_pos.y)
        var px := (sx - cam_info.x) * 24.0 + 12.0
        var py := (sy - cam_info.y) * 24.0
        var bw := clampf(200.0, 120.0, 284.0)
        var bbh := 16.0 + float(visible_lines.size()) * 13.0
        var bbx := clampf(px - bw * 0.5, 6.0, float(PLAY_W) - bw - 6.0)
        var bby := minf(float(PLAY_H) - bbh - 6.0, py + 26.0) if (py - bbh - 14.0 < 6.0) else maxf(6.0, py - bbh - 14.0)
        _draw_ps1_box(bbx, bby, bw, bbh)
        for i in range(visible_lines.size()):
            draw_string(f, Vector2(bbx + 10.0, bby + 16.0 + float(i) * 13.0), String(visible_lines[i]).substr(0, 42), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
        _draw_more_arrow(bbx + bw - 10.0, bby + bbh - 8.0)
        return
    if style == 4:
        # Message 2: Borderless, centered horizontally & vertically, fades in & out over dark banner (~33% viewport height)
        var shown_t := float(cur.get("shown_time", 0.0))
        var fade_in := clampf(shown_t / 0.28, 0.0, 1.0)
        var fade_out := clampf(1.0 - float(cur.get("close_time", 0.0)) / 0.24, 0.0, 1.0) if bool(cur.get("closing", false)) else 1.0
        var alpha := fade_in * fade_out
        var line_h := 15.0
        var start_y := roundf((float(PLAY_H) - float(visible_lines.size()) * line_h) * 0.5 + 11.0)
        var banner_h := maxf(roundf(float(PLAY_H) / 3.0), float(visible_lines.size()) * line_h + 16.0)
        var banner_y := roundf((float(PLAY_H) - banner_h) * 0.5)
        draw_rect(Rect2(0.0, banner_y, float(PLAY_W), banner_h), Color(0.0, 0.0, 0.0, 0.72 * alpha))
        for i in range(visible_lines.size()):
            var txt := String(visible_lines[i]).strip_edges().substr(0, 44)
            var ly := start_y + float(i) * line_h
            draw_string(f, Vector2(1.0, ly + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 10, Color(0, 0, 0, alpha))
            draw_string(f, Vector2(-1.0, ly + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 10, Color(0, 0, 0, alpha))
            draw_string(f, Vector2(0.0, ly), txt, HORIZONTAL_ALIGNMENT_CENTER, float(PLAY_W), 10, Color(0.96, 0.96, 1.0, alpha))
        return
    _draw_ps1_box(6, 136, 300, 74)
    for i in range(visible_lines.size()):
        draw_string(f, Vector2(16, 154.0 + float(i) * 14.0), String(visible_lines[i]).substr(0, 46), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
    _draw_more_arrow(156, 203)

func _draw_atlas_tile(tex: Texture2D, tid: int, pos: Vector2, is_gl2: bool = false) -> void:
    if tex == null or tid < 0: return
    var sx := (tid % 10) * 24
    var sy := (tid / 10) * 24
    if is_gl2 and tid < global_l2_coords.size():
        var cr: Array = global_l2_coords[tid]
        if cr.size() >= 2:
            sx = int(cr[0]) * 24
            sy = int(cr[1]) * 24
    if sy + 24 <= int(tex.get_height()):
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 24)), Rect2(sx, sy, 24, 24))

func _draw_char(tex: Texture2D, fcol: int, facing: int, pos: Vector2, mod: Color = Color.WHITE) -> void:
    var sx := (fcol % 3) * 24
    if facing == 1:
        draw_set_transform(_cur_draw_off + (pos + Vector2(24, 0)) * _cur_draw_scale, 0.0, Vector2(-_cur_draw_scale.x, _cur_draw_scale.y))
        draw_texture_rect_region(tex, Rect2(Vector2.ZERO, Vector2(24, 32)), Rect2(sx, 32, 24, 32), mod)
        draw_set_transform(_cur_draw_off, 0.0, _cur_draw_scale)
    else:
        var sy := 64 if facing == 0 else (32 if facing == 3 else 0)
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 32)), Rect2(sx, sy, 24, 32), mod)

# ==============================================================================
# VISUAL EDITOR UI & HANDLERS (TILE PICKER, MAP PAINTER, EVENT & INTRO EDITOR)
# ==============================================================================
var btn_menu_open: Button
var btn_audio_toggle: Button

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

    btn_menu_open = Button.new()
    btn_menu_open.text = "Menu (M)"
    btn_menu_open.pressed.connect(_toggle_game_menu)
    hbox.add_child(btn_menu_open)

    btn_audio_toggle = Button.new()
    btn_audio_toggle.text = "Audio: ON"
    btn_audio_toggle.pressed.connect(func():
        audio_enabled = not audio_enabled
        btn_audio_toggle.text = "Audio: ON" if audio_enabled else "Audio: OFF"
        if not audio_enabled and bgm_player: bgm_player.stop()
        elif audio_enabled and current_bgm_id > 0:
            var bid := current_bgm_id
            current_bgm_id = 0
            _play_bgm(bid)
    )
    hbox.add_child(btn_audio_toggle)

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
    opt_trig.add_item("Do Not Start (0x78)", 0x78)
    opt_trig.add_item("Touch (0x79)", 0x79)
    opt_trig.add_item("Check (0x7A)", 0x7A)
    opt_trig.add_item("Use Item (0x7C)", 0x7C)
    row_props.add_child(opt_trig)
    chk_fixed_facing = CheckBox.new()
    chk_fixed_facing.text = "Fixed Face"
    row_props.add_child(chk_fixed_facing)
    var btn_apply_props := Button.new(); btn_apply_props.text = "Apply"; btn_apply_props.pressed.connect(_apply_page_props); row_props.add_child(btn_apply_props)

    var lbl_c := Label.new(); lbl_c.text = "Conditions:"; ev_box.add_child(lbl_c)
    cond_list = ItemList.new(); cond_list.custom_minimum_size = Vector2(0, 68); ev_box.add_child(cond_list)
    var row_cbtn := HBoxContainer.new(); ev_box.add_child(row_cbtn)
    opt_cond_type = OptionButton.new()
    for ct in ["switch_on", "switch_off", "has_item", "not_has_item", "hero_in_party", "hero_not_in_party", "gold_gte", "gold_lt", "party_size_eq"]:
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
    for opname in [
        "MESSAGE", "DISPLAY_TITLE", "CHOICE_YES_NO", "CHOICE", "CHOICE_KEY",
        "RAND_BRANCH_2", "RAND_BRANCH_3", "SET_SWITCH", "CLEAR_SWITCH", "TELEPORT",
        "CALL_EVENT", "EXIT_EVENT", "GIVE_ITEM", "TAKE_ITEM", "CHANGE_GOLD", "GIVE_EXP",
        "LEARN_MAGIC", "CHANGE_STAT", "CHANGE_CLASS", "REMOVE_EQUIP",
        "SHOW_HERO", "HIDE_HERO", "TOGGLE_HERO", "SHOW_PORTRAIT", "SET_HERO_FACING",
        "STEP_HERO", "MOVE_PARTY_TO", "SHIFT_CAMERA", "RESET_CAMERA", "SET_EVENT_DIR", "TURN_LEFT", "TURN_RIGHT",
        "HIDE_EVENT", "SHOW_EVENT", "FLASH_EVENT", "MOVE_SELF", "MOVE_EVENT_TO",
        "SET_SCREEN_TINT", "FADE_SCREEN_TINT", "FADE_OUT", "RESTORE_SCREEN",
        "SCREEN_EFFECT", "SCREEN_SHAKE", "SCREEN_FLASH", "WAIT",
        "BATTLE", "BOSS_BATTLE", "SHOP", "EQUIP_SHOP",
        "PLAY_BGM", "PLAY_SFX", "PLAY_CREDITS", "OPEN_SAVE_MENU", "GAME_OVER",
        "END_BRANCH", "ELSE_BRANCH"
    ]:
        opt_cmd_op.add_item(opname)
    row_ce.add_child(opt_cmd_op)
    spin_arg1 = SpinBox.new(); spin_arg1.min_value = -9999; spin_arg1.max_value = 9999; spin_arg1.prefix = "A1:"; row_ce.add_child(spin_arg1)
    spin_arg2 = SpinBox.new(); spin_arg2.min_value = -9999; spin_arg2.max_value = 9999; spin_arg2.prefix = "A2:"; row_ce.add_child(spin_arg2)
    spin_arg3 = SpinBox.new(); spin_arg3.min_value = -9999; spin_arg3.max_value = 9999; spin_arg3.prefix = "A3:"; row_ce.add_child(spin_arg3)

    txt_cmd_msg = TextEdit.new(); txt_cmd_msg.custom_minimum_size = Vector2(0, 62); ev_box.add_child(txt_cmd_msg)

func _sync_editor_ui_visibility() -> void:
    btn_mode_toggle.text = "Play Mode (F5)" if editor_mode else "Edit Mode (F5)"
    btn_menu_open.visible = not editor_mode
    btn_audio_toggle.visible = not editor_mode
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
            var tid := _gl2_tid_at(c, r) if is_gl2 else (r * 10 + c)
            if tid < 0 or (is_gl2 and tid >= pm.size()): continue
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
        var tid := _gl2_tid_at(col, row) if is_gl2 else (row * 10 + col)
        if tid < 0: return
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
            var ex_i := int(evs[i]["x"])
            var ey_i := int(evs[i]["y"])
            var pg_i := _get_active_page(evs[i])
            if pg_i.is_empty() and not evs[i].get("pages", []).is_empty():
                pg_i = evs[i]["pages"][evs[i]["pages"].size() - 1]
            var w_i := int(_get_ev_render_meta(evs[i], i, pg_i)["width_tiles"])
            if (ex_i == tx or (w_i > 1 and ex_i + 1 == tx)) and ey_i == ty:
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
        "move_byte": 0, "fixed_facing": false, "trigger_byte": 0x7A, "extra_byte": 0, "cond_header": 0, "conditions": [],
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
        "pages": [{"page_index": 0, "gfx_byte": 0x81, "sprite_type": "builtin_char", "sprite_id": 1, "sprite_file": "char_builtin_01.png", "move_byte": 0, "fixed_facing": false, "trigger_byte": 0x7A, "extra_byte": 0, "cond_header": 0, "conditions": [], "commands": [], "dialogues": [], "bytecode_hex": ""}]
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
    var tb := int(pg.get("trigger_byte", 0x78)) & 7
    opt_trig.select(1 if tb == 1 else (2 if tb == 2 else (3 if (tb == 3 or tb == 4) else 0)))
    if chk_fixed_facing:
        chk_fixed_facing.button_pressed = bool(pg.get("fixed_facing", false))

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
    var ff := chk_fixed_facing.button_pressed if chk_fixed_facing else false
    pg["fixed_facing"] = ff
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
    if op == "CHANGE_STAT":
        txt_cmd_msg.text = String(cm.get("stat", "str"))
        spin_arg1.value = int(cm.get("hero_id", 1))
        spin_arg2.value = int(cm.get("amount", 0))
        spin_arg3.value = 0
        return
    txt_cmd_msg.text = String(cm.get("text", ""))
    spin_arg1.value = int(cm.get("switch_id", cm.get("map_id", cm.get("event_id", cm.get("item_id", cm.get("hero_id", cm.get("amount", cm.get("frames", cm.get("bgm_id", cm.get("sfx_id", cm.get("r", cm.get("dx", cm.get("arg", 0)))))))))))))
    spin_arg2.value = int(cm.get("x", cm.get("page_num", cm.get("class_id", cm.get("magic_id", cm.get("dir", cm.get("g", cm.get("dy", cm.get("value", 0)))))))))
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
    elif op == "CHOICE":
        nc["choices"] = txt_cmd_msg.text.split("\n") if txt_cmd_msg.text.strip_edges() != "" else ["Option 1", "Option 2"]
        nc["branch_indices"] = [a1, a2, a3]
    elif op == "CHOICE_YES_NO" or op == "CHOICE_KEY":
        nc["branch_indices"] = [a1, a2]
    elif op == "RAND_BRANCH_2":
        nc["chance"] = clampi(a1, 1, 99); nc["branch_indices"] = [a2, a3]
    elif op == "RAND_BRANCH_3":
        nc["chance1"] = clampi(a1, 1, 98); nc["chance2"] = clampi(a2, 1, 98); nc["branch_indices"] = [edit_cmd_idx + 1, a3, a3 + 1]
    elif op == "SET_SWITCH": nc["switch_id"] = a1; nc["value"] = 1
    elif op == "CLEAR_SWITCH": nc["switch_id"] = a1; nc["value"] = 0
    elif op == "TELEPORT":
        var prev_cmd: Dictionary = cmds[edit_cmd_idx] if (edit_cmd_idx >= 0 and edit_cmd_idx < cmds.size()) else {}
        nc["map_id"] = a1; nc["x"] = a2; nc["y"] = a3
        nc["transition"] = int(prev_cmd.get("transition", 0))
        nc["dir"] = int(prev_cmd.get("dir", -1))
    elif op == "CALL_EVENT": nc["event_id"] = a1; nc["page_num"] = maxi(1, a2)
    elif op == "GIVE_ITEM" or op == "TAKE_ITEM": nc["item_id"] = a1
    elif op == "CHANGE_GOLD" or op == "GIVE_EXP": nc["amount"] = a1
    elif op == "LEARN_MAGIC": nc["hero_id"] = maxi(1, a1); nc["magic_id"] = maxi(1, a2)
    elif op == "CHANGE_STAT":
        nc["hero_id"] = maxi(1, a1); nc["amount"] = a2
        var sn := txt_cmd_msg.text.strip_edges()
        nc["stat"] = sn if sn != "" else "str"
    elif op == "CHANGE_CLASS": nc["hero_id"] = maxi(1, a1); nc["class_id"] = maxi(1, a2)
    elif op == "REMOVE_EQUIP": nc["hero_id"] = maxi(1, a1)
    elif op == "SHIFT_CAMERA": nc["dx"] = a1; nc["dy"] = a2
    elif op == "SHOW_PORTRAIT": nc["arg"] = a1
    elif op == "STEP_HERO" or op == "MOVE_SELF": nc["dir"] = a2 % 4; nc["steps"] = maxi(1, a3)
    elif op == "SET_HERO_FACING": nc["facing"] = a1 % 4
    elif op == "SET_EVENT_DIR": nc["dir"] = a1 % 4
    elif op == "MOVE_PARTY_TO" or op == "MOVE_EVENT_TO": nc["x"] = a2; nc["y"] = a3
    elif op == "SET_SCREEN_TINT" or op == "FADE_SCREEN_TINT": nc["r"] = a1; nc["g"] = a2; nc["b"] = a3
    elif op == "SCREEN_EFFECT": nc["sub"] = a1; nc["sfx_id"] = a2; nc["target"] = a3
    elif op == "SCREEN_FLASH": nc["color"] = a1
    elif op == "WAIT" or op == "FLASH_EVENT": nc["frames"] = a1
    elif op == "PLAY_BGM": nc["bgm_id"] = a1
    elif op == "PLAY_SFX": nc["sfx_id"] = a1; nc["param"] = maxi(0, a2)
    elif op == "BATTLE" or op == "BOSS_BATTLE": nc["monster_ids"] = [maxi(1, a1)]; nc["bg_id"] = maxi(1, a2); nc["no_flee"] = (op == "BOSS_BATTLE")
    elif op == "SHOP" or op == "EQUIP_SHOP": nc["item_ids"] = [maxi(1, a1), maxi(1, a2), maxi(1, a3)]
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


def copy_web_audio():
    """Copy real .ogg BGM and .wav SFX files (not symlinks) for static hosting."""
    web_audio = WEB_DIR / "audio"
    for sub, pat in (("bgm", "*.ogg"), ("sfx", "*.wav")):
        src_dir = AUDIO_DIR / sub
        dst_dir = web_audio / sub
        if dst_dir.is_symlink():
            dst_dir.unlink()
        dst_dir.mkdir(parents=True, exist_ok=True)
        for existing in dst_dir.glob(pat):
            existing.unlink()
        if src_dir.exists():
            for src_file in sorted(src_dir.glob(pat)):
                shutil.copy2(src_file, dst_dir / src_file.name)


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

    print("Copying real PS1 BGM (.ogg) & SFX (.wav) into output/web/audio/...")
    copy_web_audio()

    print("Building Godot 4 project in output/godot_project/...")
    build_godot_project()
    print("Done! Built output/web/index.html and output/godot_project/project.godot.")


if __name__ == "__main__":
    main()
