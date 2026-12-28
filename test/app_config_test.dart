import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/config/app_config.dart';

void main() {
  test('accepts hosted HTTPS and local emulator HTTP', () {
    for (final url in ['https://demo.supabase.co', 'http://10.0.2.2:54321']) {
      expect(AppConfig.parse(url, 'sb_publishable_fixture'), isNotNull);
    }
  });

  test('rejects placeholders, privileged keys, and insecure remote URLs', () {
    expect(
      AppConfig.parse(
        'https://YOUR_PROJECT.supabase.co',
        'sb_publishable_fixture',
      ),
      isNull,
    );
    expect(
      AppConfig.parse('https://demo.supabase.co', 'sb_secret_fixture'),
      isNull,
    );
    expect(
      AppConfig.parse('http://demo.supabase.co', 'sb_publishable_fixture'),
      isNull,
    );
    expect(
      AppConfig.parse('https://demo.supabase.co', 'sb_publishable_YOUR_KEY'),
      isNull,
    );
  });
}
