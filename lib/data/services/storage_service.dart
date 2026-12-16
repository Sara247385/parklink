import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../app/routes/app_routes.dart';
import '../models/auth_result.dart';

/// Session + PIN live in the platform keystore; harmless UI prefs in GetStorage.
class StorageService extends GetxService {
  final _box = GetStorage();
  final _secure = const FlutterSecureStorage();

  String? _session;
  String? _pin;

  Future<StorageService> init() async {
    _session = await _secure.read(key: 'session');
    _pin = await _secure.read(key: 'pin');
    return this;
  }

  bool get isLoggedIn => _session != null;
  String? get session => _session;

  Future<void> setSession(String? token) async {
    _session = token;
    token == null ? await _secure.delete(key: 'session') : await _secure.write(key: 'session', value: token);
  }

  // ---- role (owner / police / lot admin)
  UserRole get role => UserRole.values.byName(_box.read<String>('role') ?? 'owner');
  UserRole? get pendingRole {
    final v = _box.read<String>('pending_role');
    return v == null ? null : UserRole.values.byName(v);
  }

  Future<void> setAccount(AuthResult r) async {
    await setSession(r.session);
    _box.write('role', r.role.name);
    r.pendingRole == null ? _box.remove('pending_role') : _box.write('pending_role', r.pendingRole!.name);
  }

  /// Where to land after login or unlock.
  String get homeRoute => switch (role) {
        UserRole.owner => AppRoutes.home,
        UserRole.police => AppRoutes.policeHome,
        UserRole.lotAdmin => AppRoutes.lotHome,
      };

  Future<void> logout() async {
    await setSession(null);
    _box.remove('role');
    _box.remove('pending_role');
  }

  // ---- app lock
  bool get lockEnabled => _pin != null;
  bool checkPin(String pin) => _pin == pin;

  Future<void> setPin(String? pin) async {
    _pin = pin;
    pin == null ? await _secure.delete(key: 'pin') : await _secure.write(key: 'pin', value: pin);
    if (pin == null) biometricEnabled = false;
  }

  bool get biometricEnabled => _box.read<bool>('biometric') ?? false;
  set biometricEnabled(bool v) => _box.write('biometric', v);

  String get languageCode => _box.read<String>('lang') ?? 'en';
  set languageCode(String v) => _box.write('lang', v);

  Future<void> clearAll() async {
    await _secure.deleteAll();
    _session = null;
    _pin = null;
    await _box.erase();
  }
}
