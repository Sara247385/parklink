import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

import '../../data/services/storage_service.dart';

class LockController extends GetxController {
  final _storage = Get.find<StorageService>();
  final _auth = LocalAuthentication();

  static const pinLength = 4;
  final pin = ''.obs;
  final error = RxnString();
  final canBiometric = false.obs;

  @override
  Future<void> onReady() async {
    super.onReady();
    if (!_storage.biometricEnabled) return;
    try {
      canBiometric.value = await _auth.isDeviceSupported() && await _auth.canCheckBiometrics;
    } catch (_) {
      canBiometric.value = false;
    }
    if (canBiometric.value) await biometric();
  }

  void addDigit(String d) {
    if (pin.value.length >= pinLength) return;
    error.value = null;
    pin.value += d;
    if (pin.value.length == pinLength) _check();
  }

  void backspace() {
    if (pin.value.isNotEmpty) pin.value = pin.value.substring(0, pin.value.length - 1);
  }

  void _check() {
    if (_storage.checkPin(pin.value)) return _unlock();
    error.value = 'err_pin'.tr;
    pin.value = '';
  }

  Future<void> biometric() async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'lock_reason'.tr,
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (ok) _unlock();
    } catch (_) {
      canBiometric.value = false;
    }
  }

  void _unlock() => Get.offAllNamed(_storage.homeRoute);
}
