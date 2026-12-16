import 'package:get/get.dart';

import 'hotspot_controller.dart';
import 'police_case_controller.dart';
import 'police_home_controller.dart';
import 'police_report_controller.dart';
import 'police_scan_controller.dart';

class PoliceHomeBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => PoliceHomeController());
}

class PoliceScanBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => PoliceScanController());
}

class PoliceReportBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => PoliceReportController());
}

class PoliceCaseBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => PoliceCaseController());
}

class HotspotBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => HotspotController());
}
