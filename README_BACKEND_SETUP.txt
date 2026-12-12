GAMEZONE - DATABASE + BACKEND STARTER
====================================

IMPORTANT
---------
The existing index.html is still the original front-end prototype. This package adds
an initial database schema and a small backend health-check endpoint. It does NOT yet
implement user registration, Steam OpenID, game launching, or cloud streaming.

PART A - CREATE DATABASE TABLES
-------------------------------
1. Open https://supabase.com/dashboard and select your GameZone project.
2. Open SQL Editor > New query.
3. Open supabase/schema.sql from this package, copy all SQL, paste it into SQL Editor.
4. Click Run. Confirm that profiles, games, user_games, and cloud_sessions exist
   under Table Editor.
5. The SQL seeds eight prototype catalog titles. They are placeholders, not playable games.

PART B - ADD BACKEND ENVIRONMENT VARIABLES IN NETLIFY
----------------------------------------------------
1. Open https://app.netlify.com/ and select the existing GameZone site.
2. Open Site configuration (or Project configuration) > Environment variables.
3. Add SUPABASE_URL with the Project URL from Supabase > Project Settings > API.
4. Add SUPABASE_SERVICE_ROLE_KEY with the service_role/secret key from the same API
   settings page. Never put this key in index.html, public GitHub, or frontend code.
5. Save the variables.

PART C - DEPLOY THE BACKEND FILES
---------------------------------
This project uses a Netlify Functions folder and package.json, so deploy from a Git
repository or from a local Netlify CLI workflow. A plain drag-and-drop of index.html
alone will NOT deploy functions.

Recommended Git workflow:
1. Create a private GitHub repository named gamezone (or another name).
2. Upload the contents of this GameZone folder to the repository root:
   index.html, netlify.toml, package.json, netlify/, and supabase/.
3. In Netlify, choose Add new site > Import an existing project and connect the repo.
4. Build command: leave blank. Publish directory: .
5. Deploy. Netlify should install package dependencies and bundle netlify/functions.
6. After deployment, open https://YOUR-SITE.netlify.app/api/health
   Expected response: {"ok":true,"service":"GameZone API","database":"connected"}

LOCAL TEST (OPTIONAL)
---------------------
Install Node.js LTS, then in this folder run:
  npm install
  npx netlify dev
Open http://localhost:8888/api/health after setting the two environment variables
locally using Netlify CLI environment-variable support or a local .env file that is
NEVER committed to Git.

SECURITY
--------
- Never share the service_role key in chat or screenshots.
- Do not add service_role to browser JavaScript or Netlify's public build variables.
- Keep Supabase Row Level Security enabled. The SQL creates starter policies.
- Use Supabase Auth for app accounts; do not store user passwords yourself.
- Steam login must be implemented later with server-side OpenID validation.
- Do not advertise the sample games as playable until game licensing and GPU streaming
  infrastructure are actually connected.
