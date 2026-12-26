const fs = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "..");
const settings = path.join(root, "assets/scar/ags_global_settings.scar");
const localeDirectory = path.join(root, "assets/locdb");
const browserCopy = path.join(root, "docs/MOD_DESCRIPTION.md");
const stableVersion = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
const buildLine = /^(AGS_GLOBAL_SETTINGS_BUILD = ")([^"]+)(")$/m;
const listingDescriptionLine = /^(2,[^"\r\n]*")((?:""|[^"\r\n])*)"(?=\r?$)/m;
const listingVersion = /(\[v)([^\]\r\n]+)(\])/;
const browserQuote = /^(## Mod Browser\r?\n\r?\n)((?:>[^\r\n]*\r?\n)+)/m;

function readListingDescription(contents) {
    return contents.match(listingDescriptionLine)?.[2].replaceAll('""', '"');
}

function readVersion(contents, pattern, filename) {
    const version = contents.match(pattern)?.[2];
    if (!version || !stableVersion.test(version)) throw new Error(`Missing or invalid version in ${filename}`);
    return version;
}

function listingFiles() {
    const locales = fs.readdirSync(localeDirectory).filter(file => /^Advanced Settings_.+\.csv$/.test(file));
    if (locales.length === 0) throw new Error("No Advanced Settings localisation sources found.");
    return locales.map(file => {
        const filename = path.join(localeDirectory, file);
        const contents = fs.readFileSync(filename, "utf8");
        const description = readListingDescription(contents) ?? "";
        return { filename, contents, description, version: readVersion(description, listingVersion, file) };
    });
}

function checkedNotes(version, tag) {
    if (tag && tag !== `v${version}`) throw new Error(`Tag ${tag} must match v${version}.`);
    const listings = listingFiles();
    for (const listing of listings) {
        if (listing.version !== version) throw new Error(`Version mismatch in ${listing.filename}.`);
    }
    const quote = fs.readFileSync(browserCopy, "utf8").match(browserQuote)?.[2];
    const shortCopy = quote?.trimEnd().split(/\r?\n/).map(line => line.replace(/^> ?/, "")).join("\\n");
    const english = listings.find(listing => listing.filename.endsWith("_en.csv"));
    if (!shortCopy || english?.description !== shortCopy) {
        throw new Error("The Mod Browser copy in docs/MOD_DESCRIPTION.md differs from the English metadata.");
    }
    const changelog = fs.readFileSync(path.join(root, "CHANGELOG.md"), "utf8");
    const sections = changelog.split(/^## /m).slice(1);
    const current = sections[0];
    const firstLine = current?.split(/\r?\n/, 1)[0];
    if (firstLine !== version) throw new Error(`First release heading in CHANGELOG.md must be ## ${version}.`);
    return current.slice(firstLine.length).trim();
}

function main() {
    const [action = "get", argument, output] = process.argv.slice(2);
    const settingsText = fs.readFileSync(settings, "utf8");
    const version = readVersion(settingsText, buildLine, settings);
    if (action === "get") {
        console.log(version);
        return;
    }
    if (["check", "prepare"].includes(action)) {
        const notes = checkedNotes(version, argument);
        if (action === "prepare") {
            if (!output || !argument) throw new Error("Usage: node scripts/release-version.js prepare <tag> <output directory>");
            fs.mkdirSync(output, { recursive: true });
            fs.writeFileSync(path.join(output, "RELEASE_NOTES.md"), `# Advanced Settings ${version}\n\n${notes}\n`);
            fs.writeFileSync(path.join(output, "release.json"), JSON.stringify({
                project: "Advanced Settings",
                repository: "R4g3D/AOE4-AdvancedSettings",
                maintainer: "R4g3D",
                license: "GPL-3.0-only",
                version,
                tag: `v${version}`,
                localPackageName: `Advanced_Settings-v${version}.sga`,
            }, null, 2) + "\n");
        }
        console.log(`Verified Advanced Settings ${version}`);
        return;
    }

    let next = argument;
    if (["major", "minor", "patch"].includes(action)) {
        const parts = version.split(".").map(BigInt);
        const index = ["major", "minor", "patch"].indexOf(action);
        parts[index] += 1n;
        for (let lower = index + 1; lower < parts.length; lower++) parts[lower] = 0n;
        next = parts.join(".");
    } else if (action !== "set") {
        throw new Error("Use get, set <version>, major, minor, patch, check [tag], or prepare <tag> <output directory>.");
    }
    if (!next || !stableVersion.test(next)) throw new Error("Specify a stable version as MAJOR.MINOR.PATCH.");
    const listings = listingFiles();
    const documented = fs.readFileSync(browserCopy, "utf8");
    readVersion(documented.match(browserQuote)?.[2] ?? "", listingVersion, browserCopy);
    const update = (_, prefix, previous, suffix) => prefix + next + suffix;
    fs.writeFileSync(settings, settingsText.replace(buildLine, update));
    for (const { filename, contents } of listings) {
        fs.writeFileSync(filename, contents.replace(listingDescriptionLine,
            (_, prefix, description) => prefix + description.replace(listingVersion, update) + '"'));
    }
    fs.writeFileSync(browserCopy, documented.replace(browserQuote,
        (_, heading, quote) => heading + quote.replace(listingVersion, update)));
    console.log(`Set Advanced Settings ${next}. Add its release entry at the top of CHANGELOG.md.`);
}

if (require.main === module) {
    try {
        main();
    } catch (error) {
        console.error(error.message);
        process.exitCode = 1;
    }
}

module.exports = { readListingDescription };
