# ELSEWHEN - My Little Everyday

Personal daily-care planner. One static page (`index.html`), no build step, no backend.

- Data is stored only in the visitor's own browser (localStorage, key `elsewhen-data`). Nothing is sent to a server.
- Fonts (Cormorant Garamond, Quicksand - SIL OFL 1.1) and all images are embedded in `index.html`.
- The site asks search engines not to index it (`robots.txt`, `noindex`).

## Deploy on Vercel (free Hobby plan)
1. Push this folder to a GitHub repository.
2. On vercel.com: Add New → Project → import the repository.
3. Framework preset: **Other**. Leave Build Command and Output Directory empty. Deploy.

Every push to the main branch redeploys automatically.
