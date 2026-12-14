# UniLoop Phase 1

## Owner setup

1. Create a fresh [Supabase project](https://supabase.com/dashboard) in Mumbai on Free. Store its database password in a password manager. Leave the Data API enabled.
2. The UniLoop development project already has both [migrations](../supabase/migrations). For a fresh project, apply the migrations in timestamp order with the Supabase CLI after confirming the linked project.
3. Under Authentication → URL Configuration add both exact redirect URLs below. For local web development use the localhost URL as Site URL. Replace that site URL with your HTTPS origin before a public launch.
   - `in.uniloop.app://login-callback/`
   - `http://localhost:7357/`
4. Open Authentication → Sign In / Providers → Google. Copy its callback URL, normally `https://<project-ref>.supabase.co/auth/v1/callback`.
5. In [Google Auth Platform](https://console.cloud.google.com/auth/overview), create or select a project. Configure Branding, support email and contact email. Choose an External audience for personal and institutional accounts. While testing, add your Google accounts under Audience → Test users. Use only openid, email and profile. Under Clients create a Web application. Put the Supabase callback in Authorized redirect URIs. The app uses a browser redirect, so no Android client or SHA fingerprint is needed for this flow.
6. Paste the Google client ID and secret into the Supabase Google provider, enable it and save. Never put the secret, database password or service key in Flutter or chat.
7. Copy the project URL and publishable key from Connect into ignored `config.local.json` in the Flutter root. Only these two public values belong in this file.

```json
{
  "SUPABASE_URL": "https://YOUR_PROJECT_REF.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_REPLACE_ME"
}
```

## Run and verify

```powershell
flutter pub get
flutter run -d chrome --web-port=7357 --dart-define-from-file=config.local.json
flutter run -d android-device-id --dart-define-from-file=config.local.json
```

Replace android-device-id with the ID from flutter devices. Use a physical iOS device or simulator on macOS for iOS. Desktop OAuth callbacks are outside this pilot.

- Confirm IIT Indore is visible when signed out. Sign in with Google. Check that one profile exists for the Auth UUID and no membership exists yet.
- Request student access. Check pending status, close and reopen the app, then sign out. Confirm a second account cannot see the first account's membership.
- For the pilot, a trusted project owner independently checks institutional affiliation before changing that specific membership's status to verified in Table Editor. Refresh in the app. Google sign-in alone does not establish student status.
- Normal launches use the development project's public client settings. Override both values together for another project. The main dashboard shows your profile name and membership status. Campus previews are samples. Full mock role dashboards require an explicit debug build with `--dart-define=DEMO_MODE=true`.

## Clubs and councils

Apply the migrations in `supabase/migrations` in timestamp order on a new project. The campus theme migration seeds the IIT Indore directory and keeps GDG's existing content. A club belongs to one council, and a council belongs to one college. Students open **Clubs & councils** in the drawer, then choose a club or **Council page**.

To grant editing access, a trusted project owner verifies the person's account and role, then adds one row in Supabase Table Editor. Use the person's `profiles.id` as `user_id`. For a club, add its `clubs.id` as `club_id` in `club_admins`. For a council, add its `councils.id` as `council_id` in `council_admins`. Each assignment covers only that page. Remove the matching assignment to revoke access.

An assigned admin can reopen the page, tap the pencil, choose a theme, preview it with the eye icon and publish. Check the directory and page from a second student session. Only publish team information intended for public viewing. If another admin published first, reopen the current page before reapplying changes.

All 12 launch themes are free. Each page stores its own `theme_id`. To add a design, ship its matching `ClubStyle` and artwork in Flutter and add the stable ID to `club_themes`. Setting `is_free` to false prevents new selections while preserving existing pages. Purchases and paid access grants are outside this release.

## Recovery

Before onboarding real users, assign a backup owner. On Free, export regularly and before migrations. Using Supabase CLI with Docker and a linked project, run `supabase db dump --linked --data-only --use-copy -f data.dump` in a secured backup workspace. This is a logical SQL export, not a complete project backup. Keep migrations, encrypted exports and a record of provider settings off-site. Verify Auth user IDs are recoverable before relying on profile or membership restores. Back up Storage objects separately when introduced. Rehearse recovery on a disposable project with matching schema and identities, check row counts and permission tests, and never test restores against production.

[Google provider guide](https://supabase.com/docs/guides/auth/social-sign-in/auth-google) · [Backups](https://supabase.com/docs/guides/platform/backups)
