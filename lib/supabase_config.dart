/// Public client configuration for the Caliform Supabase project.
///
/// Values are supplied at build/run time with `--dart-define` so that no
/// API key is committed to the repository. For example:
///
/// ```bash
/// flutter run \
///   --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key
/// ```
///
/// Or copy `dart-define.example.json` to `dart-define.json` (gitignored)
/// and run with `--dart-define-from-file=dart-define.json`.
///
/// Never commit a real publishable key, a `service_role` key, or an OAuth
/// client secret. The publishable key is designed for client apps and is
/// protected by the owner-scoped RLS policies, but this project keeps it
/// out of git by policy.
abstract final class CaliformSupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');

  static const publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// True when real values were passed via `--dart-define`.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
