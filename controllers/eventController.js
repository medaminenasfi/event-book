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
    const result = await db.query(
      'INSERT INTO events (title, description, location, start_time, end_time, price, capacity) VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING *',
      [title, description, location, start_time, end_time, price || 0, capacity || null]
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
