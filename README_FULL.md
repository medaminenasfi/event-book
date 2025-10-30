# Eventify (Event-book)

Full-stack event booking platform: Node.js + Express backend, React admin dashboard, and a Flutter app (mobile & web).

This README provides an overview of each component, how to run them locally, key environment variables, API endpoints, and troubleshooting tips.

Contents
- Backend (Node.js/Express)
- Admin dashboard (React)
- Flutter app (flutter_eventify)
- Database schema and migrations
- Running locally
- API reference (high level)
- Troubleshooting & notes

---

## Backend (Node.js + Express)

Location: repository root

Tech highlights:
- Express routes for auth, events, tickets
- PostgreSQL via `pg`
- JWT authentication
- bcrypt password hashing
- Stripe integration for payments (PaymentIntent flow)
- Nodemailer (SMTP) and Twilio optional integrations

Key files:
- `controllers/` - route handlers (events, tickets, auth, admin)
- `routes/` - route definitions
- `models/db.js` - Postgres pool
- `sql/schema.sql` - DB schema

Important environment variables (add to `.env`):

- PORT - server port (e.g. 3000)
- DATABASE_URL - Postgres connection string
- JWT_SECRET - secret for signing JWTs
- STRIPE_SECRET_KEY - Stripe secret key (for payments)
- STRIPE_WEBHOOK_SECRET - (optional) webhook secret for production
- SMTP_HOST / SMTP_PORT / SMTP_USER / SMTP_PASS - for emails (optional)
- TWILIO_SID / TWILIO_TOKEN / TWILIO_FROM - for SMS OTP (optional)
- ENABLE_QUICK_PURCHASE - when `true`, enables a dev-only endpoint to create purchased tickets without Stripe (use with caution)

Run locally (PowerShell):

```powershell
copy .env.example .env
# edit .env
npm install
npm run dev
```

Notes:
- Database schema: run `psql < sql/schema.sql` or execute statements in your DB client.
- The backend will validate and coerce incoming `start_time`/`end_time` values (accepts ISO strings or numeric timestamps) to avoid Postgres timestamp parse errors.

---

## Admin dashboard (React)

Location: `admin-dashboard/`

Tech: React (Vite), Tailwind (optional). This is the admin UI used to create events, view users, and view admin stats (tickets sold, revenue).

Run locally (from `admin-dashboard`):

```powershell
cd admin-dashboard
npm install
npm run dev
```

Notes:
- The admin UI talks to the same backend API. Make sure `API_BASE_URL` (if present) or relative proxy is configured to reach the backend.
- Admin endpoints require a valid JWT token stored in `localStorage` by the admin login flow.

---

## Flutter app (flutter_eventify)

Location: `flutter_eventify/`

Tech: Flutter (mobile + web), packages: `http`, `shared_preferences`, `flutter_stripe` (init guarded for web), provider/state management is optional.

Run locally:

```powershell
cd flutter_eventify
flutter pub get
flutter run -d chrome   # or -d windows, -d android, etc.
```

Key behaviors and implementation notes:
- The app auto-detects the backend URL: on web it uses `localhost`, on Android emulator it uses `10.0.2.2` (unless configured otherwise).
- Local quick booking: users can "Quick Book" without completing Stripe payment; tickets are saved to `SharedPreferences` under the key `local_tickets` and include `event_id` so they can sync later.
- Sync: `ApiService.syncLocalTickets()` attempts to push locally saved tickets to the server once the user logs in or when the app starts (if a token is present).
- Auth: registration and login are simplified — OTP is removed; registration auto-logs the user in and saves `token`, `user_email`, and `user_name` to `SharedPreferences`.
- Tickets saved locally will not affect admin revenue until synced to the server or created via the (dev-only) quick-purchase endpoint.

SharedPreferences keys used by the app:
- `token` - JWT token
- `user_email` - email
- `user_name` - display name
- `local_tickets` - JSON array of locally saved tickets

---

## Database schema

See `sql/schema.sql` for the full schema. Main tables:
- `users` - id, name, email, password_hash, created_at
- `events` - id, title, description, price, start_time, end_time, capacity, image_url, created_at
- `tickets` - id, user_id (nullable for local saves), event_id, quantity, status ('pending'|'purchased'|'cancelled'), purchased_at, created_at

Admin revenue and tickets sold are calculated from `tickets` rows with `status = 'purchased'` joined to `events` to multiply `quantity * event.price`.

---

## API (high-level)

Authentication
- POST /api/auth/register { name, email, password } -> registers user (auto-login flow)
- POST /api/auth/login { email, password } -> returns JWT token

Events
- GET /api/events -> list events
- POST /api/events (admin) -> create event (requires JWT + admin privileges)
- PUT /api/events/:id (admin) -> update event (timestamps are validated/coerced)

Tickets / Payments
- POST /api/tickets/purchase -> starts Stripe PaymentIntent and creates a pending ticket
- POST /api/tickets/confirm -> confirm payment (by payment_intent_id) and mark ticket as purchased
- POST /api/tickets/quick-purchase -> dev-only endpoint that immediately creates a purchased ticket (guarded by ENABLE_QUICK_PURCHASE or only in development)
- GET /api/tickets -> list user tickets (requires JWT)

Admin
- GET /api/admin/stats -> returns counts: users, tickets sold, revenue (requires admin JWT)

---

## Troubleshooting & common issues

- Postgres timestamp parse errors when creating/updating events: the backend now normalizes `start_time`/`end_time` to Date objects. If you still see errors, ensure the client sends ISO strings or numeric timestamps.
- `missing token` (401): most write endpoints require an Authorization header with `Bearer <token>`. Use the login endpoint to obtain a token.
- Flutter web compile errors referencing `firebase_messaging_web` or JS interop: the project removes automatic Firebase init for web by default. If you re-add Firebase, follow FlutterFire docs and add the correct web setup.
- Admin revenue not updating: ensure the ticket was created with `status='purchased'` on the server. Local-only bookings will not affect admin stats until synced or created server-side.

---

## Development tips

- Use the dev-only quick-purchase endpoint to create purchased tickets for testing admin revenue. This endpoint is gated by `ENABLE_QUICK_PURCHASE` and should not be enabled in production unless you understand the implications.
- When running the Flutter app on Android emulators, the backend host should be `10.0.2.2`; on web use `localhost`.
- Keep secrets out of version control. Use `.env` for backend and platform-specific secure stores for production.

---

## Testing and validation

- Backend unit/integration tests: not included by default. Consider adding tests for controllers and DB queries.
- Manual checks:
  - Register/login from Flutter app and confirm token saved in `SharedPreferences`.
  - Create an event from Admin dashboard and verify it appears in the Flutter app.
  - Use Quick Book in the app, then login and call sync; verify the ticket appears in `/api/tickets` and admin stats update (or use quick-purchase for dev testing).

---

If you'd like, I can:
- Add a dedicated `README` inside `admin-dashboard/` and `flutter_eventify/` with their own run instructions and troubleshooting.
- Create minimal integration tests for the backend routes most frequently used by the app.
- Add a small Postman collection / HTTPie script to exercise key endpoints.

Pull requests and contributions are welcome — open an issue or PR describing the change.
