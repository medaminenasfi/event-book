const db = require('../models/db');
const stripe = require('../utils/stripeClient');

// purchase: creates a PaymentIntent and a pending ticket record
async function purchaseTicket(req, res, next) {
  try {
    const { event_id, quantity = 1 } = req.body;
    const userId = req.user.id;
    if (!event_id) return res.status(400).json({ message: 'event_id required' });

    const ev = await db.query('SELECT id, price, capacity FROM events WHERE id=$1', [event_id]);
    if (!ev.rowCount) return res.status(404).json({ message: 'event not found' });

    const event = ev.rows[0];
    const amount = Math.round((event.price || 0) * 100) * quantity; // cents

    // create stripe paymentIntent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount,
      currency: 'usd',
      metadata: { userId, event_id, quantity }
    });

    // create a pending ticket record
    const t = await db.query(
      'INSERT INTO tickets (user_id, event_id, quantity, status, payment_intent_id) VALUES ($1,$2,$3,$4,$5) RETURNING *',
      [userId, event_id, quantity, 'pending', paymentIntent.id]
    );

    res.json({ client_secret: paymentIntent.client_secret, ticket: t.rows[0] });
  } catch (err) {
    next(err);
  }
}

// confirmPurchase: call this after client confirms the payment (server-side check)
async function confirmPurchase(req, res, next) {
  try {
    const { payment_intent_id } = req.body;
    const userId = req.user.id;
    if (!payment_intent_id) return res.status(400).json({ message: 'payment_intent_id required' });

    const pi = await stripe.paymentIntents.retrieve(payment_intent_id);
    if (!pi) return res.status(404).json({ message: 'payment intent not found' });

    if (pi.status !== 'succeeded') return res.status(400).json({ message: 'payment not completed' });

    // find the pending ticket
    const tRes = await db.query('SELECT * FROM tickets WHERE payment_intent_id=$1 AND user_id=$2 AND status=$3', [payment_intent_id, userId, 'pending']);
    if (!tRes.rowCount) return res.status(404).json({ message: 'pending ticket not found' });

    const ticket = tRes.rows[0];

    await db.query('UPDATE tickets SET status=$1, purchased_at=NOW() WHERE id=$2', ['purchased', ticket.id]);

    res.json({ message: 'ticket purchased', ticketId: ticket.id });
  } catch (err) {
    next(err);
  }
}

async function listUserTickets(req, res, next) {
  try {
    const userId = req.user.id;
    const result = await db.query('SELECT t.*, e.title, e.start_time FROM tickets t LEFT JOIN events e ON e.id=t.event_id WHERE t.user_id=$1 ORDER BY t.created_at DESC', [userId]);
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
}

module.exports = { purchaseTicket, confirmPurchase, listUserTickets, quickPurchase };

// quickPurchase: create a purchased ticket without Stripe (dev/testing)
async function quickPurchase(req, res, next) {
  try {
    // Allow quickPurchase in non-production or when explicitly enabled via env var
    if (process.env.NODE_ENV === 'production' && process.env.ENABLE_QUICK_PURCHASE !== 'true') {
      return res.status(403).json({ message: 'quick purchase disabled' });
    }
    const { event_id, quantity = 1 } = req.body;
    const userId = req.user.id;
    if (!event_id) return res.status(400).json({ message: 'event_id required' });

    const ev = await db.query('SELECT id, price FROM events WHERE id=$1', [event_id]);
    if (!ev.rowCount) return res.status(404).json({ message: 'event not found' });

    // create purchased ticket directly
    const t = await db.query(
      'INSERT INTO tickets (user_id, event_id, quantity, status, purchased_at) VALUES ($1,$2,$3,$4,NOW()) RETURNING *',
      [userId, event_id, quantity, 'purchased']
    );

    res.json({ message: 'ticket purchased (quick)', ticket: t.rows[0] });
  } catch (err) {
    next(err);
  }
}
