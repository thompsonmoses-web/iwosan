# Deployment

The app is a static Flutter web build. Supabase provides auth/database; the
static files are served by a host.

## Live preview: GitHub Pages

The `Deploy preview to GitHub Pages` workflow builds the app on every push to
`main` and publishes it at:

`https://thompsonmoses-web.github.io/iwosan/`

This is a preview/fallback. It uses the current local-first build until the
Supabase project is connected.

## Production: Cloudflare Pages

The `Deploy to Cloudflare Pages` workflow is ready. It needs these repository
secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
| --- | --- |
| `CLOUDFLARE_API_TOKEN` | A scoped token with **Account → Cloudflare Pages → Edit** |
| `CLOUDFLARE_ACCOUNT_ID` | The account ID from the Workers & Pages overview |
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` |
| `SUPABASE_ANON_KEY` | The project’s **anon** public key |

Never add the `service_role` key to GitHub Actions or the Flutter build.

Run the workflow manually (Actions → Deploy to Cloudflare Pages → Run workflow)
or push to `main`. The first run creates the `iwosan` Pages project if it does
not exist.

### One-time local deploy

```powershell
flutter build web --release --pwa-strategy=none `
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<anon-key>

wrangler pages deploy build/web --project-name iwosan --branch main
```

### Custom domain

In the Cloudflare dashboard: Workers & Pages → `iwosan` → Custom domains.
Add the domain and follow the DNS instructions. Then add the final origin to
Supabase Auth → URL Configuration.

## Caching

`web/_headers` is copied into `build/web` and applied by Cloudflare Pages:

- `index.html` and the service worker are never cached.
- Fingerprinted assets under `/assets/` and `/canvaskit/` are immutable.
- The preview uses `--pwa-strategy=none` so a stale service worker cannot hide
  a new deployment.

## Supabase auth

Anonymous sign-ins must be enabled in Supabase:

Authentication → Providers → Anonymous → Enable.

The client only uses the project URL and anon key. Row-level security policies
scope every row to `auth.uid()`.
