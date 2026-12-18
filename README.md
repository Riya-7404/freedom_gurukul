# Freedom Gurukul website: members-only Freedom Gurukul Transformation Hub setup

The Freedom Gurukul Transformation Hub (`lms.html`) is now private. The "Freedom Gurukul Transformation Hub" menu link only appears after a student logs in; visitors see a **Login** button that opens the Member Login page.

- Students only see a **Members Login** box.
- Videos are sent from the server **only after login**, and only for courses the student has unlocked.
- **Access by partner category.** Every login has a category: L1 Ninja, L2 Super Ninja, L3 Sherpa, L4 Master Sherpa, L5 Monk or L6 Zen Monk. Partners see the complete course catalogue, grouped by level, but can open only the courses of their own level and the levels below it. To promote someone, open **Manage** on the admin page and change the category; the next level's courses open for them straight away.
- Within a level, courses open **one after another**. Each one needs a **passcode** from the Freedom Gurukul team.
- When a student finishes all sessions of a course, they get a **completion email**. The team also gets an alert email that includes the passcode for the next course.
- The team manages everything at **`/lms-admin.html`**: adding students, passcodes, progress, password resets and blocking access.

## What's in this folder

| Path | What it is |
|---|---|
| `public/` | The website pages: index, about, solutions, lms and lms-admin |
| `api/lms.js` | Student login, passcodes, progress and emails (server code) |
| `api/admin.js` | Team admin functions (server code) |
| `api/_lib/courses.json` | All courses and video links. They stay on the server and are never public |
| `supabase-setup.sql` | Creates the database tables (run once — re-run it after this update to add the Master Class registrations table and the partner category column) |
| `public/register.html` + `api/register.js` | Live Master Class registration page; entries appear on the team admin page and are emailed to TEAM_EMAIL |
| `.env.example` | List of settings to add in Vercel |

---

## One-time setup (about 20 minutes)

### 1. Create the database (Supabase, free)
1. Go to https://supabase.com, sign up and click **New project**. Choose the Mumbai region and set any database password.
2. When the project is ready, open **SQL Editor → New query**. Paste everything from `supabase-setup.sql` and click **Run**.
3. Open **Project Settings → API** and copy two values:
   - **Project URL**: this becomes `SUPABASE_URL`
   - **service_role** secret key: this becomes `SUPABASE_SERVICE_KEY`. Keep it secret and never put it in any page.

### 2. Choose how emails are sent (pick ONE)
- **Option A, your own mailbox (Google Workspace / Gmail / Zoho):**
  - Turn on 2-step verification for the mailbox, then create an **App Password**.
  - Set these values:
    - `SMTP_HOST=smtp.gmail.com` (Zoho: `smtp.zoho.in`)
    - `SMTP_PORT=465`
    - `SMTP_USER=support@freedomgurukul.com`
    - `SMTP_PASS=<app password>`
