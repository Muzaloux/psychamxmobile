class SupabaseConfig {
  const SupabaseConfig._();

  static const _defaultUrl = 'https://gdlpwspxwlcywnewybfy.supabase.co';
  static const _defaultAnonKey =
      'sb_publishable_iLXL9bOp7LUCxRGOCj_RtQ_WUatqpnU';

  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _defaultUrl,
  );
  static const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _defaultAnonKey,
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static const passwordResetRedirectUrl = 'psycham://reset-password';

  static const missingConfigMessage =
      'Supabase is not connected. Run the app with SUPABASE_URL and SUPABASE_ANON_KEY.';
}
