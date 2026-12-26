// Checks no part reaches where it must not: node tools/boundary.mjs [--run]
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
const root = path.resolve(import.meta.dirname, '..');
const KDE = {
    design: 'design', 'tools/icons': 'design', 'tools/wallpapers': 'design', platform: 'platform',
    shell: 'desktop', decoration: 'desktop', lockscreen: 'desktop', greeter: 'desktop', authprompt: 'desktop', session: 'desktop', settings: 'desktop',
    store: 'store', 'apps/store': 'store', 'apps/downloads': 'store', 'apps/installer': 'installer',
    updates: 'os', debian: 'os', 'tools/image': 'os', 'tools/packages': 'os', tools: 'leven', docs: 'docs', foreign: 'foreign',
};
// platform is at the bottom, design above it
const SMI = r => r === 'platform' ? [] : r === 'design' ? ['platform'] : ['platform', 'design'];
// Known exceptions awaiting untangling, add only with a reason
const VYJIMKY = new Map([
    // ['file > part', 'reason'],
]);
const cast = p => {
    const s = p.split('/');
    for (let i = s.length; i; i--) { const k = s.slice(0, i).join('/'); if (KDE[k]) return KDE[k]; }
    return s[0] === 'apps' && s.length > 2 ? 'app-' + s[1] : 'leven';
};
const files = execFileSync('git', ['ls-files', '-co', '--exclude-standard'], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 26 }).split('\n').filter(f => f && fs.existsSync(path.join(root, f)));
const cti = f => fs.readFileSync(path.join(root, f), 'utf8');
const matches = new Map(), used = new Set();
const write = (file, destination, co) => {
    const od = cast(file);
    // The umbrella part joins everything and packages are made from built programs
    if (destination === od || od === 'leven' || od === 'docs' || SMI(od).includes(destination)) return;
    const key = `${file} > ${destination}`;
    if (VYJIMKY.has(key)) return used.add(key);
    matches.set(key, [...(matches.get(key) ?? []), co]);
};
const cmake = files.filter(f => /CMakeLists\.txt$|\.cmake$/.test(f));
const targets = new Map(), hlavicky = new Map();
for (const f of cmake) {
    for (const [, c] of cti(f).matchAll(/(?:qt_add_library|qt_add_executable|add_library|add_executable)\(\s*([\w-]+)/g)) targets.set(c, f);
    for (const [, c] of cti(f).matchAll(/^\s*app\((\w+)/gm)) targets.set('leven-' + c, f);
    for (const [, c] of cti(f).matchAll(/^\s*rust_core\((\w+)/gm)) targets.set(`leven-${c}-core`, f);
}
for (const f of files.filter(f => f.endsWith('.h'))) hlavicky.set(path.basename(f), [...(hlavicky.get(path.basename(f)) ?? []), f]);
for (const f of cmake) {
    const t = cti(f).replace(/^\s*#.*$/gm, '');
    for (const [, d] of t.matchAll(/\$\{CMAKE_SOURCE_DIR\}\/([\w./-]+)/g)) write(f, cast(d + '/x'), d);
    for (const [d] of t.matchAll(/(?<![\w}/])\.\.\/[\w./-]+/g)) {
        // Without a source it is a link target in the system, not a path to us
        const destination = path.posix.join(path.posix.dirname(f), d);
        if (fs.existsSync(path.join(root, destination))) write(f, cast(destination + '/x'), d);
    }
    for (const [, v] of t.matchAll(/target_link_libraries\(([^)]*)\)/g)) for (const c of v.split(/\s+/).slice(1)) if (targets.has(c)) write(f, cast(targets.get(c)), 'library ' + c);
}
for (const f of files.filter(f => /\.(cpp|h)$/.test(f)))
    for (const [, h] of cti(f).matchAll(/^#include "([^"]+)"/gm)) {
        const kde = hlavicky.get(path.basename(h));
        // A header of the same name in the own part takes priority
        if (kde && !kde.some(k => cast(k) === cast(f) || SMI(cast(f)).includes(cast(k)))) write(f, cast(kde[0]), h);
    }
for (const [k, v] of matches) console.log(`${k}: ${[...new Set(v)].join(', ')}`);
for (const k of VYJIMKY.keys()) if (!used.has(k)) console.log(`Exception no longer needed, delete: ${k}`);
if (process.argv.includes('--run')) {
    const run = new Map();
    for (const f of files.filter(f => /\.(cpp|h|qml|rs|sh|js|in)$/.test(f) && !/tests\/|test-linux/.test(f)))
        for (const [, p] of cti(f).matchAll(/["'/ ](leven-[a-z-]+)(?=["' ]|$)/gm)) if (targets.has(p) && cast(targets.get(p)) !== cast(f)) {
            const k = `${cast(f)} runs ${cast(targets.get(p))}`; run.set(k, (run.get(k) ?? new Set()).add(p));
        }
    console.log('\nAt runtime:'); for (const [k, v] of [...run].sort()) console.log(`  ${k}: ${[...v].join(', ')}`);
}
console.log(matches.size ? `Across the boundary: ${matches.size}` : `Boundary holds, exceptions ${used.size}`);
process.exit(matches.size ? 1 : 0);
