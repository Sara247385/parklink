import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/hotspot.dart';
import '../../data/services/api_service.dart';

class HotspotController extends GetxController {
  final _api = Get.find<ApiService>();

  final report = Rxn<HotspotReport>();
  final days = 30.obs;

  @override
  void onInit() {
    super.onInit();
    load();
    ever(days, (_) => load());
  }

  Future<void> load() async => report.value = await _api.getHotspots(days.value);

  void copyCsv() {
    final r = report.value;
    if (r == null) return;
    Clipboard.setData(ClipboardData(text: r.toCsv()));
    Get.snackbar('hotspot_title'.tr, 'csv_copied'.tr);
  }
}
