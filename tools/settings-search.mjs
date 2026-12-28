// Does every settings row label appear in settings/qml/TextLookup.qml? node tools/settings-search.mjs
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const candidates = [
    process.argv[2],
    path.join(root, 'settings', 'qml'),
    path.join(root, '..', 'repos', 'desktop', 'settings', 'qml'),
].filter(Boolean);
const qmlDir = candidates.find(d => fs.existsSync(path.join(d, 'TextLookup.qml'))) ?? path.join(root, 'settings', 'qml');
const lookupPath = path.join(qmlDir, 'TextLookup.qml');

if (!fs.existsSync(lookupPath)) {
    console.error('Missing ' + lookupPath);
    process.exit(1);
}

// Labels that are navigation/status/test rows rather than searchable settings
const ignored = new Set([
    'More options',
    'Try it',
    'Battery',
    'What takes up space',
    'Asking for help?',
    'Advanced system settings',
    'Bigger text and buttons',
    'Input level',
    'Transparency and blur',
    'Darken the picture',
    'VPN',
    'Advanced',
    'Trash',
    'Previews of pictures and videos',
    'Another computer',
    'Show older',
    'Show more networks',
    "Hidden files, mail and browser passwords aren't backed up.",
    'Getting files back…',
    'No app has sent a notification yet.',
]);

const lookupText = fs.readFileSync(lookupPath, 'utf8');
const indexed = new Set();
for (const [, text] of lookupText.matchAll(/qsTranslate\(\s*"[^"]+"\s*,\s*("(?:[^"\\]|\\.)*")\s*\)/g))
    indexed.add(JSON.parse(text));

const rowComponents = new Set([
    'SwitcherRow', 'SliderRow', 'SelectionRow', 'CardRow', 'FieldRow',
    'ChoiceRow', 'Duration', 'Activity', 'Speed', 'ScrollSpeed', 'Selection',
]);

const missing = [];
let checked = 0;

for (const file of fs.readdirSync(qmlDir).filter(f => f.endsWith('.qml') && f !== 'TextLookup.qml').sort()) {
    const full = path.join(qmlDir, file);
    const content = fs.readFileSync(full, 'utf8');
    // Skip non-page helper dialogs/wizards and connection sub-forms
    if (/^(Main|FirstRun|Intro|OverviewPage|NetworkDetails|ProxySettings|SettingsPage|KdeLinks|ShortcutsView|AppVolumes|MicrophoneLevel|SoundSettings|Preview|ScaleOptions|TimeRange|NotificationRules|PermissionList|SinglePermissions|MessageToHelper)\.qml$/.test(file))
        continue;
    for (const m of content.matchAll(/\b([A-Z][A-Za-z0-9_]*)\s*\{([^}]*?\blabel:\s*qsTr\(\s*("(?:[^"\\]|\\.)*")\s*\))/gs)) {
        const comp = m[1];
        if (!rowComponents.has(comp)) continue;
        const label = JSON.parse(m[3]);
        if (ignored.has(label)) continue;
        checked++;
        if (!indexed.has(label))
            missing.push(`${file}: ${label}`);
    }
}

for (const m of [...new Set(missing)]) console.log(m);
console.log(missing.length ? `Missing from TextLookup.qml: ${new Set(missing).size} of ${checked}` : `All ${checked} setting labels are in TextLookup.qml`);
process.exit(missing.length ? 1 : 0);
