// Sadhana text translations: tools/i18n/*.mjs → apps/mobile/assets/i18n/<lang>.json,
// a map from the Telugu source string to its translation. Arrays are in source order.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import * as short from './i18n/short.mjs';
import template from './content/template.mjs';

// Hindi files sit in i18n/ as hi_<name>.mjs, the other languages in i18n/<lang>/<name>.mjs.
// A file that has not been written yet is skipped and reported.
const langs = ['hi', 'en', 'kn', 'ta'];
async function load(l, name) {
  const url = new URL(l === 'hi' ? `./i18n/hi_${name}.mjs` : `./i18n/${l}/${name}.mjs`, import.meta.url);
  if (!existsSync(url)) { console.log(l, 'not written yet:', name); return null; }
  return (await import(url)).default;
}

const seed = (f) => JSON.parse(readFileSync(new URL(`../apps/mobile/assets/seed/${f}`, import.meta.url)));
const ashta = seed('ashta_bhairava.json');
const shortKeys = new Set([ashta.tradition]);
for (const b of ashta.items) {
  for (const k of ['varna', 'aim', 'nyasa', 'mudra', 'vishesha', 'caution', 'shlokaNote']) if (b[k]) shortKeys.add(b[k]);
  for (const f of b.forms) shortKeys.add(f[1]);
}
const asitanga = new Set();
const b = ashta.items[0];
for (const p of b.sadhana) for (const t of [p.h.replace(/^\d+\. /, ''), ...p.p]) asitanga.add(t);
for (const m of b.mantras) asitanga.add(m.label);

const missingLabels = {};
const out = { en: {}, hi: {}, kn: {}, ta: {} };
function add(lang, name, keys, values) {
  keys = [...keys];
  if (keys.length !== values.length) throw new Error(`${lang} ${name}: ${values.length} translations for ${keys.length} strings`);
  keys.forEach((k, i) => (out[lang][k] = values[i]));
}
for (const l of Object.keys(out)) add(l, 'short', shortKeys, short[l]);
for (const l of langs) {
  const a1 = await load(l, 'asitanga_1'), a2 = await load(l, 'asitanga_2');
  if (a1 && a2) add(l, 'asitanga', asitanga, [...a1, ...a2]);
}

// The ugra files hold only the strings that no earlier file has already translated.
const ugraFiles = { aghora: 'aghora', mahaghora: 'mahaghora', 'kali-bhairava': 'kali' };
const ugraKeys = {};
const seen = new Set(Object.keys(out.hi));
for (const u of seed('ugra.json').items) {
  const keys = new Set();
  const see = (t) => {
    if (seen.has(t)) return;
    t = t.replace(/^\d+\. (?=.)/, (m) => (t.includes('\n') ? m : ''));
    if (/[\u0C00-\u0C7F]/.test(t) && !seen.has(t)) keys.add(t);
  };
  for (const p of u.parts) [p.h, ...p.p].forEach(see);
  u.mantras.forEach((m) => see(m.label));
  keys.forEach((k) => seen.add(k));
  ugraKeys[u.id] = keys;
}
for (const l of langs) {
  for (const [id, keys] of Object.entries(ugraKeys)) {
    const values = await load(l, ugraFiles[id]);
    if (values) add(l, id, keys, values);
  }
}

