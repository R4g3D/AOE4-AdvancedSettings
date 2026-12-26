const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { gameAttributes } = require("./game-archives");

// The public tree supplies producer and age metadata. The installed archive
// must independently contain every identifier that is shipped.
const treeRevision = "4152ba70724e8561c919032e6f0d3c5fbbd26c59";
const roster = {
    abbasid: ["ab", "abb"],
    abbasid_ha_01: ["ay", "abb_ha_01"],
    byzantine: ["by", "byz"],
    byzantine_ha_mac: ["mac", "byz_ha_mac"],
    chinese: ["ch", "chi"],
    chinese_ha_01: ["zx", "chi_ha_01"],
    english: ["en", "eng"],
    french: ["fr", "fre"],
    french_ha_01: ["je", "fre_ha_01"],
    hre: ["hr", "hre"],
    hre_ha_01: ["od", "hre_ha_01"],
    japanese: ["ja", "jpn"],
    japanese_ha_sen: ["sen", "jpn_ha_sen"],
    jin_dynasty: ["jin", "jin"],
    lancaster: ["hl", "lan"],
    malian: ["ma", "mal"],
    mongol: ["mo", "mon"],
    mongol_ha_gol: ["gol", "mon_ha_gol"],
    ottoman: ["ot", "ott"],
    rus: ["ru", "rus"],
    scots: ["sco", "sco"],
    sultanate: ["de", "sul"],
    sultanate_ha_tug: ["tug", "sul_ha_tug"],
    templar: ["kt", "tem"],
    vikings: ["vik", "vik"],
};

const ageTags = ["dark", "feudal", "castle", "imperial"];
const ageLandmarkTags = ["wonder_dark_age", "wonder_feudal_age", "wonder_castle_age"];
const excludedClasses = new Set(["age_up_upgrade", "abbasid_wing_upgrade", "emplacement_upgrade",
    "hero", "level-up-choice", "saga", "summon", "mongol_ha_tent_upgrade"]);
const specialProducers = new Set(["house-of-wisdom", "golden-tent", "saga-pillars"]);
const longhouseAttachments = new Set(["upgrade_longhouse_bee_skeps_vik", "upgrade_longhouse_farmstead_vik",
    "upgrade_longhouse_pasture_loom_vik", "upgrade_longhouse_smithy_vik"]);

function groups() {
    return Array.from({ length: 4 }, () => new Set());
}

function emitGroups(lines, key, ages) {
    lines.push(`\t\t${key} = {`);
    for (const [index, names] of ages.entries()) {
        if (names.size === 0) continue;
        lines.push(`\t\t\t[${index + 1}] = {`);
        for (const name of [...names].sort()) lines.push(`\t\t\t\t"${name}",`);
        lines.push("\t\t\t},");
    }
    lines.push("\t\t},");
}

