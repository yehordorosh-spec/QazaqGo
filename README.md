# QazaqGo

Capacitor mobile app for Android and iOS with Supabase Auth and PostgreSQL.

## Setup
1. Put the Supabase project URL and publishable/anon key in `www/config.js`. Never expose a service-role key.
2. Apply `supabase/migrations/202612080001_qazaqgo_core.sql` in Supabase SQL Editor.
3. Run `npm install`, `npx cap add android`, then `npx cap sync android`.
4. For an APK, push to `main`; GitHub Actions builds a debug APK. Download it from Actions → workflow run → Artifacts.

## Admin
After registering the trusted admin account, run this in Supabase SQL Editor:
```sql
update public.profiles set role = 'admin' where email = 'YOUR_ADMIN_EMAIL';
```

## Notes
The starter lesson set is a small seed. The provided `Index.html.pdf` is a print/export of HTML source with broken line wrapping and bidi text, so it cannot safely be used as the original production HTML without a clean `.html` source. Kaspi/Halyk requests are manual; no payment gateway is implemented.