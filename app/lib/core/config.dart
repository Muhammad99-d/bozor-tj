class AppConfig {
  static const String appName = 'Bozor';
  static const String supabaseUrl = 'https://tbbhzzfhlxrfcgpqcvfg.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRiYmh6emZobHhyZmNncHFjdmZnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTg2OTYyMTgsImV4cCI6MjExNDI3MjIxOH0.xjJRf0JcqvYcNh6-o3mdP3rD07r-YlmUqzIjfljcxeg';

  // Swappable SMS provider mode: 'dev' accepts 123456 for +992 numbers;
  // switch to 'supabase_otp' once Twilio/Megafon/Tcell SMS hook is configured.
  static const String smsProviderMode = 'dev';
}
