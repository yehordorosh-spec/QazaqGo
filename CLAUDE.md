# Claude Code instructions for QazaqGo

## Project overview
QazaqGo is a mobile application for learning Kazakh. The web application lives in `www/`, Capacitor packages it for Android/iOS, and Supabase provides backend services.

## Project structure
- `www/` — application UI and client-side logic.
- `supabase/migrations/` — database schema and policy migrations.
- `.github/workflows/build-android.yml` — Android debug APK build.
- `capacitor.config.json` — Capacitor configuration.
- `package.json` — dependencies and scripts.

## Working rules
1. Make requested changes on a separate branch and open a pull request; do not push directly to `main`.
2. Keep existing application behavior unless the task explicitly asks to change it.
3. Never add API keys, passwords, access tokens, service-role keys, or other secrets to source files, commits, logs, or pull-request comments.
4. The Supabase service-role key must never be shipped to the client. Keep row-level security (RLS) in mind when changing database access.
5. When changing database structure, add or update a migration under `supabase/migrations/`; do not assume production data can be reset.
6. Preserve the existing Android build workflow unless a task specifically requires changing it.
7. Before finishing, inspect the diff and run relevant checks available in the repository. Do not claim tests passed unless they were actually run.
8. In the pull request description, summarize the changes, list checks performed, and clearly disclose anything not tested.

## Android build
The existing GitHub Actions workflow builds a debug APK and uploads it as the `qazaqgo-debug-apk` artifact.
