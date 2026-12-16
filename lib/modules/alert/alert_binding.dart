import 'package:get/get.dart';

import 'alert_controller.dart';

class AlertBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => AlertController());
}
