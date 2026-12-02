# DXB Incorp website

A static, multi-page redesign of [dxbincorp.com](https://dxbincorp.com). No framework and no dependencies: a small Node script generates the HTML.

## Build

```bash
node build.mjs
```

This writes every page (`index.html`, `about-us.html`, `our-services/*.html`, …), `sitemap.xml` and `robots.txt` into the project root. Open `index.html`, or serve the folder with any static server.

## Structure

| Path | Purpose |
|---|---|
| `src/content.mjs` | All site copy (taken from the live dxbincorp.com site) |
| `build.mjs` | Page templates and generator |
| `styles.css` | Styles |
| `script.js` | Menu, search, form and entrance animations |
| `assets/` | Logo, photos (with 480/960/1440px versions), self-hosted fonts, icons |
| `tools/make-images.ps1` | Regenerates the photo versions and the social-share image (Windows PowerShell) |

## Options

- **Hero video:** add a clip at `assets/hero.mp4` (or `.webm`) and rebuild. It fades in over the hero photo. Phones and reduced-motion visitors keep the photo.
- **Contact form:** there is no backend. Submitting opens the visitor's email app with the details filled in.

## Security and SEO

- A strict Content Security Policy (no outside sources) and a referrer policy are written into every page. `_headers` lists the full set of security headers for hosts that support them (Netlify, Cloudflare Pages); GitHub Pages ignores it.
- Every page has a unique title and description, canonical URL, social tags, and structured data (breadcrumbs on all pages, Service on service pages, business details on the home page). `llms.txt`, `sitemap.xml` and `robots.txt` are generated too.
- `SITE.base` in `src/content.mjs` is the path the site is hosted under (used by the 404 page).

## Hosting

The generated files are plain static files, so the project root can be served as-is (for example with GitHub Pages).
