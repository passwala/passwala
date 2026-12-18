// Reads a bank "credited" SMS and finds the UPI payment it belongs to.
// The SMS text comes from an SMS-forwarder app on the owner's phone.

/** { amount, utr } from a bank SMS, or null when it is not a credit. */
export function parseBankSms(text) {
  const t = String(text || '').replace(/\s+/g, ' ');
  if (!/\b(credited|received|deposited|cr)\b/i.test(t)) return null;
  if (/\b(debited|withdrawn|sent)\b/i.test(t) && !/\bcredited\b/i.test(t)) return null;
  const a = t.match(/(?:rs\.?|inr|₹)\s*([\d,]+(?:\.\d{1,2})?)/i);
  if (!a) return null;
  const amount = Math.round(parseFloat(a[1].replace(/,/g, '')) * 100) / 100;
  if (!(amount > 0)) return null;
  const u = t.match(/(?:upi|ref(?:erence)?|utr|rrn)[^\d]{0,20}(\d{12})\b/i) || t.match(/\b(\d{12})\b/);
  return { amount, utr: u ? u[1] : null };
}
