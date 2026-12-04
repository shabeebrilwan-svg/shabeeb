# Setup guide — Shabeeb Portfolio Admin

## What is included
- `index.html` — your uploaded portfolio, connected to Supabase for editable text and profile photo.
- `admin.html` — private login and content editor at `/admin.html`, including font-colour controls and an announcement popup manager.
- `supabase_setup.sql` — table and Row Level Security policies.

## Step 1 — Create Supabase project
1. Visit https://supabase.com/ and create a project.
2. In Project Settings → API, copy the Project URL and the anon/publishable key.
3. In BOTH `index.html` and `admin.html`, replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY`.
4. Never use the `service_role` or secret key in browser code.

## Step 2 — Create your admin account
1. In Supabase → Authentication → Users, choose Add user.
2. Create your admin email and a strong password.
3. Disable public sign-ups in Authentication settings. Add admin users yourself from the dashboard.
4. Copy the new user's UUID / User ID.

## Step 3 — Create database and security rules
1. Open Supabase SQL Editor.
2. Paste all of `supabase_setup.sql`.
3. Replace every `YOUR_ADMIN_USER_UUID` with your copied Auth UUID.
4. Run the SQL.

## Step 4 — Create the image bucket
1. Open Storage → New bucket.
2. Name it exactly `portfolio-media`.
3. Turn Public bucket ON, then create it.
4. The SQL policies allow public viewing but only your admin UUID to upload or update files.

## Step 5 — Deploy
1. Put `index.html`, `admin.html`, and your existing image files (such as `shabeeb.png` and `sr.jpg`) in the same GitHub repository.
2. Import that repository into Vercel and deploy as a static site (no build command needed).
3. Visit `https://YOUR-DOMAIN/admin.html` and sign in.
4. Edit the fields and press Save website changes. Choose a portrait and press Upload profile photo to change it.

## Step 6 — Test
- Open your public site in a private/incognito tab; the saved text and photo should appear.
- Open `/admin.html` while signed out; you should only see the login screen.
- Change one heading, save, then refresh the public site.
- Use **Font colours** to change main, secondary, and highlight text colours.
- Use **Notice popup** to write an announcement, set its title, and enable or disable automatic display. When enabled, visitors see it once per browser session; closing it dismisses it for that session.

## Current editor coverage
This first version edits the hero text, about headings/introduction, education labels, interests headings, contact headings, footer credit, and profile image. Other paragraphs/cards, contact email, and individual interest-card descriptions remain in the HTML for now. The font-colour settings and notice popup are saved in the existing `portfolio_content` table; no extra table is required.
