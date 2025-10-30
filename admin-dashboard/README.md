# Eventify Admin Dashboard

This is a Vite + React admin dashboard for Eventify.

Quick start

1. Install dependencies

```bash
cd admin-dashboard
npm install
```

2. Run dev server

```bash
npm run dev
```

Notes
- The app expects an admin API at `VITE_API_BASE` (see `.env.example`).
- Endpoints used (examples):
  - `POST /api/admin/login` returns { token }
  - `GET /api/admin/stats` returns { users, tickets, revenue }
  - `GET /api/events` admin events list
  - `DELETE /api/events/:id` delete event
  - `GET /api/admin/users` users list with tickets_count

Tailwind
- Tailwind is already configured. If styles don't appear, ensure you run `npm install` and restart the dev server.
