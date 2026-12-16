import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../../data/models/permit.dart';
import '../../data/services/api_service.dart';

/// Attendant check: scan the QR or type the short code, see if the vehicle
/// holds a valid permit for this lot. Only an anonymous vehicle ID is shown.
class LotCheckController extends GetxController {
  final _api = Get.find<ApiService>();

  final manual = TextEditingController();
  final busy = false.obs;
  final error = RxnString();
  final result = Rxn<PermitCheckResult>();

  static final _tokenRe = RegExp(r'^[A-Za-z0-9_-]{22,64}$');

  String? _extract(String raw) {
    final v = raw.trim();
    if (v.startsWith(AppConfig.scanBaseUrl)) {
      return v.substring(AppConfig.scanBaseUrl.length).split(RegExp(r'[?#/]')).first;
    }
    return (_tokenRe.hasMatch(v) || RegExp(r'^[A-Za-z0-9]{6}$').hasMatch(v)) ? v : null;
  }

  Future<void> onDetect(String? raw) async {
    if (raw == null || busy.value) return;
    final key = _extract(raw);
    if (key != null) await check(key);
  }

  Future<void> checkManual() async {
    final key = _extract(manual.text);
    if (key == null) {
      error.value = 'err_code_invalid'.tr;
      return;
    }
    await check(key);
  }

  Future<void> check(String key) async {
    busy.value = true;
    error.value = null;
    try {
      result.value = await _api.checkPermit(key);
    } on ApiException catch (e) {
      result.value = null;
      error.value = e.message.tr;
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    manual.dispose();
    super.onClose();
  }
}
