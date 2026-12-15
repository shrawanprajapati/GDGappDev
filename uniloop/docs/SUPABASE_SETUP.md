# UniLoop Phase 1

## Owner setup

1. Create a fresh [Supabase project](https://supabase.com/dashboard) in Mumbai on Free. Store its database password in a password manager. Leave the Data API enabled.
2. The UniLoop development project already has both [migrations](../supabase/migrations). For a fresh project, apply the migrations in timestamp order with the Supabase CLI after confirming the linked project.
3. Under Authentication → URL Configuration add both exact redirect URLs below. For local web development use the localhost URL as Site URL. Replace that site URL with your HTTPS origin before a public launch.
   - `in.uniloop.app://login-callback/` (Android/iOS callback; add this exact value)
   - `http://localhost:7357/` (web)
   - `http://localhost:7358/` (web, if port 7357 is busy)
   - `http://localhost:7359/` (web, if port 7358 is busy)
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

Apply the migrations in `supabase/migrations` in timestamp order on a new project. The campus theme migration keeps GDG's existing content, and `20261215150000_official_gymkhana_directory.sql` adds the official IIT Indore Gymkhana snapshot: six councils and the technical, cultural and sports club directory. A club belongs to one council, and a council belongs to one college. Students open **Clubs & councils** in the drawer, then choose a club or **Council page**.

The snapshot records public source, website and Instagram URLs as link metadata. It does not scrape or mirror social media content, and those external pages can change. Club pages still read live rows from Supabase, so an administrator can update descriptions, events, team, highlights, links and the page theme from UniLoop.

Club and council projects are stored in the page row's `projects` JSON array by
`20261215170000_club_projects.sql`. Each project keeps its title, type,
description, skills, budget, timeline, start date, deadline, status and
application count. The project tab always updates the currently selected page;
it does not share projects between clubs.

To grant editing access, a trusted project owner verifies the person's account and role, then adds one row in Supabase Table Editor. Use the person's `profiles.id` as `user_id`. For a club, add its `clubs.id` as `club_id` in `club_admins`. For a council, add its `councils.id` as `council_id` in `council_admins`. Each assignment covers only that page. Remove the matching assignment to revoke access.

To give one trusted college administrator access to every IIT Indore club and council, first sign the person in once so Supabase creates `profiles.id`, then run this as the project owner. Never put a service-role key in Flutter or share it with a client:

```sql
insert into public.college_memberships (user_id, college_id, role, status)
select
  'AUTH_USER_UUID',
  c.id,
  'admin',
  'verified'
from public.colleges c
where c.slug = 'iiti'
on conflict (user_id, college_id, role)
do update set status = 'verified';
```

On the next session, the verified admin is routed to the club portal and can switch among every live club and council. Postgres RLS independently checks the same verified membership before allowing an update. Remove or change that membership to revoke the all-pages access.

An assigned admin can reopen the page, tap the pencil, choose a theme, preview it with the eye icon and publish. Check the directory and page from a second student session. Only publish team information intended for public viewing. If another admin published first, reopen the current page before reapplying changes.

## Student experience

The migration `20261215120000_student_experience.sql` adds the student-side
projects, teams, applications, tasks, milestones, events, reminders,
notifications and opportunity tables. Apply it after the existing migrations
in timestamp order. The student UI reads these tables when a Supabase session
is active and keeps the local demo store as a safe fallback when the migration
has not been applied yet.

After applying it, verify the student flow with an approved account: open the
project marketplace, apply to a project, register for an event, create a team,
add a reminder and mark a notification as read. The RLS policies scope private
student actions to the signed-in user or their team; public project, event and
opportunity records are readable only by authenticated users.

All 12 launch themes are free. Each page stores its own `theme_id`. To add a design, ship its matching `ClubStyle` and artwork in Flutter and add the stable ID to `club_themes`. Setting `is_free` to false prevents new selections while preserving existing pages. Purchases and paid access grants are outside this release.

## Campus events

The home page subscribes to the campus councils and their clubs. Each host's existing `events` array is the source for the directory, the home cards and the full event list. Keep both tables in the `supabase_realtime` publication. New events have a stable ID within their host and use `YYYY-MM-DD` dates and `HH:mm` times in India. They stay visible through the event day. Older free-text dates remain visible until edited or removed.

To check updates, keep a student home tab open while an assigned admin publishes, edits and removes an event in another tab. Previewing a draft should leave the live feed unchanged. Registration opens the organizer's HTTPS link.

## Resume links

Profiles store a Google Drive file or Google Docs share link in `resume_reference`. Clearing it saves an empty string. Access to the document is controlled by Drive. The resume migration blocks new PDF uploads while retaining private access to existing PDFs. Photo uploads still use the private avatar bucket.

## Student portfolios

Open **My Profile → Public profile** with a verified student account. Drafts are private. Choose a handle, a page audience and a visibility setting for each section. The introduction supports headings, bullets and block markers like `{{skills}}`. Text typed into the introduction follows its own visibility setting. Coding links are self-reported. Drive permissions still apply.

Publish creates a snapshot from saved profile fields. Publish again to change what appears at `/#/@handle`, including privacy settings. Unpublish removes the snapshot and releases the handle. Test the link in a signed-out browser and compare it with the Public preview. Company preview simulates the additional fields for the owner only.

Recruiter access requires a trusted operator to verify a company representative before adding their Auth user ID, company name, confirmed email and expiry to `portfolio_private.recruiters`. Never expose that schema in the Data API. Revoke access by removing the approval. The industry dashboard role alone grants no access. The migration creates no approvals or published profiles.

## Recovery

Before onboarding real users, assign a backup owner. On Free, export regularly and before migrations. Using Supabase CLI with Docker and a linked project, run `supabase db dump --linked --data-only --use-copy -f data.dump` in a secured backup workspace. This is a logical SQL export, not a complete project backup. Keep migrations, encrypted exports and a record of provider settings off-site. Verify Auth user IDs are recoverable before relying on profile or membership restores. Back up Storage objects separately when introduced. Rehearse recovery on a disposable project with matching schema and identities, check row counts and permission tests, and never test restores against production.

[Google provider guide](https://supabase.com/docs/guides/auth/social-sign-in/auth-google) · [Backups](https://supabase.com/docs/guides/platform/backups)
