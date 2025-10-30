# Eventify - Backend

This repository contains a Node.js + Express backend for Eventify — an event booking and management platform.

Features
- Express routes for auth, events, tickets
- PostgreSQL via `pg`
- JWT authentication
- bcrypt password hashing
- Stripe integration for payments
- Nodemailer for emails
- Twilio for SMS OTP

Quickstart

1. Copy `.env.example` to `.env` and fill values.
2. Create the database and run `sql/schema.sql` to create tables.
3. Install dependencies:

```powershell
npm install
```

4. Run in development:

```powershell
npm run dev
```

Notes
- The `/api/auth/register` endpoint will insert a user and create an OTP. If `TWILIO_*` is configured the OTP will be sent via SMS.
- The `/api/tickets/purchase` creates a Stripe PaymentIntent and a pending ticket record. After the client completes payment, call `/api/tickets/confirm` with `payment_intent_id` to finalize purchase.
- For production you should implement Stripe webhooks for robust payment confirmation.

Security
- Keep your `JWT_SECRET`, `STRIPE_SECRET_KEY`, and SMTP/Twilio credentials secret.
