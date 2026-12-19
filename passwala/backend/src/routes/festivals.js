// Festival greeting for the Home screen. Public: no login needed.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, handle } from '../lib/http.js';

const router = express.Router();
const COLUMNS = 'id, name, greeting, message, emoji, theme, starts_on, ends_on';

/** Today's date in India, as YYYY-MM-DD. */
export function indianToday(now = new Date()) {
  return new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(now);
}

const todays = (columns, today) => db.from('app_festivals').select(columns)
  .eq('is_active', true).lte('starts_on', today).gte('ends_on', today)
  // The festival that started last is the most specific one for today
  // (Gandhi Jayanti during Navratri).
  .order('starts_on', { ascending: false }).limit(3);

router.get('/festivals/today', handle(async (req, res) => {
  const today = indianToday();
  let result = await todays(`${COLUMNS}, art`, today);
  // main_database.sql not run yet: no greeting, the app carries on.
  if (result.error && ['PGRST205', '42P01'].includes(result.error.code)) {
    return res.json({ success: true, today, festivals: [] });
  }
  // Older main_database.sql without the picture column: greet without pictures.
  if (result.error && ['42703', 'PGRST204'].includes(result.error.code)) {
    result = await todays(COLUMNS, today);
  }
  res.json({ success: true, today, festivals: check(result) });
}));

export default router;
