// WhatsApp to the admin alert numbers when a business submits its profile,
// with a one-tap approve link (admin/backend/src/routes/approve-link.js).
// Needs ADMIN_PUBLIC_URL (the admin server's address) and
// ADMIN_APPROVAL_SECRET (the same value as on the admin server).
// The alert numbers are the ones saved in the admin panel (Settings).
import { db } from '../config/supabase.js';
import { approvalLinksEnabled, createApprovalToken } from '../lib/approval-link.js';
import { sendWhatsAppMessage } from './whatsapp.js';

async function alertPhones() {
  if (!db) return [];
  const { data } = await db.from('app_settings').select('value').eq('key', 'admin_security').maybeSingle();
  return Array.isArray(data?.value?.alertPhones) ? data.value.alertPhones.filter(Boolean) : [];
}

/** Sends the approval message for a submitted vendor row. Never throws. */
export async function alertAdminsOfSubmission(vendor) {
  try {
    const base = (process.env.ADMIN_PUBLIC_URL || '').replace(/\/+$/, '');
    if (!base || !approvalLinksEnabled() || !vendor?.id || !vendor.submitted_at) return { sent: 0 };
    const token = createApprovalToken(vendor.id, vendor.submitted_at);
    const phones = await alertPhones();
    if (!token || !phones.length) return { sent: 0 };
    const text = [
      'New business waiting for approval',
      `${vendor.business_name || 'Business'} • ${vendor.vendor_type || ''} • ${vendor.city || ''}`.replace(/\s•\s$/, ''),
      `Approve: ${base}/approve/vendor?t=${token}`,
      'The link works for 24 hours.',
    ].join('\n');
    let sent = 0;
    for (const phone of phones) {
      try { await sendWhatsAppMessage(phone, text); sent++; } catch { /* try the next number */ }
    }
    return { sent };
  } catch (e) {
    console.error('Approval alert failed:', e?.message || e);
    return { sent: 0 };
  }
}

/** WhatsApp a plain text line to the admin alert numbers. Never throws. */
export async function alertAdminsText(text) {
  try {
    const phones = await alertPhones();
    for (const phone of phones) {
      try { await sendWhatsAppMessage(phone, text); } catch { /* try the next number */ }
    }
  } catch (e) {
    console.error('Admin alert failed:', e?.message || e);
  }
}
