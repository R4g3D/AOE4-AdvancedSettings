const fs = require("node:fs");
const path = require("node:path");
const { inflateSync } = require("node:zlib");

// Essence archive directory used by the shipped v10 and Editor-generated v11 archives.
function inspectArchive(filename, selectedMembers = []) {
    const file = fs.openSync(filename, "r");
    try {
        const header = Buffer.alloc(172);
        fs.readSync(file, header, 0, header.length, 0);
        const directoryOffset = Number(header.readBigUInt64LE(140));
        const directoryLength = header.readUInt32LE(148);
        const dataOffset = Number(header.readBigUInt64LE(152));
        const fileSize = fs.fstatSync(file).size;
        if (header.toString("ascii", 0, 8) !== "_ARCHIVE" || ![10, 11].includes(header.readUInt32LE(8)) ||
            directoryLength > 32 * 1024 * 1024 || directoryOffset + directoryLength > fileSize) {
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
        const contents = new Map();
        const readString = offset => directory.toString("utf8", offset, directory.indexOf(0, offset));

        function readFolder(alias, folder) {
            const entry = folders + folder * 20;
            const parent = readString(strings + uint(entry));
            for (let fileIndex = uint(entry + 12); fileIndex < uint(entry + 16); fileIndex++) {
                const item = files + fileIndex * 30;
                const basename = readString(strings + uint(item));
                const name = [alias, parent, basename].filter(Boolean).join("/").replaceAll("\\", "/");
                members.add(name);
                if (selectedMembers.includes(name)) {
                    const start = dataOffset + Number(directory.readBigUInt64LE(item + 8));
                    const size = uint(item + 16);
                    const decodedSize = uint(item + 20);
                    const storage = directory[item + 25];
                    if (start + size > fileSize || decodedSize > 32 * 1024 * 1024 || ![0, 1, 2].includes(storage)) {
                        throw new Error(`Unsupported archive member ${name}`);
                    }
                    const bytes = Buffer.alloc(size);
                    fs.readSync(file, bytes, 0, size, start);
                    const content = storage === 0 ? bytes : inflateSync(bytes, { maxOutputLength: decodedSize });
                    if (content.length !== decodedSize) throw new Error(`Wrong archive member size for ${name}`);
                    contents.set(name, content);
                }
            }
            for (let child = uint(entry + 4); child < uint(entry + 8); child++) {
                readFolder(alias, child);
            }
        }

        for (let tocIndex = 0; tocIndex < uint(4); tocIndex++) {
            const entry = toc + tocIndex * 148;
            readFolder(readString(entry), uint(entry + 144));
        }
        return { identity: header.toString("utf16le", 12, 140).replace(/\0+$/, ""), members, contents };
    } finally {
        fs.closeSync(file);
    }
}

function readArchiveIndex(filename) {
    return inspectArchive(filename).members;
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

module.exports = { inspectArchive, readArchiveIndex, gameAttributes };
