# ELSEWHEN - My Little Everyday

Personal daily-care planner. One static page (`index.html`), no build step, no backend.

- Data is kept in the browser (localStorage, key `elsewhen-data`) and, once a device enters the sync code, synced per day to a Supabase project through two RPC functions (`supabase/schema.sql`).
- The sync code is never stored in this repo or in the database (only its SHA-256). The Supabase key in `index.html` is the public *publishable* key; tables live in a non-exposed `private` schema.
- Fonts (Cormorant Garamond, Quicksand - SIL OFL 1.1) and all images are embedded in `index.html`.
- The site asks search engines not to index it (`robots.txt`, `noindex`).

## Deploy on Vercel (free Hobby plan)
1. Push this folder to a GitHub repository.
2. On vercel.com: Add New → Project → import the repository.
3. Framework preset: **Other**. Leave Build Command and Output Directory empty. Deploy.

Every push to the main branch redeploys automatically.
