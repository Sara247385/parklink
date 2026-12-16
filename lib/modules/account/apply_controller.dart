import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/auth_result.dart';
import '../../data/services/api_service.dart';
import '../../data/services/storage_service.dart';

/// Owner asks for police or lot admin access. A platform admin approves it
/// manually (FR-5, FR-45); until then the person keeps the owner app.
class ApplyController extends GetxController {
  final _api = Get.find<ApiService>();
  final _storage = Get.find<StorageService>();

  final role = UserRole.police.obs;
  final formKey = GlobalKey<FormState>();
  final badge = TextEditingController();
  final station = TextEditingController();
  final lotName = TextEditingController();
  final busy = false.obs;

  String? required(String? v) => (v == null || v.trim().isEmpty) ? 'err_required'.tr : null;

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    busy.value = true;
    try {
      await _api.applyForRole(
        role: role.value,
        badgeId: badge.text.trim(),
        station: station.text.trim(),
        lotName: lotName.text.trim(),
      );
      await _storage.setAccount(await _api.refreshAccount());
      Get.back(result: true);
      Get.snackbar('apply_title'.tr, 'apply_sent'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    badge.dispose();
    station.dispose();
    lotName.dispose();
    super.onClose();
  }
}
