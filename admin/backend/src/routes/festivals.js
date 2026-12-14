// Festival greetings shown on the customer app's Home screen.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { cleanText, requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';

const router = express.Router();
const FESTIVAL = 'id, name, greeting, message, emoji, theme, art, starts_on, ends_on, is_active, updated_at';
/** Pictures bundled in the app (passwala/assets/festivals/<key>.png). */
export const ART = ['diwali', 'uttarayan', 'holi', 'navratri', 'janmashtami', 'ganesh', 'raksha', 'republic', 'independence',
  'vasant', 'shivratri', 'ramnavami', 'gandhi', 'dussehra', 'dhanteras', 'saalmubarak', 'bhaidooj', 'christmas', 'newyear', 'celebrate'];
export const THEMES = ['saffron', 'marigold', 'rose', 'royal', 'leaf', 'sky', 'tricolour'];
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

const indianToday = () => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(new Date());

/** The table is missing until festivals.sql has been run in Supabase. */
function checkTable(result) {
  if (result.error && ['PGRST205', '42P01'].includes(result.error.code)) {
    fail(503, 'Festivals are not set up yet. Run passwala/backend/database/festivals.sql in Supabase.');
  }
  if (result.error && ['42703', 'PGRST204'].includes(result.error.code)) {
    fail(503, 'Festival pictures need the new festivals.sql. Run passwala/backend/database/festivals.sql in Supabase again.');
  }
  return check(result);
}

function validDate(value, label) {
  if (typeof value !== 'string' || !DATE_RE.test(value)) fail(400, `Choose the ${label} date.`);
  const d = new Date(`${value}T00:00:00Z`);
  if (Number.isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== value) fail(400, `The ${label} date is not a real date.`);
  return value;
}

function festivalPatch(b, current) {
  const out = {};
  if (!current || b.name !== undefined) {
    const name = cleanText(b.name, 60);
    if (!name || name.length < 2) fail(400, 'Enter the festival name.');
    out.name = name;
  }
  if (!current || b.greeting !== undefined) {
    const greeting = cleanText(b.greeting, 60);
    if (!greeting || greeting.length < 2) fail(400, 'Enter the greeting, e.g. Happy Diwali.');
    out.greeting = greeting;
  }
  if (b.message !== undefined) out.message = cleanText(b.message, 200) || '';
  if (b.emoji !== undefined) {
    const emoji = String(b.emoji ?? '').trim();
    if (!emoji || [...emoji].length > 4 || /[<>"'`\w]/.test(emoji)) fail(400, 'Pick one emoji, e.g. 🪔.');
    out.emoji = emoji;
  }
  if (b.theme !== undefined) {
    if (!THEMES.includes(b.theme)) fail(400, 'Pick a colour.');
    out.theme = b.theme;
  }
  if (!current || b.startsOn !== undefined) out.starts_on = validDate(b.startsOn, 'start');
  if (!current || b.endsOn !== undefined) out.ends_on = validDate(b.endsOn ?? b.startsOn, 'end');
  const start = out.starts_on ?? current?.starts_on;
  const end = out.ends_on ?? current?.ends_on;
  if (end < start) fail(400, 'The end date must be on or after the start date.');
  if ((new Date(end) - new Date(start)) / 86400000 > 15) fail(400, 'A festival can last at most 16 days.');
  if (b.art !== undefined) {
    if (b.art !== null && b.art !== '' && !ART.includes(b.art)) fail(400, 'Pick one of the pictures.');
    out.art = b.art || null;
  }
  if (typeof b.isActive === 'boolean') out.is_active = b.isActive;
  return out;
}

router.get('/festivals', handle(async (req, res) => {
  const today = indianToday();
  const when = String(req.query.when || 'upcoming');
  let q = db.from('app_festivals').select(FESTIVAL);
  if (when === 'past') q = q.lt('ends_on', today).order('starts_on', { ascending: false });
  else if (when === 'all') q = q.order('starts_on', { ascending: true });
  else q = q.gte('ends_on', today).order('starts_on', { ascending: true });
  res.json({ success: true, today, festivals: checkTable(await q.limit(200)) });
}));

router.post('/festivals', handle(async (req, res) => {
  const row = checkDuplicate(await db.from('app_festivals').insert(festivalPatch(req.body ?? {}, null)).select(FESTIVAL).single());
  await audit(req, 'add_festival', 'festival', row.id, { name: row.name, startsOn: row.starts_on });
  res.json({ success: true, festival: row });
}));

router.patch('/festivals/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Festival');
  const current = checkTable(await db.from('app_festivals').select(FESTIVAL).eq('id', id).maybeSingle());
  if (!current) fail(404, 'Festival not found.');
  const patch = festivalPatch(req.body ?? {}, current);
  if (!Object.keys(patch).length) fail(400, 'Nothing to change.');
  const row = checkDuplicate(await db.from('app_festivals').update(patch).eq('id', id).select(FESTIVAL).single());
  await audit(req, 'update_festival', 'festival', id, patch);
  res.json({ success: true, festival: row });
}));

router.delete('/festivals/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Festival');
  const row = checkTable(await db.from('app_festivals').delete().eq('id', id).select('id, name, starts_on').maybeSingle());
  if (!row) fail(404, 'Festival not found.');
  await audit(req, 'delete_festival', 'festival', id, row);
  res.json({ success: true });
}));

function checkDuplicate(result) {
  if (result.error?.code === '23505') fail(409, 'This festival is already added for that date.');
  return checkTable(result);
}

export default router;
