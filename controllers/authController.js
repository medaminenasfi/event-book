const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const db = require('../models/db');
const { sendEmail } = require('../utils/mailer');
const { sendSmsOtp } = require('../utils/twilioClient');

const SALT_ROUNDS = 10;

async function register(req, res, next) {
  try {
    const { name, email, password, phone } = req.body;
    if (!email || !password) return res.status(400).json({ message: 'email and password required' });

    const existing = await db.query('SELECT id FROM users WHERE email=$1', [email]);
    if (existing.rowCount) return res.status(409).json({ message: 'email already registered' });

    const hashed = await bcrypt.hash(password, SALT_ROUNDS);
    const result = await db.query(
      'INSERT INTO users (name, email, password, phone, verified) VALUES ($1,$2,$3,$4,$5) RETURNING id,email',
      [name || null, email, hashed, phone || null, false]
    );

    const user = result.rows[0];

    // send welcome email (async)
    sendEmail({
      to: user.email,
      subject: 'Welcome to Eventify',
      text: `Welcome to Eventify, ${name || ''}`
    }).catch(console.error);

    // generate OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000); // 10 minutes
    await db.query('INSERT INTO otps (user_id, code, expires_at) VALUES ($1,$2,$3)', [user.id, otp, expiresAt]);

    if (phone) {
      sendSmsOtp(phone, `Your Eventify OTP is ${otp}`).catch(console.error);
    }

    res.status(201).json({ message: 'registered. please verify OTP sent to phone (if provided) or check email' });
  } catch (err) {
    next(err);
  }
}

async function login(req, res, next) {
  try {
    const { email, password } = req.body;
    if (!email || !password) return res.status(400).json({ message: 'email and password required' });

    const result = await db.query('SELECT id, password, verified FROM users WHERE email=$1', [email]);
    if (!result.rowCount) return res.status(401).json({ message: 'invalid credentials' });

    const user = result.rows[0];
    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(401).json({ message: 'invalid credentials' });

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.json({ token });
  } catch (err) {
    next(err);
  }
}

async function verifyOtp(req, res, next) {
  try {
    const { email, code } = req.body;
    if (!email || !code) return res.status(400).json({ message: 'email and code required' });

    const userRes = await db.query('SELECT id FROM users WHERE email=$1', [email]);
    if (!userRes.rowCount) return res.status(404).json({ message: 'user not found' });
    const userId = userRes.rows[0].id;

    const otpRes = await db.query('SELECT id, code, expires_at FROM otps WHERE user_id=$1 AND code=$2 ORDER BY created_at DESC LIMIT 1', [userId, code]);
    if (!otpRes.rowCount) return res.status(400).json({ message: 'invalid code' });

    const otp = otpRes.rows[0];
    if (new Date(otp.expires_at) < new Date()) return res.status(400).json({ message: 'otp expired' });

    await db.query('UPDATE users SET verified=true WHERE id=$1', [userId]);
    await db.query('DELETE FROM otps WHERE id=$1', [otp.id]);

    res.json({ message: 'verified' });
  } catch (err) {
    next(err);
  }
}

module.exports = { register, login, verifyOtp };
