import { db } from '../config/supabase.js';

/** Add an in-app notification. Never fails the request that calls it. */
export async function notify(userId, title, body, category, data = {}) {
  const { error } = await db.from('app_notifications').insert({ user_id: userId, title, body, category, data });
  if (error) console.warn('notify failed:', error.message);
}
