/**
 * scripts/seedAdmin.js
 * Usage: node scripts/seedAdmin.js admin@example.com adminpass
 * Creates a verified user (admin) in the users table with a bcrypt-hashed password.
 */
require('dotenv').config();
const bcrypt = require('bcrypt');
const path = require('path');

// models/db is located at ../models/db when this script is in scripts/
const db = require(path.join(__dirname, '..', 'models', 'db'));

async function seed(email, password, name = 'Admin') {
  try {
    // check existing
    const ex = await db.query('SELECT id FROM users WHERE email=$1', [email]);
    if (ex.rowCount) {
      console.log('Admin already exists:', email);
      process.exit(0);
    }

    const hashed = await bcrypt.hash(password, 10);
    const q = 'INSERT INTO users (name, email, password, verified) VALUES ($1,$2,$3,$4) RETURNING id, email';
    const r = await db.query(q, [name, email, hashed, true]);
    console.log('Inserted admin:', r.rows[0]);
    process.exit(0);
  } catch (err) {
    if (err && err.code === '23505') {
      console.error('A user with that email already exists.');
    } else {
      console.error('Error inserting admin:', err.message || err);
    }
    process.exit(1);
  }
}

const email = process.argv[2] || 'admin@example.com';
const password = process.argv[3] || 'adminpass';
seed(email, password);
