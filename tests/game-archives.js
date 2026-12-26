const fs = require("node:fs");
const path = require("node:path");

// Essence SGA v10 archive directory. Only the metadata is needed for validation.
function readArchiveIndex(filename) {
    const file = fs.openSync(filename, "r");
    try {
        const header = Buffer.alloc(172);
        fs.readSync(file, header, 0, header.length, 0);
        const directoryOffset = Number(header.readBigUInt64LE(140));
        const directoryLength = header.readUInt32LE(148);
        if (header.toString("ascii", 0, 8) !== "_ARCHIVE" || header.readUInt32LE(8) !== 10 ||
            directoryLength > 32 * 1024 * 1024 || directoryOffset + directoryLength > fs.fstatSync(file).size) {
            throw new Error(`Unsupported SGA header in ${filename}`);
        }

        const directory = Buffer.alloc(directoryLength);
        fs.readSync(file, directory, 0, directoryLength, directoryOffset);
        const uint = offset => directory.readUInt32LE(offset);
        const toc = uint(0);
        const folders = uint(8);
        const files = uint(16);
        const strings = uint(24);
        const members = new Set();
        const readString = offset => directory.toString("utf8", offset, directory.indexOf(0, offset));

        function readFolder(alias, folder) {
            const entry = folders + folder * 20;
            const parent = readString(strings + uint(entry));
            for (let fileIndex = uint(entry + 12); fileIndex < uint(entry + 16); fileIndex++) {
                const basename = readString(strings + uint(files + fileIndex * 30));
                members.add([alias, parent, basename].filter(Boolean).join("/").replaceAll("\\", "/"));
            }
            for (let child = uint(entry + 4); child < uint(entry + 8); child++) {
                readFolder(alias, child);
            }
        }

        for (let tocIndex = 0; tocIndex < uint(4); tocIndex++) {
            const entry = toc + tocIndex * 148;
            readFolder(readString(entry), uint(entry + 144));
        }
        return members;
    } finally {
        fs.closeSync(file);
    }
}

function gameAttributes(game) {
    const members = readArchiveIndex(path.join(game, "cardinal", "archives", "Attrib.sga"));
    const indexed = group => new Set([...members].filter(name => name.startsWith(`attrib/attrib/${group}/`))
        .map(name => path.posix.basename(name, ".rgd")));
    const races = [...members].flatMap(name => {
        const match = name.match(/^attrib\/attrib\/racebps\/([^/]+)\.rgd$/);
        return match && match[1] !== "rogue_neutral" ? [match[1]] : [];
    });
    return { members, races, entities: indexed("ebps"), squads: indexed("sbps"), upgrades: indexed("upgrade") };
}

module.exports = { readArchiveIndex, gameAttributes };
