const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { gameAttributes, readArchiveIndex } = require("./game-archives");
const { playableCivilisations } = require("./generate-civilisation-data");

const game = process.argv[2];
if (!game) throw new Error("Usage: node tests/check-game.js <game directory|--source-only> [Fengari module path]");
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require(process.argv[3] ? path.resolve(process.argv[3]) : "fengari");
const archive = game === "--source-only" ? null : gameAttributes(game);
const scriptDirectory = path.resolve(__dirname, "../assets/scar");
const scripts = fs.readdirSync(scriptDirectory, { recursive: true })
    .filter(name => name.endsWith(".scar")).map(name => name.replaceAll("\\", "/"));
const modScripts = new Set(scripts);
// Base-game imports previously verified against the installed engine and Cardinal archives.
const shippedScripts = new Set(archive ? [] : [
    "cardinal.scar", "gameplay/xbox_diplomacy_menus.scar", "replay/replaystatviewer.scar",
    "gameplay/event_cues.scar", "gameplay/currentageui.scar", "gameplay/chi/current_dynasty_ui.scar",
    "gameplay/score.scar", "gameplay/cheat.scar",
]);
if (archive) {
    for (const component of ["engine", "cardinal"]) {
        for (const name of readArchiveIndex(path.join(game, component, "archives", "Data.sga"))) {
            if (name.startsWith("data/scar/")) shippedScripts.add(name.slice("data/scar/".length));
        }
    }
}

const state = lauxlib.luaL_newstate();
lualib.luaL_openlibs(state);
function verifyLua(status, description) {
    if (status !== lua.LUA_OK) throw new Error(`${description}: ${to_jsstring(lua.lua_tostring(state, -1))}`);
}

let imports = 0;
for (const name of scripts) {
    const source = fs.readFileSync(path.join(scriptDirectory, name));
    verifyLua(lauxlib.luaL_loadbuffer(state, source, source.length, to_luastring(name)), name);
    lua.lua_pop(state, 1);
    for (const [, target] of source.toString().matchAll(/^\s*import\s*\(\s*["']([^"']+)["']\s*\)/gm)) {
        assert(modScripts.has(target) || shippedScripts.has(target), `${name} imports missing ${target}`);
        imports++;
    }
}

const data = fs.readFileSync(path.join(scriptDirectory, "helpers/ags_civilisation_data.scar"), "utf8");
const races = new Set();
let technologies = 0;
let ageItems = 0;
const wonders = new Set();
for (const [, race, body] of data.matchAll(/^\t(\w+) = \{\r?\n([\s\S]*?)^\t\},/gm)) {
    assert(!races.has(race), `Duplicate race ${race}`);
    races.add(race);
    const roles = new Map();
    for (const [, role, name] of body.matchAll(/^\t\t(\w+) = "(\w+)",/gm)) {
        assert(!roles.has(role), `${race} has duplicate role ${role}`);
        roles.set(role, name);
        if (!archive || role === "blueprintSuffix") continue;
        const source = ["villager", "scout", "king"].includes(role) ? archive.squads : archive.entities;
        assert(source.has(name), `${race} ${role} is missing ${name}`);
    }
    for (const role of ["blueprintSuffix", "villager", "scout", "king", "town_center_capital", "town_center", "scar_dock", "wonder"]) {
        assert(roles.has(role), `${race} is missing ${role}`);
    }
    assert(!wonders.has(roles.get("wonder")), `${race} reuses another civilisation's wonder`);
    wonders.add(roles.get("wonder"));

    const sections = new Set();
    const research = new Set();
    let hasAgeProgression = false;
    for (const [, kind, entries] of body.matchAll(/^\t\t(\w+) = \{\r?\n([\s\S]*?)^\t\t\},/gm)) {
        assert(!sections.has(kind), `${race} duplicate ${kind}`);
        sections.add(kind);
        const ages = new Set();
        const names = new Set();
        for (const [, age, definitions] of entries.matchAll(/^\t\t\t\[(\d+)\] = \{\r?\n([\s\S]*?)^\t\t\t\},/gm)) {
            assert(+age >= 1 && +age <= 4 && !ages.has(age), `${race} invalid ${kind} age ${age}`);
            ages.add(age);
            for (const [, name] of definitions.matchAll(/^\t\t\t\t"(\w+)",/gm)) {
                assert(!names.has(name), `${race} duplicate ${kind} ${name}`);
                names.add(name);
                if (archive) {
                    const source = kind === "ageBuildings" ? archive.entities : archive.upgrades;
                    assert(source.has(name), `${race} ${kind} is missing ${name}`);
                }
                if (kind === "research") research.add(name);
            }
        }
        if (kind === "research") technologies += names.size;
        if (kind === "ageUpgrades" || kind === "ageBuildings") {
            assert([...names].every(name => !research.has(name)), `${race} grants an age transition as research`);
            hasAgeProgression ||= names.size > 0;
            ageItems += names.size;
        }
    }
    assert(research.size > 0 && hasAgeProgression, `${race} needs research and age progression coverage`);
}
assert.deepEqual([...races].sort(), [...playableCivilisations].sort());
if (archive) assert.deepEqual([...races].sort(), archive.races.sort());
const overrides = fs.readFileSync(path.join(scriptDirectory, "helpers/ags_blueprints.scar"), "utf8")
    .split("AGS_ENTITY_TABLE = {")[1].split("import(")[0];
for (const [, race, body] of overrides.matchAll(/^\t(\w+) = \{\r?\n([\s\S]*?)^\t\},/gm)) {
    const keys = new Set();
    for (const [, role, name] of body.matchAll(/^\t\t(\w+) = "(\w+)",/gm)) {
        assert(!keys.has(role), `${race} duplicate blueprint override ${role}`);
        keys.add(role);
        if (archive) {
            const source = ["villager", "scout", "king", "monk", "town_center_capital_moving", "house_moving"]
                .includes(role) ? archive.squads : archive.entities;
            assert(source.has(name), `${race} override ${role} is missing ${name}`);
        }
    }
}
console.log(`Checked ${scripts.length} SCAR scripts, ${imports} imports, ${races.size} playable civilisations, ${wonders.size} wonders, ${technologies} research assignments and ${ageItems} age progression items.`);
console.log(archive ? "Game data validated against the installed archives." : "Source validation used the known base-game imports and generated compatibility data.");

process.chdir(path.resolve(__dirname, ".."));
verifyLua(lauxlib.luaL_loadfile(state, to_luastring("tests/gameplay.lua")), "Gameplay test syntax");
verifyLua(lua.lua_pcall(state, 0, 0, 0), "Gameplay tests");
