# PSYCHAM Supabase Setup

1. Use the existing shared PSYCHAM Supabase project.
2. Apply the database schema:

```bash
supabase db push
```

Or paste all files in `supabase/migrations/` into the Supabase SQL editor in filename order.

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

5. Run the Flutter mobile app with public Supabase client values:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your_anon_key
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
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your_anon_key
```

Never expose the Supabase `service_role` key or OpenAI secret in React or Flutter.

## Shared Data Flow

- Mobile users create bookings in `bookings`; professionals see assigned bookings in the web dashboard through RLS.
- Professionals update `professionals.availability`; mobile users read verified professional availability.
- Admins approve professional documents in `professional_documents`; verified professionals become visible to mobile users.
- Mobile users create anonymous community posts; admins can review reports and moderation records.
- Payments are tracked in `payments`; bookings should only move to `confirmed` after payment confirmation.
