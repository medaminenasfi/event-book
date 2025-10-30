const db = require('../models/db');

async function stats(req, res, next) {
  try {
    // total users
    const usersRes = await db.query('SELECT COUNT(*)::int as count FROM users');
    const users = usersRes.rows[0].count;

    // tickets sold (purchased)
    const ticketsRes = await db.query("SELECT COUNT(*)::int as count FROM tickets WHERE status='purchased'");
    const tickets = ticketsRes.rows[0].count;

    // revenue: sum of ticket quantity * event price for purchased tickets
    const revenueRes = await db.query(
      `SELECT COALESCE(SUM((t.quantity::numeric) * (e.price::numeric)),0)::numeric AS revenue
       FROM tickets t
       JOIN events e ON e.id = t.event_id
       WHERE t.status = 'purchased'`
    );
    const revenue = revenueRes.rows[0].revenue || 0;

    res.json({ users, tickets, revenue });
  } catch (err) {
    next(err);
  }
}

async function users(req, res, next) {
  try {
    const result = await db.query(
      `SELECT u.id, u.email, u.name, u.verified, COUNT(t.id) as tickets_count
       FROM users u
       LEFT JOIN tickets t ON t.user_id = u.id
       GROUP BY u.id ORDER BY u.id DESC`);
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
}

module.exports = { stats, users };

async function dbcheck(req, res, next) {
  try {
    const r = await db.query('SELECT 1 as ok');
    res.json({ ok: true, rows: r.rows });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
}

// keep named exports in CommonJS style
module.exports = { stats, users, dbcheck };
