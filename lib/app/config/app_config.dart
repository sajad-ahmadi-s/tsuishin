final class AppConfig {
  const AppConfig._(this.supabaseUrl, this.publishableKey);

  final Uri supabaseUrl;
  final String publishableKey;

  static AppConfig? parse(String url, String key) {
    final uri = Uri.tryParse(url);
    final isLocal =
        uri != null &&
        const {'localhost', '127.0.0.1', '10.0.2.2', '::1'}.contains(uri.host);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        (uri.scheme != 'https' && !(isLocal && uri.scheme == 'http')) ||
        uri.host.toLowerCase() == 'your_project.supabase.co' ||
        !RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(key) ||
        key == 'sb_publishable_YOUR_KEY') {
      return null;
    }
    return AppConfig._(uri, key);
  }

  static AppConfig? fromEnvironment() => parse(
    const String.fromEnvironment('SUPABASE_URL'),
    const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );
}
