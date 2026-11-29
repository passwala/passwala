import express from 'express';
import { sendWhatsAppOTP } from '../utils/whatsapp.js';
import supabase from '../supabase.js';

const router = express.Router();

// In-memory OTP store: { phone: { otp, expiresAt, attempts } }
const otpStore = new Map();

function generateOTP() {
  return Math.floor(100000 + Math.random() * 900000).toString(); // 6-digit
}

// POST /api/auth/send-otp
router.post('/send-otp', async (req, res) => {
  try {
    const { phone } = req.body;
    if (!phone) return res.status(400).json({ success: false, error: 'Phone number is required' });

    const clean = phone.replace(/\D/g, '');
    if (clean.length < 10) return res.status(400).json({ success: false, error: 'Invalid phone number' });

    // Rate limit: max 1 OTP per 60 seconds per number
    const existing = otpStore.get(clean);
    if (existing && Date.now() < existing.expiresAt - 4 * 60 * 1000) {
      return res.status(429).json({ success: false, error: 'Please wait before requesting a new OTP' });
    }

    const otp = generateOTP();
    otpStore.set(clean, { otp, expiresAt: Date.now() + 5 * 60 * 1000, attempts: 0 });

    const result = await sendWhatsAppOTP(clean, otp);
    console.log(`📲 OTP sent to ${clean} via ${result.provider}`);

    // In mock mode (dev only), return otp for local convenience; NEVER in production
    const responsePayload = { success: true, provider: result.provider };
    if (result.provider === 'mock' && process.env.NODE_ENV !== 'production') {
      responsePayload.otp = result.otp;
    }
    return res.json(responsePayload);

  } catch (err) {
    console.error('Send OTP error:', err.message);
    return res.status(500).json({ success: false, error: err.message || 'Failed to send OTP' });
  }
});

// POST /api/auth/verify-otp
router.post('/verify-otp', async (req, res) => {
  try {
    const { phone, otp } = req.body;
    if (!phone || !otp) return res.status(400).json({ success: false, error: 'Phone and OTP are required' });

    const clean = phone.replace(/\D/g, '');
    const record = otpStore.get(clean);

    if (!record) return res.status(400).json({ success: false, error: 'No OTP found. Please request a new one.' });
    if (Date.now() > record.expiresAt) {
      otpStore.delete(clean);
      return res.status(400).json({ success: false, error: 'OTP expired. Please request a new one.' });
    }

    record.attempts = (record.attempts || 0) + 1;
    if (record.attempts > 5) {
      otpStore.delete(clean);
      return res.status(429).json({ success: false, error: 'Too many attempts. Please request a new OTP.' });
    }

    if (record.otp !== otp.trim()) {
      return res.status(400).json({ success: false, error: 'Incorrect OTP. Please try again.' });
    }

    // OTP verified — clear it
    otpStore.delete(clean);

    let user = null;
    try {
      const uid = `phone-${clean}`;
      const { data: existingUser } = await supabase
        .from('users')
        .select('*')
        .or(`phone.eq.${clean},phone.eq.+91${clean}`)
        .maybeSingle();

      if (existingUser) {
        user = existingUser;
      } else {
        const { data: newUser, error: insertErr } = await supabase
          .from('users')
          .insert([{
            uid,
            phone: clean,
            full_name: `User ${clean.slice(-4)}`,
            role: 'BUYER'
          }])
          .select()
          .maybeSingle();
        if (!insertErr && newUser) {
          user = newUser;
        }
      }
    } catch (dbErr) {
      console.warn('DB lookup/create fallback in verify-otp:', dbErr.message);
    }

    const userPayload = {
      id: user?.id || `usr_${clean}`,
      uid: user?.uid || `phone-${clean}`,
      phone: `+91${clean}`,
      phoneNumber: `+91${clean}`,
      name: user?.full_name || `User ${clean.slice(-4)}`,
      displayName: user?.full_name || `User ${clean.slice(-4)}`,
      role: user?.role || 'BUYER',
      email: user?.email || null,
      wallet_balance: user?.wallet_balance || 0,
    };

    return res.json({ success: true, phone: clean, user: userPayload });

  } catch (err) {
    console.error('Verify OTP error:', err.message);
    return res.status(500).json({ success: false, error: 'Verification failed' });
  }
});

export default router;
