# PSYCHAM Supabase Setup

1. Use the existing shared PSYCHAM Supabase project.
2. Apply the database schema:

```bash
supabase db push
```

Or paste all files in `supabase/migrations/` into the Supabase SQL editor in filename order.

If the app shows:

```text
Supabase is connected, but the database tables are not set up yet.
```

then the project URL/key are correct, but these migrations have not been applied
to the active Supabase project. Run every migration in `supabase/migrations/`
in filename order, especially the migration that creates `public.profiles`.

3. Seed starter articles and verified professionals:

```bash
supabase db reset
```

Or paste `supabase/seed.sql` into the SQL editor after the migration.

4. Deploy the secure AI Edge Function:

```bash
supabase functions deploy ai-chat
supabase secrets set OPENAI_API_KEY=your_openai_key
```

The Flutter app never stores the OpenAI key.

4b. Configure password reset redirect:

In Supabase Dashboard → Authentication → URL Configuration → Redirect URLs,
add:

```text
psycham://reset-password
```

This lets password reset emails reopen the mobile app on the reset-password
screen.

4c. Confirm mobile upload buckets:

The migrations create and update these public buckets:

- `avatars`: JPG, PNG, WEBP, max 5MB
- `community-uploads`: JPG, PNG, WEBP, max 5MB

Files are stored under the signed-in user's id, for example
`{userId}/profile_avatar_timestamp.jpg`. Authenticated users can upload and
update their own files, and the app reads public URLs with `getPublicUrl`.

If avatar or community image upload fails, run the latest migration:

```bash
supabase db push
```

Or paste `supabase/migrations/202604270006_storage_upload_policy_fix.sql` into
Supabase Dashboard → SQL Editor and run it once.

If you are adding policies manually in the dashboard, you can also run
`supabase/migrations/202604270007_storage_dashboard_policy_names.sql`. It wraps
the common avatar, community upload, feed image, and professional document
storage policies in safe `if not exists` checks.

5. Run the Flutter mobile app with public Supabase client values:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://gdlpwspxwlcywnewybfy.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_iLXL9bOp7LUCxRGOCj_RtQ_WUatqpnU
```

The Flutter app also includes these public Supabase defaults in
`lib/core/config/supabase_config.dart`, so plain `flutter run` can connect
during local development. You can still override them with `--dart-define`.

For Android/Pixel emulator during development:

```bash
flutter run \
  --target-platform android-arm64 \
  --dart-define=SUPABASE_URL=https://gdlpwspxwlcywnewybfy.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_iLXL9bOp7LUCxRGOCj_RtQ_WUatqpnU
```

Never put the Supabase `service_role` key in Flutter.

## Shared App Roles

- Flutter mobile app: only `profiles.role = 'user'` can enter.
- Professional web dashboard: allow `profiles.role = 'professional'`.
- Admin web dashboard: allow `profiles.role = 'admin'`.

If a professional signs into mobile, the app signs them out and shows:

```text
Please use the professional web dashboard.
```

If an admin signs into mobile, the app signs them out and shows:

```text
Please use the admin dashboard.
```

The React dashboard should use the same Supabase project with:

```bash
VITE_SUPABASE_URL=https://gdlpwspxwlcywnewybfy.supabase.co
VITE_SUPABASE_ANON_KEY=sb_publishable_iLXL9bOp7LUCxRGOCj_RtQ_WUatqpnU
```

Never expose the Supabase `service_role` key or OpenAI secret in React or Flutter.

## Shared Data Flow

- Mobile users create bookings in `bookings`; professionals see assigned bookings in the web dashboard through RLS.
- Professionals update `professionals.availability`; mobile users read verified professional availability.
- Admins approve professional documents in `professional_documents`; verified professionals become visible to mobile users.
- Mobile users create anonymous community posts; admins can review reports and moderation records.
- Payments are tracked in `payments`; bookings should only move to `confirmed` after payment confirmation.
