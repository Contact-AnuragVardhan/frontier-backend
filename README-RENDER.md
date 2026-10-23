# New School Choice Backend - Render Deployment

This project is a standard Node.js/Express web service prepared for Render deployment.

## Runtime

- Node.js 20+
- Express server entry point: `src/server.js`
- Health endpoint: `GET /health`
- API routes remain unchanged.

## Local development

1. Copy `.env.example` to `.env` and fill in the required values.
2. Install dependencies:

   ```bash
   npm install
   ```

3. Run the API:

   ```bash
   npm run dev
   ```

Default local health URL:

```text
http://localhost:4000/health
```

## Deploy to Render

Create a **Web Service** from this repository/project.

Use these settings:

```text
Runtime: Node
Build Command: npm ci
Start Command: npm start
Health Check Path: /health
```

Render supplies the `PORT` environment variable automatically. The application also defaults to port `4000` for local development.

Add the environment variables from `.env.example` in the Render service's Environment settings. Do not commit your real `.env` file.

A `render.yaml` file is included if you prefer to create the service using a Render Blueprint.

## Routes

- `GET /health`
- `GET /api/policies`
- `GET /api/policies/:id`
- `GET /api/policies/options`
- `POST /api/chat`
- `GET /api/chat/status`
- `POST /api/site/contact`
- `POST /api/site/newsletter`
- `POST /api/site/parent-chapter`

## Database scripts

`sql/00_reset_v1_mock_table.sql` drops `public.policies` and its data. Run it only when intentionally resetting the old v1/mock table. `sql/01_table.sql` creates a new policies table; it does not upgrade an existing one.

## Email setup

If the Resend sender/domain is not ready yet, set:

```text
EMAIL_NOTIFICATIONS_ENABLED=false
```

Enable email later after `RESEND_API_KEY`, `EMAIL_FROM_ADDRESS`, and the form recipient variables are configured.

## Parent Chapter form setup

Before enabling the Parent Chapter form in production:

1. Run `sql/05_parent_chapter_submission.sql` in Supabase.
2. Configure `PARENT_CHAPTER_TO_EMAIL` in Render.

Optional `PARENT_CHAPTER_EMAIL_*` environment variables can override the built-in subject/text/HTML templates documented in `.env.example`.

## New School Choice domain migration

The backend remains hosted on Render; the website's new public domain is
`https://newschoolchoice.org`. Existing API routes and Supabase identifiers do
not change because of website navigation or branding.

1. Set `ALLOWED_ORIGINS` on **Render** to the comma-separated list of exact
   frontend origins: `https://newschoolchoice.org`,
   `https://www.newschoolchoice.org`, the existing temporary Netlify origin if
   it is still in use, and any intentional localhost development origin.
   Do not use URL paths or trailing slashes. The application intentionally
   reads this list from the environment; no CORS code edits are needed.
2. Keep the temporary Netlify origin during the overlap/validation period.
   Remove it only when no longer used. Including both apex and `www` is
   prudent until the final canonical redirect is tested.
3. In Resend, complete verification for the approved sending domain using
   DNS settings managed by the domain owner. Do not change the configured
   `EMAIL_FROM_ADDRESS` until its exact sender address/display name is
   approved and authorized for sending by Resend. Never commit credentials.
4. If `EMAIL_NOTIFICATIONS_ENABLED=true`, the backend currently requires
   `RESEND_API_KEY`, `EMAIL_FROM_ADDRESS`, `CONTACT_FORM_TO_EMAIL`,
   `NEWSLETTER_SIGNUP_TO_EMAIL`, and `PARENT_CHAPTER_TO_EMAIL` to be present.
   These recipients are independently configurable; do not invent addresses.
   If email isn't ready, use `EMAIL_NOTIFICATIONS_ENABLED=false` while
   preserving normal submission storage behavior.
5. Review existing Render `CONTACT_EMAIL_*`, `NEWSLETTER_EMAIL_*`, and
   `PARENT_CHAPTER_EMAIL_*` variables. If defined, they **override** the
   new built-in email templates. Update or remove stale AI Choice wording
   in those overrides so New School Choice branding is used.

The current backend has no separate frontend/base URL, redirects, callback
URLs, or verification links to migrate. Domain DNS and Resend verification
must be completed in their respective administration consoles.

**CORS safety:** an absent/empty `ALLOWED_ORIGINS` currently causes the code
to allow all browser origins. Set the explicit list in the Render environment.
