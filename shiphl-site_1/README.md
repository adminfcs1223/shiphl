# shiphl. — site + salesdesk CRM

Static site (Netlify) + Supabase backend. No build step.

| Page | What it is |
|---|---|
| `index.html` | Landing page |
| `network.html` | Warehouse network |
| `dashboard.html` | shiphl.dashboard product page |
| `book.html` | Calendar-first "Book a free consultation" — writes leads to Supabase (+ Netlify Forms backup) |
| `crm.html` | **salesdesk** — team sign-in, live pipeline board, drag between stages, assign reps, notes, realtime |

## Already set up (done 2026-08-24)

- **Supabase project `shiphl`** (`poxlczzkpztmoiixyrth`, us-east-1) — schema in `supabase/schema.sql` is applied: `leads`, `reps`, `team_members` tables, row-level security, realtime on `leads`.
- **Keys** are already pasted into `js/config.js` (the publishable key is safe to be public — RLS protects the data).
- **Netlify site `shiphl`** → https://shiphl.netlify.app (team: derekh@fcsshipping.com)

## To finish going live

1. **Deploy the files** — either:
   - **Drag-and-drop:** app.netlify.com → shiphl → *Deploys* → drag this folder (or the zip) onto the page. Live in ~10 seconds. Or:
   - **GitHub (recommended for updates):** create a repo, push these files, then Netlify → shiphl → *Site configuration* → *Build & deploy* → *Link repository*. Every push auto-deploys.
2. **Create team logins** — Supabase → Authentication → Users → *Add user* (email + password) for each salesman.
3. **Allow those emails into the CRM** — Supabase → SQL Editor:
   `insert into public.team_members (email) values ('rep@yourco.com');`
   (Your two emails are already in.)
4. **Name your reps** — Supabase → Table Editor → `reps` → rename "Sales Rep 1–4", or add/remove rows.
5. **Optional hardening** — Supabase → Authentication → Sign In / Up → disable public sign-ups. (Even enabled, non-team accounts can see nothing.)
6. **Optional backup capture** — Netlify → shiphl → Forms → enable, to also collect bookings as form submissions with email notifications.

## How the lead flow works

Visitor books on `book.html` → row lands in `leads` (stage **new**) → `crm.html` board updates in realtime → team drags the card through *Contacted → Consultation booked → Proposal → Won*, assigns a rep (or ⚡ round-robin), and logs notes. All CRM access requires a Supabase login **and** membership in `team_members`.

## Demo mode

Blank out `js/config.js` and the site still works: CRM shows sample data (nothing persists), bookings fall back to Netlify Forms.
