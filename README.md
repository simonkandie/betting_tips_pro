# Betting Tips Pro

Betting Tips Pro is a Flutter application for displaying football betting predictions.

## Supabase Setup

The Flutter app reads predictions from the public `tips` table using the Supabase publishable key. It never uses the backend secret/service-role key.

1. Copy `supabase_config.json.example` to `supabase_config.json`.
2. Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` to your project values.
3. The local configuration file is git-ignored and should not be committed.
4. Select **Kandie (Supabase)** in VS Code Run and Debug.
5. Alternatively, run `flutter run --dart-define-from-file=supabase_config.json`.

## Backend

The Node.js backend is located in `bettingtips-backend/`.

Install dependencies with `npm install`, configure the backend `.env` file, then start it using `npm start`.
