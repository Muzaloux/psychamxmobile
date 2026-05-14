String friendlyError(Object? error, {String? fallback}) {
  final raw = error?.toString() ?? '';
  final message = raw.toLowerCase();

  const allowedMessages = {
    'please confirm your email, then sign in.':
        'Please confirm your email, then sign in.',
    'enter your password to continue.': 'Enter your password to continue.',
    'please sign in before continuing.': 'Please sign in before continuing.',
    'your account has been suspended due to repeated community safety violations.':
        'Your account has been suspended due to repeated community safety violations.',
    'professional accounts are managed on the web dashboard.':
        'Professional accounts are managed on the web dashboard.',
    'admin access is managed on the web dashboard.':
        'Admin access is managed on the web dashboard.',
    'supabase is not connected. run the app with supabase_url and supabase_anon_key.':
        'Supabase is not connected. Run the app with SUPABASE_URL and SUPABASE_ANON_KEY.',
  };
  for (final entry in allowedMessages.entries) {
    if (message.contains(entry.key)) return entry.value;
  }

  if (message.contains('invalid_credentials') ||
      message.contains('invalid login credentials')) {
    return 'Invalid email or password.';
  }
  if (message.contains('user already registered') ||
      message.contains('already registered') ||
      message.contains('already exists')) {
    return 'An account already exists for this email. Please log in.';
  }
  if (message.contains('email not confirmed') ||
      message.contains('email_not_confirmed')) {
    return 'Please confirm your email, then sign in.';
  }
  if (message.contains('signup_disabled') ||
      message.contains('signups not allowed') ||
      message.contains('signup is disabled')) {
    return 'Account signup is currently disabled for this project.';
  }
  if (message.contains('weak password') ||
      message.contains('password should be')) {
    return 'Please use a stronger password.';
  }
  if (message.contains('database error saving new user')) {
    return 'Supabase could not finish creating your profile. Please check the database trigger setup.';
  }

  if (message.contains('socket') ||
      message.contains('network') ||
      message.contains('connection') ||
      message.contains('timeout') ||
      message.contains('failed host lookup')) {
    return 'Please check your connection and try again.';
  }

  if (message.contains('pgrst205') ||
      message.contains('could not find the table') ||
      message.contains('schema cache')) {
    return 'Supabase is connected, but the database tables are not set up yet.';
  }

  if (message.contains('auth') ||
      message.contains('invalid login') ||
      message.contains('email') ||
      message.contains('password')) {
    return 'Please check your email and password, then try again.';
  }

  if (message.contains('supabase') ||
      message.contains('postgrest') ||
      message.contains('database') ||
      message.contains('relation') ||
      message.contains('schema') ||
      message.contains('stack') ||
      message.contains('exception') ||
      message.contains('http') ||
      message.contains('url')) {
    return fallback ?? 'We couldn’t load this right now. Please try again.';
  }

  final text =
      raw.replaceFirst('Exception: ', '').replaceFirst('Bad state: ', '');
  if (text.trim().isEmpty) {
    return fallback ?? 'Something went wrong. Try again.';
  }

  return text;
}
