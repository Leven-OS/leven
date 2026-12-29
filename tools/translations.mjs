// Does every QML and C++ string have a Czech translation? node tools/translations.mjs
import fs from 'node:fs';
import path from 'node:path';
const root = path.resolve(import.meta.dirname, '..');
const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? (/^(\.|docs|examples|node_modules|build)/.test(e.name) ? [] : walk(path.join(d, e.name))) : [path.join(d, e.name)]);
const files = walk(root), isMissing = [];
const odkoduj = s => s.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&apos;/g, "'").replace(/&amp;/g, '&');
let vet = 0;
for (const ts of files.filter(s => s.endsWith('_cs.ts'))) {
    const folder = path.dirname(path.dirname(ts)), installedApps = new Map();
    for (const [, name, body] of fs.readFileSync(ts, 'utf8').matchAll(/<context>\s*<name>([^<]*)<\/name>([\s\S]*?)<\/context>/g)) {
        const s = installedApps.get(name) ?? new Set();
        for (const [, message] of body.matchAll(/<message[^>]*>([\s\S]*?)<\/message>/g))
            if (!/type="unfinished"/.test(message)) s.add(odkoduj(/<source>([\s\S]*?)<\/source>/.exec(message)[1]));
        installedApps.set(name, s);
    }
    // A nested app has its own translations
    const foreign = files.filter(s => s.endsWith('_cs.ts') && s !== ts).map(s => path.dirname(path.dirname(s))).filter(d => d.startsWith(folder + path.sep));
    for (const qml of files.filter(s => s.endsWith('.qml') && s.startsWith(folder + path.sep) && !foreign.some(c => s.startsWith(c + path.sep)))) {
        const name = path.basename(qml, '.qml');
        for (const [, text] of fs.readFileSync(qml, 'utf8').matchAll(/qsTr\(\s*("(?:[^"\\]|\\.)*")/g)) {
            vet++;
            const v = JSON.parse(text);
            if (!installedApps.get(name)?.has(v)) isMissing.push(`${path.relative(root, qml).replaceAll('\\', '/')}: ${v}`);
        }
    }
}
// C++: the class cannot be told reliably, a translation in the same part is enough
const nejblizsi = new Map();
for (const ts of files.filter(s => s.endsWith('_cs.ts'))) {
    const d = path.dirname(path.dirname(ts)), s = nejblizsi.get(d) ?? new Set();
    for (const [, v] of fs.readFileSync(ts, 'utf8').matchAll(/<source>([\s\S]*?)<\/source>/g)) s.add(odkoduj(v));
    nejblizsi.set(d, s);
}
for (const f of files.filter(s => /\.(cpp|h)$/.test(s) && !/[\\/]tests[\\/]/.test(s))) {
    let d = path.dirname(f);
    while (d.startsWith(root) && !nejblizsi.has(d)) d = path.dirname(d);
    for (const [, a, b] of fs.readFileSync(f, 'utf8').matchAll(/\btr\(\s*("(?:[^"\\]|\\.)*")|\btranslate\(\s*"[^"]+",\s*("(?:[^"\\]|\\.)*")/g)) {
        vet++;
        const v = JSON.parse(a ?? b);
        if (!nejblizsi.get(d)?.has(v)) isMissing.push(`${path.relative(root, f).replaceAll('\\', '/')}: ${v}`);
    }
}
for (const c of [...new Set(isMissing)]) console.log(c);
console.log(isMissing.length ? `Untranslated: ${new Set(isMissing).size} of ${vet}` : `All ${vet} sentences translated`);
process.exit(isMissing.length ? 1 : 0);
