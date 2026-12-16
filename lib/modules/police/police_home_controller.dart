import 'dart:async';

import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/police_report.dart';
import '../../data/services/api_service.dart';

class PoliceHomeController extends GetxController {
  final _api = Get.find<ApiService>();

  final reports = <PoliceReport>[].obs;
  final loading = true.obs;
  Timer? _poll;

  List<PoliceReport> get active => reports.where((r) => r.isOpen).toList();
  List<PoliceReport> get closed => reports.where((r) => !r.isOpen).toList();

  @override
  void onInit() {
    super.onInit();
    load();
    // Owner responses arrive while the officer is on patrol: keep statuses fresh.
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => load(silent: true));
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) loading.value = true;
    try {
      reports.assignAll(await _api.getReports());
    } finally {
      loading.value = false;
    }
  }

  Future<void> scan() async {
    await Get.toNamed(AppRoutes.policeScan);
    await load();
  }

  Future<void> openCase(PoliceReport r) async {
    await Get.toNamed(AppRoutes.policeCase, arguments: r);
    await load();
  }

  @override
  void onClose() {
    _poll?.cancel();
    super.onClose();
  }
}
