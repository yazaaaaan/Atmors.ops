# Atmors Ops

Our internal ops tool. Daily planning, tasks, approvals, end-of-day reports, leads, meetings and content, all in one place.

Built with Next.js and Supabase.

## Run it locally

You'll need Node 20.9+.

```bash
npm ci
cp .env.example .env.local   # add your Supabase URL + keys
npm run dev
```

Then open http://localhost:3000 (or whatever port it prints).

Want a local database instead of the hosted one? Install Docker, then:

```bash
npm run db:start
npm run bootstrap -- "Company" "Asia/Kolkata" you@company.com
```

There's no public sign-up for team members. People get in through Team → Invite.

## Checks

```bash
npm run typecheck
npm test
npm run build
```

## Roles

- **Admin**: everything. Plans work, manages the team and settings.
- **Reviewer**: sees all tasks, approves or sends work back. Can't approve their own.
- **Member**: sees their own tasks, does the work, submits it.

Submitting and approving are always separate steps. Nobody signs off on their own work.

## Where things live

- `app/`: pages and API routes
- `lib/`: shared logic (auth, notifications, leads, meetings, reports)
- `supabase/migrations/`: database schema, permissions and server-side functions
- `tests/`: unit, database and end-to-end tests
- `docs/`: security, operations and setup notes for Harvey sync and Calendly

## Notes

- Never commit `.env.local`. It's gitignored.
- Data retention still needs a decision before we scale up (see `docs/OPERATIONS.md`).
