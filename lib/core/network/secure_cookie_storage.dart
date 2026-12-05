import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureCookieStorage implements Storage {
  const SecureCookieStorage(this._storage);

  static const _keyPrefix = 'dsf_session_cookie_';

  final FlutterSecureStorage _storage;

  @override
  Future<void> init(bool persistSession, bool ignoreExpires) async {}

  @override
  Future<String?> read(String key) {
    return _storage.read(key: '$_keyPrefix$key');
  }

  @override
  Future<void> write(String key, String value) {
    return _storage.write(key: '$_keyPrefix$key', value: value);
  }

  @override
  Future<void> delete(String key) {
    return _storage.delete(key: '$_keyPrefix$key');
  }

  @override
  Future<void> deleteAll(List<String> keys) async {
    await Future.wait(
      keys.map((key) => _storage.delete(key: '$_keyPrefix$key')),
    );
  }
}
