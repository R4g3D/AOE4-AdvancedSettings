const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { inspectArchive } = require("./game-archives");
const { readListingDescription } = require("../scripts/release-version");

const filename = process.argv[2];
if (!filename) throw new Error("Usage: node tests/check-package.js <Advanced_Settings.sga>");
const root = path.resolve(__dirname, "..");
const descriptor = fs.readFileSync(path.join(root, "Advanced Settings.aoe4mod"), "utf8");
const expectedIdentity = descriptor.match(/<ID>([\da-f-]+)<\/ID>/)[1].replaceAll("-", "");
const settingsFilename = "data/scar/ags_global_settings.scar";
const englishFilename = "locale/en/en.ucs";
const { identity, members, contents } = inspectArchive(filename, [settingsFilename, englishFilename]);

assert.equal(identity, expectedIdentity, "archive identity");
assert(members.has("info/mod.bin"), "missing compiled Mod Browser metadata");
assert(members.has("info/mod.rrtex"), "missing compiled cover");
assert(members.has("data/scar/helpers/ags_civilisation_data.scar"), "missing civilisation data");
const scripts = [...members].filter(name => name.endsWith(".scar")).length;
const expectedScripts = fs.readdirSync(path.join(root, "assets/scar"), { recursive: true })
    .filter(name => name.endsWith(".scar")).length;
assert.equal(scripts, expectedScripts, "SCAR count");
const modes = [...members].filter(name => /^data\/scar\/winconditions\/ags_.*\.bin$/.test(name)).length;
const locales = [...members].filter(name => /^locale\/.*\.ucs$/.test(name)).length;
assert.equal(modes, 5, "Game Mode count");
assert.equal(locales, 6, "localisation count");

const sourceSettings = fs.readFileSync(path.join(root, "assets/scar/ags_global_settings.scar"), "utf8");
const version = sourceSettings.match(/AGS_GLOBAL_SETTINGS_BUILD = "([^"]+)"/)[1];
assert(contents.get(settingsFilename)?.toString().includes(`AGS_GLOBAL_SETTINGS_BUILD = "${version}"`),
    "packaged SCAR version differs from source");
const sourceDescription = readListingDescription(
    fs.readFileSync(path.join(root, "assets/locdb/Advanced Settings_en.csv"), "utf8"));
assert(sourceDescription, "missing English Mod Browser description in source");
const packagedDescription = contents.get(englishFilename)?.toString("utf16le").match(/^2\t([^\r\n]+)$/m)?.[1];
assert.equal(packagedDescription, sourceDescription, "packaged Mod Browser description differs from source");
console.log(`Package verified for Advanced Settings ${version} (${identity}), ${scripts} SCAR files, ${modes} modes, ${locales} locales, and the compiled cover.`);
