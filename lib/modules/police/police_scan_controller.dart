import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../../app/routes/app_routes.dart';
import '../../data/services/api_service.dart';

class PoliceScanController extends GetxController {
  final _api = Get.find<ApiService>();

  final manual = TextEditingController();
  final busy = false.obs;
  final error = RxnString();

  static final _tokenRe = RegExp(r'^[A-Za-z0-9_-]{22,64}$');

  /// Accepts the sticker URL, a bare token, or the short code.
  String? _extract(String raw) {
    final v = raw.trim();
    if (v.startsWith(AppConfig.scanBaseUrl)) return v.substring(AppConfig.scanBaseUrl.length).split(RegExp(r'[?#/]')).first;
    if (_tokenRe.hasMatch(v) || RegExp(r'^[A-Za-z0-9]{6}$').hasMatch(v)) return v;
    return null;
  }

  Future<void> onDetect(String? raw) async {
    if (raw == null || busy.value) return;
    final key = _extract(raw);
    if (key != null) await lookup(key);
  }

  Future<void> lookupManual() async {
    final key = _extract(manual.text);
    if (key == null) {
      error.value = 'err_code_invalid'.tr;
      return;
    }
    await lookup(key);
  }

  Future<void> lookup(String key) async {
    busy.value = true;
    error.value = null;
    try {
      final found = await _api.lookupToken(key);
      if (found == null) {
        error.value = 'err_code_invalid'.tr;
      } else {
        await Get.toNamed(AppRoutes.policeReport, arguments: {'lookup': found, 'token': key});
      }
    } on ApiException catch (e) {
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
