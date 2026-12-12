import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_lab_challenges/services/cache_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Cache round trip', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheService();
    await cache.save('test', {'total': 1});
    expect((await cache.read('test'))?['data'], {'total': 1});
  });
}