- **Option B, Resend (https://resend.com):**
  - Add and verify the domain `freedomgurukul.com`.
  - Create an API key and set `RESEND_API_KEY`.

### 3. Deploy to Vercel
1. Upload this whole folder as the Vercel project, through GitHub or the Vercel CLI (`vercel --prod`).
   - Keep the folder structure as it is. `vercel.json` already tells Vercel to serve the `public` folder.
2. In Vercel, open **Project → Settings → Environment Variables** and add:

| Name | Value |
|---|---|
| `SUPABASE_URL` | from step 1 |
| `SUPABASE_SERVICE_KEY` | from step 1 |
| `SESSION_SECRET` | any long random text (40+ characters) |
| `ADMIN_PASSWORD` | a strong password for the team admin page |
| `SITE_URL` | `https://freedomgurukul.com` |
| `MAIL_FROM` | `Freedom Gurukul <support@freedomgurukul.com>` |
| `TEAM_EMAIL` | where completion alerts go (use commas for several addresses) |
| `AUTO_SEND_NEXT_PASSCODE` | `false`: the team shares the next passcode. `true`: the next passcode is emailed to the student automatically |
| email settings | from step 2 |

3. Click **Redeploy** so the settings take effect.

### 4. First use
1. Open `https://freedomgurukul.com/lms-admin.html` and log in with `ADMIN_PASSWORD`.
2. In **Course Passcodes**, click **Generate** (or type your own) for each course.
3. Add a test student, open `lms.html` in another browser and try the full flow.

---

## Daily use by the team
1. **Payment received →** go to **Add a Student** and enter name, email and phone.
   - The password can be left empty to auto-generate.
   - Tick "Email the login details" if you want the system to send them. Otherwise, use **Copy login details** and send them on WhatsApp.
2. **Share the passcode for Course 1.** Either tick "Include the passcode" when adding the student, or tick "Unlock the first course directly".
3. **Student completes a course →** two emails go out automatically:
   - the student gets a congratulations email
   - the team gets an alert with the next course's passcode
   
   The team then shares that passcode with the student.
4. **Manage** (per student):
   - unlock any course directly
   - reset a course
   - reset the password
   - deactivate access (logs the student out immediately)
   - delete the student

### Wheel of Life prospect list
Everyone who finishes the 20-question Wheel of Life on the homepage can request a free review. Their name, mobile, city, email and the four area scores are saved and listed in **lms-admin.html → Wheel of Life — Prospect List**, with a CSV download. If `TEAM_EMAIL` is set, the team also gets an email for each new prospect. (If your Supabase database was set up before 12 Dec, run `supabase-setup.sql` again once — it only adds the new `lms_wheel` table.)

## How completion works
- A session counts as completed when the student has watched about 90% of the video.
- Skipping ahead to the end does not count.
- Sessions marked "coming soon" (no video link yet) are not needed for completion.
- If the YouTube player can't load on a student's network, a "Mark as completed" button appears instead.

## Updating courses or videos
- Edit `api/_lib/courses.json` and redeploy.
- Each course has `id`, `level` (1 = Ninja … 6 = Zen Monk), `code` (C1, C2 …), `name`, `sub`, `about`, `ic` (icon) and `videos`. Each video is `{ "t": title, "v": YouTube ID, "g": Google Drive file ID, "d": description HTML }`. When both are given, YouTube is used. A course with no videos shows as "coming soon".
- Google Drive videos must be shared as **Anyone with the link can view**, or they will not play. Drive cannot report how much was watched, so those sessions show a **Mark as completed** button.
- **Course order = unlock order.**
- Keep each course's `id` unchanged, because student progress is saved against it.

## Important notes on video privacy
- The site never shows video links to visitors who are not logged in.
- However, the videos are **YouTube (unlisted)**. A logged-in student could still copy a video link and share it.
- For full protection, upload the videos to **Vimeo** (Standard plan or above) with **"Hide from Vimeo" + "Embed only on freedomgurukul.com"**. Then replace the IDs.
  - This needs a small code change, so ask the developer.
- Login protection: 5 wrong passwords or 5 wrong passcodes lock that student for 15 minutes.

## Testing on your own computer (optional)
Run `node dev/server.js .` from a test copy. Without Supabase settings, data is kept in `.lms-local-db.json` and emails are saved in `.lms-outbox/`. The admin password is `admin123`. This works only on your computer, never on Vercel.

## Before going live: things only you can fill in

- **Social links (Register page):** open `public/register.html`, find `EDIT HERE: social profile links`, and paste the full `https://` address of each profile. Icons with no address stay hidden, so nobody lands on a dead link.
- **Google rating:** `public/google-rating.js` (`EDIT HERE` block). Leave `rating` and `count` as `null` until you have the real numbers; set `url` to your Google Business Profile reviews link.
- **Policy pages:** `public/privacy-policy.html`, `public/terms.html` and `public/refund-policy.html` follow the same structure as the disclaimer. Have them reviewed before launch, especially the refund terms for paid programs and the legal entity details, and update the "Last updated" date when you change them.
- **3D wealth pyramid:** the Harsh Reality section loads Three.js 0.187.0 from `cdn.jsdelivr.net` (backup: `unpkg.com`) only when a visitor scrolls near it. If you ever add a Content-Security-Policy header, allow those two hosts in `script-src`; if they are blocked, the page simply shows the flat SVG pyramid.
- **Domain:** canonical links, social previews, `robots.txt` and `sitemap.xml` use `https://freedomgurukul.com`. If the live domain is different, search and replace it in `public/`.

## Production protections

- Security headers for every page are set in `vercel.json`; `/api/*` responses are never cached.
- Admin login: 5 wrong passwords within 15 minutes lock that IP address out for 15 minutes.
- Registration and LQ Test forms: limited per IP address (5 and 6 submissions per 10 minutes).
- These counts are kept in each server instance's memory, so they stop automated bursts but are not an exact global count.
