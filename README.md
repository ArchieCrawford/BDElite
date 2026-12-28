# BD Elite — 7v7 Football Program

Website for **BD Elite**, a 7v7 football program coming in 2027 (8U · 10U · 15U). Building Different. Developing Elite.

Static site — no build step. `index.html` is the landing page (Three.js animated hero, program overview, teams, pillars, tryout-alert form); `thanks/` is the form's success page.

## Deploying (Netlify)

`netlify.toml` is included. In Netlify: **Add new site → Import an existing project → GitHub → this repo → Deploy**. Then attach the domain under **Domain management** (www.bdel1te.com).

The tryout-alert form uses Netlify Forms (form name `bdelite-tryouts`). Enable Forms on the site and add an email notification under **Project configuration → Notifications**.

## Customizing

- Theme colors and fonts: variables at the top of `bdelite.css`
- 3D hero (football + embers): `hero3d.js`
- Flyer and logo: `assets/`

## Roster admin (bdel1te.com/admin/)

Rosters are stored in Supabase (the TAYP project, tables `bdelite_teams`, `bdelite_players`, `bdelite_editors`) and the roster pages read them live via `js/roster.js`. Each age group starts with 12 slots (`bdelite_teams.roster_size`). The admin page at `/admin/` shows tabs for 8U, 10U, 12U, 18U, and any other team in `bdelite_teams`. If 12U is missing, `/admin` creates that team row with 12 slots and does not change existing teams or players. Editors can add, edit, and remove players, add or take away roster slots, and manage the editor list. Existing player rows use single-field editing: click one cell, change that value, and it saves on blur or Enter without rewriting the other fields on the row. Player and slot changes write to those tables and are read back on reload and on the public roster pages. Removing a slot is blocked when every remaining slot is filled, so saved players are never dropped. Editors sign in with a TAYP email and password; only emails in `bdelite_editors` can write (enforced by row-level security). Connection details live in `js/supabase-config.js` (the anon key is public by design).

After deploying slot-count changes, apply `sql/bdelite_roster_size_12.sql` on the TAYP Supabase project so every age group is set to 12 slots, 12U is inserted if missing, and the database enforces the add/remove guards. That script does not delete or rewrite existing players, editors, or team rows, and it keeps `roster_size` at the filled player count if a team already has more than 12 players.

For password-reset emails to land back on the admin page, `https://bdel1te.com/admin/` must be listed under Authentication → URL Configuration → Redirect URLs in the Supabase project.
