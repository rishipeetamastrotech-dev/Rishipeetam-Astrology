// Precomputes Krishna Ashtami (Kalashtami) dates for every Indian city of the Panchangam engine.
// Run:  node tools/export_kalashtami.mjs  (after bundling; see docs/BUILD_INSTRUCTIONS.md)
import { writeFileSync } from 'node:fs';
import { CITIES, addDays, computeDay, names } from '../../rishipeetam-panchangam/src';
import type { DayPanchang } from '../../rishipeetam-panchangam/src';

const FIRST = '2026-12-01';
const LAST = '2027-12-31';
const KRISHNA_ASHTAMI = 22; // tithi index 0..29
const te = names('te');
const out = process.argv[2];

const fmt = (d: Date, tz: string) => {
  const p = Object.fromEntries(
    new Intl.DateTimeFormat('en-CA', {
      timeZone: tz, year: 'numeric', month: '2-digit', day: '2-digit',
      hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
    }).formatToParts(d).map((x) => [x.type, x.value]),
  );
  return `${p.year}-${p.month}-${p.day} ${p.hour}:${p.minute}`;
};
const overlap = (a: { start: Date; end: Date }, b: { start: Date; end: Date }) =>
  Math.min(a.end.getTime(), b.end.getTime()) - Math.max(a.start.getTime(), b.start.getTime());

const STATE_TE: Record<string, string> = {
  Telangana: 'తెలంగాణ', 'Andhra Pradesh': 'ఆంధ్రప్రదేశ్', Karnataka: 'కర్ణాటక', 'Tamil Nadu': 'తమిళనాడు',
  Kerala: 'కేరళ', Maharashtra: 'మహారాష్ట్ర', Delhi: 'ఢిల్లీ', 'West Bengal': 'పశ్చిమ బెంగాల్', Gujarat: 'గుజరాత్',
  Rajasthan: 'రాజస్థాన్', 'Uttar Pradesh': 'ఉత్తరప్రదేశ్', Uttarakhand: 'ఉత్తరాఖండ్', Odisha: 'ఒడిశా',
  Chhattisgarh: 'ఛత్తీస్‌గఢ్', 'Madhya Pradesh': 'మధ్యప్రదేశ్', Bihar: 'బీహార్', Assam: 'అస్సాం',
  Chandigarh: 'చండీగఢ్', Goa: 'గోవా',
};

const cities = CITIES.filter((c) => c.tz === 'Asia/Kolkata');
const dates: Record<string, unknown[]> = {};
let lowest = Infinity, highest = 0;

for (const city of cities) {
  const days: DayPanchang[] = [];
  for (let d = addDays(FIRST, -3); d <= addDays(LAST, 3); d = addDays(d, 1)) {
    days.push(computeDay(d, city, { skipSlots: true }));
  }
  const spans = new Map<number, { start: Date; end: Date }>();
  for (const p of days) {
    for (const s of p.tithis) if (s.index === KRISHNA_ASHTAMI) spans.set(Math.round(s.start.getTime() / 60000), s);
  }
  const list: unknown[] = [];
  for (const span of [...spans.values()].sort((a, b) => a.start.getTime() - b.start.getTime())) {
    const hours = (span.end.getTime() - span.start.getTime()) / 3600000;
    lowest = Math.min(lowest, hours);
    highest = Math.max(highest, hours);
    // Rule: the day whose pradosha holds the most of the tithi; else its nishita; else the day it is at sunrise.
    const pick = (rule: 'pradosha' | 'nishita' | 'sunrise') => {
      let best: DayPanchang | null = null;
      let bestOv = 0;
      for (const p of days) {
        const ov = rule === 'sunrise'
          ? (p.sunrise >= span.start && p.sunrise < span.end ? 1 : 0)
          : overlap(span, p.kalam[rule]);
        if (ov > bestOv + 60000) { best = p; bestOv = ov; }
      }
      return best;
    };
    let rule: 'pradosha' | 'nishita' | 'sunrise' = 'pradosha';
    let p = pick('pradosha');
    if (!p) { rule = 'nishita'; p = pick('nishita'); }
    if (!p) { rule = 'sunrise'; p = pick('sunrise'); }
    if (!p || p.date < FIRST || p.date > LAST) continue;
    list.push({
      d: p.date,
      vara: te.vara(p.weekday),
      masa: te.masa(p.masa.index, p.masa.adhika),
      from: fmt(span.start, city.tz),
      to: fmt(span.end, city.tz),
      rule,
      // Amanta Kartika (the same month the northern purnimanta calendar calls Margashirsha).
      jayanti: p.masa.index === 7 && !p.masa.adhika,
    });
  }
  dates[city.id] = list;
}

writeFileSync(out, JSON.stringify({
  status: 'draft',
  generated: 'Rishipeetam Panchangam engine (drik ganita, Lahiri), amanta months',
  range: [FIRST, LAST],
  cities: cities.map((c) => ({
    id: c.id, name: c.name, te: c.te ?? c.name, state: c.state, stateTe: STATE_TE[c.state] ?? c.state,
  })),
  dates,
}));
console.log(`${cities.length} cities, tithi length ${lowest.toFixed(1)}–${highest.toFixed(1)} h`);
