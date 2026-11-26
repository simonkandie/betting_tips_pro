class SupabaseConfig {
  SupabaseConfig._();

  static const projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://fevjdmqlxcztsfgaecvv.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static void validate() {
    if (publishableKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_PUBLISHABLE_KEY. Pass it with '
        '--dart-define=SUPABASE_PUBLISHABLE_KEY=<key>.',
      );
    }
  }
}