function getCivilisationData(race, suffix, buildings, upgrades, archive) {
    const research = groups();
    const ageBuildings = groups();
    const ageUpgrades = groups();
    const normalProducer = id => !specialProducers.has(id) && buildings.some(building =>
        building.baseId === id &&
        (!building.classes.includes("landmark") || building.classes.includes("town_center_capital")));

    for (const building of buildings) {
        const age = ageLandmarkTags.findIndex(tag => building.classes.includes(tag));
        if (age < 0 || building.classes.includes("age_up_producer")) continue;
        assert(archive.entities.has(building.attribName), `${race} age landmark ${building.attribName}`);
        ageBuildings[age].add(building.attribName);
    }

    for (const upgrade of upgrades) {
        const { attribName, age, classes, costs, producedBy } = upgrade;
        if (classes.includes("age_up_upgrade")) {
            assert(archive.upgrades.has(attribName), `${race} age upgrade ${attribName}`);
            ageUpgrades[age - 1].add(attribName);
            continue;
        }
        if (costs.time <= 0 || classes.some(tag => excludedClasses.has(tag))
            || longhouseAttachments.has(attribName) || !producedBy.some(normalProducer)) continue;
        if (!classes.some(tag => /^(?:scar_)?(?:economic|military|naval|unit)_upgrade$/.test(tag))) continue;
        assert(archive.upgrades.has(attribName), `${race} research ${attribName}`);
        const taggedAge = ageTags.findIndex(tag => classes.includes(`scar_${tag}_age_upgrade`)) + 1;
        research[Math.max(age, taggedAge) - 1].add(attribName);
    }

    // The installed data has this Imperial Ayyubid wing even though the public tree omits it.
    if (race === "abbasid_ha_01") {
        const wing = "upgrade_add_culture_wing_imperial_a_abb_ha_01";
        assert(archive.upgrades.has(wing), wing);
        ageUpgrades[3].add(wing);
    }

    const starts = {
        town_center_capital: `building_town_center_capital_${suffix}`,
        villager: `unit_villager_1_${suffix}`,
        scout: `unit_scout_1_${suffix}`,
        king: `unit_king_1_${suffix}`,
    };
    for (const [role, name] of Object.entries(starts)) {
        assert((role === "town_center_capital" ? archive.entities : archive.squads).has(name), `${race} ${role} ${name}`);
    }
    const wonders = buildings.filter(building => building.classes.includes("wonder_imperial_age"));
    assert.equal(wonders.length, 1, `${race} wonder count`);
    const wonderResources = ["food", "wood", "gold", "stone"].map(resource => wonders[0].costs[resource]);
    assert(wonderResources.every(amount => Number.isFinite(amount) && amount >= 0) &&
        wonderResources.some(amount => amount > 0), `${race} wonder has invalid costs`);
    const wonder = wonders[0].attribName;
    assert(archive.entities.has(wonder), `${race} wonder ${wonder}`);
    for (const [role, tag, landmark] of [
        ["town_center", "town_center_non_capital", false],
        ["town_center_landmark", "town_center_non_capital", true],
        ["scar_market", "scar_market", false],
        ["scar_dock", "scar_dock", false],
    ]) {
        const building = buildings.find(item => item.classes.includes(tag) && item.classes.includes("landmark") === landmark);
        if (!building) continue;
        assert(archive.entities.has(building.attribName), `${race} ${role} ${building.attribName}`);
        starts[role] = building.attribName;
    }
    for (const role of ["town_center", "scar_dock"]) assert(starts[role], `${race} missing ${role}`);
    assert(research.some(group => group.size > 0), `${race} has no research`);
    assert(ageBuildings.some(group => group.size > 0) || ageUpgrades.some(group => group.size > 0),
        `${race} has no age progression`);
    return { starts, wonder, research, ageBuildings, ageUpgrades };
}

function main() {
    const [game, metadataDirectory] = process.argv.slice(2);
    if (!game || !metadataDirectory) {
        throw new Error("Usage: node tests/generate-civilisation-data.js <game directory> <metadata cache>");
    }
    const read = type => JSON.parse(fs.readFileSync(path.join(metadataDirectory, `aoe4world-${type}.json`), "utf8")).data;
    const archive = gameAttributes(game);
    assert.deepEqual(Object.keys(roster).sort(), archive.races.sort());
    const buildings = read("buildings");
    const upgrades = [...read("technologies"), ...read("upgrades")];
    const lines = [
        "-- Generated by tests/generate-civilisation-data.js.",
        `-- AoE4 World data ${treeRevision} (17.1.12388), checked against installed 17.1.12465.`,
        "AGS_CIVILISATIONS = {",
    ];
    for (const [race, [code, suffix]] of Object.entries(roster)) {
        const data = getCivilisationData(race, suffix, buildings.filter(item => item.civs.includes(code)),
            upgrades.filter(item => item.civs.includes(code)), archive);
        lines.push(`\t${race} = {`, `\t\tblueprintSuffix = "${suffix}",`, `\t\twonder = "${data.wonder}",`);
        for (const [role, name] of Object.entries(data.starts)) lines.push(`\t\t${role} = "${name}",`);
        if (race === "mongol") lines.push("\t\thousingFree = true,");
        emitGroups(lines, "research", data.research);
        if (data.ageBuildings.some(group => group.size > 0)) emitGroups(lines, "ageBuildings", data.ageBuildings);
        if (data.ageUpgrades.some(group => group.size > 0)) emitGroups(lines, "ageUpgrades", data.ageUpgrades);
        lines.push("\t},");
    }
    lines.push("}", "");
    process.stdout.write(lines.join("\n"));
}

if (require.main === module) main();

module.exports = { playableCivilisations: Object.keys(roster) };