// The other seven Bhairavas: run the Telugu template and its Hindi twin, and pair them up.
const directions = {
  hi: { 'ఆగ్నేయం': 'आग्नेय', 'దక్షిణం': 'दक्षिण', 'నైఋతి': 'नैऋत्य', 'పశ్చిమం': 'पश्चिम', 'వాయవ్యం': 'वायव्य', 'ఉత్తరం': 'उत्तर', 'ఈశాన్యం': 'ईशान' },
  en: { 'ఆగ్నేయం': 'south-east', 'దక్షిణం': 'south', 'నైఋతి': 'south-west', 'పశ్చిమం': 'west', 'వాయవ్యం': 'north-west', 'ఉత్తరం': 'north', 'ఈశాన్యం': 'north-east' },
  kn: { 'ఆగ్నేయం': 'ಆಗ್ನೇಯ', 'దక్షిణం': 'ದಕ್ಷಿಣ', 'నైఋతి': 'ನೈಋತ್ಯ', 'పశ్చిమం': 'ಪಶ್ಚಿಮ', 'వాయవ్యం': 'ವಾಯವ್ಯ', 'ఉత్తరం': 'ಉತ್ತರ', 'ఈశాన్యం': 'ಈಶಾನ್ಯ' },
  ta: { 'ఆగ్నేయం': 'தென்கிழக்கு', 'దక్షిణం': 'தெற்கு', 'నైఋతి': 'தென்மேற்கு', 'పశ్చిమం': 'மேற்கு', 'వాయవ్యం': 'வடமேற்கு', 'ఉత్తరం': 'வடக்கு', 'ఈశాన్యం': 'வடகிழக்கு' },
};
const names = {
  en: {
    ruru: ['Ruru Bhairava', 'Maheshwari'], chanda: ['Chanda Bhairava', 'Kaumari'], krodha: ['Krodha Bhairava', 'Vaishnavi'],
    unmatta: ['Unmatta Bhairava', 'Varahi'], kapala: ['Kapala Bhairava', 'Indrani'], bhishana: ['Bhishana Bhairava', 'Chamunda'],
    samhara: ['Samhara Bhairava', 'Mahalakshmi'],
  },
  kn: {
    ruru: ['ರುರು ಭೈರವ', 'ಮಾಹೇಶ್ವರಿ'], chanda: ['ಚಂಡ ಭೈರವ', 'ಕೌಮಾರಿ'], krodha: ['ಕ್ರೋಧ ಭೈರವ', 'ವೈಷ್ಣವಿ'],
    unmatta: ['ಉನ್ಮತ್ತ ಭೈರವ', 'ವಾರಾಹಿ'], kapala: ['ಕಪಾಲ ಭೈರವ', 'ಇಂದ್ರಾಣಿ'], bhishana: ['ಭೀಷಣ ಭೈರವ', 'ಚಾಮುಂಡಾ'],
    samhara: ['ಸಂಹಾರ ಭೈರವ', 'ಮಹಾಲಕ್ಷ್ಮೀ'],
  },
  ta: {
    ruru: ['ருரு பைரவர்', 'மாகேஸ்வரி'], chanda: ['சண்ட பைரவர்', 'கௌமாரி'], krodha: ['குரோத பைரவர்', 'வைஷ்ணவி'],
    unmatta: ['உன்மத்த பைரவர்', 'வாராஹி'], kapala: ['கபால பைரவர்', 'இந்திராணி'], bhishana: ['பீஷண பைரவர்', 'சாமுண்டா'],
    samhara: ['சம்ஹார பைரவர்', 'மகாலட்சுமி'],
  },
  hi: {
  ruru: ['रुरु भैरव', 'माहेश्वरी'], chanda: ['चण्ड भैरव', 'कौमारी'], krodha: ['क्रोध भैरव', 'वैष्णवी'],
  unmatta: ['उन्मत्त भैरव', 'वाराही'], kapala: ['कपाल भैरव', 'इन्द्राणी'], bhishana: ['भीषण भैरव', 'चामुण्डा'],
  samhara: ['संहार भैरव', 'महालक्ष्मी'],
} };
for (const l of langs) {
  const twin = await load(l, 'template');
  if (!twin) continue;
  for (const item of ashta.items.slice(1)) {
    if (!existsSync(new URL(`./i18n/${l}/${item.id}.mjs`, import.meta.url))) { console.log(l, 'not written yet:', item.id); continue; }
    const dirName = directions[l][item.direction];
    if (!dirName) throw new Error(l + ': direction ' + item.direction);
    const t = (await import(`./content/bhairavas/${item.id}.mjs`)).default;
    const c = (await import(`./i18n/${l}/${item.id}.mjs`)).default;
    const h = { who: names[l][item.id][0], shakti: names[l][item.id][1], dir: dirName };
    for (const k of ['vishesha', 'nyasa', 'mudra', 'aim']) h[k] = out[l][item[k]];
    const te = template(t, item);
    const tl = twin(c, t, item, h);
    if (te.length !== tl.length) throw new Error(`${l} ${item.id}: ${tl.length} parts for ${te.length}`);
    te.forEach((part, i) => {
      if (!tl[i]) return;
      if (part.p.length !== tl[i].p.length) throw new Error(`${l} ${item.id} "${part.h}": ${tl[i].p.length} paragraphs for ${part.p.length}`);
      out[l][part.h.replace(/^\d+\. /, '')] = tl[i].h;
      part.p.forEach((src, j) => {
        if (tl[i].p[j] !== null && /[\u0C00-\u0C7F]/.test(src)) out[l][src] = tl[i].p[j];
      });
    });
    for (const m of item.mantras) if (!(m.label in out[l])) (missingLabels[l] ??= new Set()).add(m.label);
  }
  if (!existsSync(new URL(`./i18n/${l}/labels.mjs`, import.meta.url))) { console.log(l, 'not written yet: labels'); continue; }
  const labels = (await import(`./i18n/${l}/labels.mjs`)).default;
  for (const label of missingLabels[l] ?? []) {
    if (!labels[label]) { console.log(l, 'no label for', label); continue; }
    out[l][label] = labels[label];
  }
}

const generalKeys = JSON.parse(readFileSync(new URL('./i18n/general_keys.json', import.meta.url)));
for (const l of langs) {
  const values = await load(l, 'general');
  if (values) add(l, 'general', generalKeys, values);
}

const dir = new URL('../apps/mobile/assets/i18n/', import.meta.url);
mkdirSync(dir, { recursive: true });
for (const [l, map] of Object.entries(out)) {
  writeFileSync(new URL(`${l}.json`, dir), JSON.stringify(map, null, 1));
  console.log(l, Object.keys(map).length);
}
