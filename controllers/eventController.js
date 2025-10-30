const db = require('../models/db');

async function listEvents(req, res, next) {
  try {
    const result = await db.query('SELECT * FROM events ORDER BY start_time');
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
}

async function getEvent(req, res, next) {
  try {
    const { id } = req.params;
    const result = await db.query('SELECT * FROM events WHERE id=$1', [id]);
    if (!result.rowCount) return res.status(404).json({ message: 'not found' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
}

async function createEvent(req, res, next) {
  try {
    const { title, description, location, start_time, end_time, price, capacity } = req.body;

    // helper to coerce incoming values into JS Date objects or null
    function parseTimestamp(val) {
      if (val === undefined || val === null || val === '') return null;
      // already a Date
      if (val instanceof Date) return val;
      // numeric value (could be number or numeric string)
      if (typeof val === 'number' || (/^\d+$/.test(String(val)))) {
        let n = Number(val);
        // treat values that look like seconds (<= 1e10) as seconds -> convert to ms
        if (n < 1e11) n = n * 1000;
        const d = new Date(n);
        if (isNaN(d)) return null;
        return d;
      }
      // attempt to parse ISO / human-readable string
      const d = new Date(String(val));
      if (isNaN(d)) return null;
      return d;
    }

    const start = parseTimestamp(start_time);
    const end = parseTimestamp(end_time);

    if (start_time && !start) return res.status(400).json({ message: 'invalid start_time' });
    if (end_time && !end) return res.status(400).json({ message: 'invalid end_time' });

    const result = await db.query(
      'INSERT INTO events (title, description, location, start_time, end_time, price, capacity) VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING *',
      [title, description, location, start, end, price || 0, capacity || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    next(err);
  }
}

async function updateEvent(req, res, next) {
  try {
    const { id } = req.params;
    const fields = req.body;
    const keys = Object.keys(fields);
    if (!keys.length) return res.status(400).json({ message: 'no fields' });

    // reuse parsing logic for timestamps: accept numeric (seconds or ms) or ISO strings
    function parseTimestamp(val) {
      if (val === undefined || val === null || val === '') return null;
      if (val instanceof Date) return val;
      if (typeof val === 'number' || (/^\d+$/.test(String(val)))) {
        let n = Number(val);
        if (n < 1e11) n = n * 1000;
        const d = new Date(n);
        if (isNaN(d)) return null;
        return d;
      }
      const d = new Date(String(val));
      if (isNaN(d)) return null;
      return d;
    }

    // coerce known timestamp fields
    if (fields.start_time !== undefined) {
      const parsed = parseTimestamp(fields.start_time);
      if (fields.start_time && !parsed) return res.status(400).json({ message: 'invalid start_time' });
      fields.start_time = parsed;
    }
    if (fields.end_time !== undefined) {
      const parsed = parseTimestamp(fields.end_time);
      if (fields.end_time && !parsed) return res.status(400).json({ message: 'invalid end_time' });
      fields.end_time = parsed;
    }

    const set = keys.map((k, i) => `${k}=$${i + 1}`).join(', ');
    const values = keys.map((k) => fields[k]);
    values.push(id);

    const result = await db.query(`UPDATE events SET ${set} WHERE id=$${values.length} RETURNING *`, values);
    if (!result.rowCount) return res.status(404).json({ message: 'not found' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
}

async function deleteEvent(req, res, next) {
  try {
    const { id } = req.params;
    await db.query('DELETE FROM events WHERE id=$1', [id]);
    res.status(204).end();
  } catch (err) {
    next(err);
  }
}

module.exports = { listEvents, getEvent, createEvent, updateEvent, deleteEvent };
