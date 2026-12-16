import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../../data/services/api_service.dart';
import '../../data/services/storage_service.dart';

class AuthController extends GetxController {
  final _api = Get.find<ApiService>();
  final _storage = Get.find<StorageService>();

  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();

  final codeSent = false.obs;
  final loading = false.obs;
  final error = RxnString();
  final resendIn = 0.obs;
  Timer? _timer;

  String get _digits => phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
  String get phone => '${AppConfig.defaultDialCode}$_digits';

  Future<void> sendOtp() async {
    if (_digits.length != 10) {
      error.value = 'err_phone'.tr;
      return;
    }
    await _run(() async {
      await _api.requestOtp(phone);
      codeSent.value = true;
      _startResendTimer();
    });
  }

  Future<void> verifyOtp() async {
    if (otpCtrl.text.length != 6) {
      error.value = 'err_otp'.tr;
      return;
    }
    await _run(() async {
      final account = await _api.verifyOtp(phone, otpCtrl.text);
      await _storage.setAccount(account);
      Get.offAllNamed(_storage.homeRoute); // owner, police or lot admin

    });
  }

  void editPhone() {
    codeSent.value = false;
    otpCtrl.clear();
    error.value = null;
  }

  void _startResendTimer() {
    resendIn.value = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (--resendIn.value <= 0) t.cancel();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    error.value = null;
    loading.value = true;
    try {
      await action();
    } on ApiException catch (e) {
      error.value = e.message.tr;
    } catch (_) {
      error.value = 'error'.tr;
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    phoneCtrl.dispose();
    otpCtrl.dispose();
    super.onClose();
  }
}
