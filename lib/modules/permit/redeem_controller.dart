import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';

/// Owner links one of their vehicles to a permit code given by a lot admin.
class RedeemController extends GetxController {
  final _api = Get.find<ApiService>();

  final code = TextEditingController();
  final vehicles = <Vehicle>[].obs;
  final vehicleId = RxnString();
  final busy = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    vehicles.assignAll(await _api.getVehicles());
    if (vehicles.isNotEmpty) vehicleId.value = vehicles.first.id;
  }

  Future<void> redeem() async {
    if (code.text.trim().isEmpty || vehicleId.value == null) {
      Get.snackbar('error'.tr, 'err_required'.tr);
      return;
    }
    busy.value = true;
    try {
      await _api.redeemPermit(code: code.text, vehicleId: vehicleId.value!);
      Get.back(result: true);
      Get.snackbar('permits'.tr, 'permit_redeemed'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    code.dispose();
    super.onClose();
  }
}
