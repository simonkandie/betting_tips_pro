# Betting Tips Pro

## Supabase setup

The Flutter app reads predictions from the public `tips` table using the
Supabase publishable key. It never uses the backend secret/service-role key.

1. Copy `supabase_config.json.example` to `supabase_config.json` and set
   `SUPABASE_PUBLISHABLE_KEY` to your project's publishable key. The file is
   git-ignored.
2. Select **Kandie (Supabase)** in VS Code's Run and Debug panel to debug. The
   local `.vscode/launch.json` passes the publishable key as a Dart define.
3. Run from a terminal with
   `flutter run --dart-define-from-file=supabase_config.json`.
4. Build Android release with
   `flutter build apk --release --dart-define-from-file=supabase_config.json`.

The app caches category pages in memory for five minutes. Refreshing a category
explicitly invalidates the cache and requests the latest records.

## Getting Started

Flutter documentation:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
