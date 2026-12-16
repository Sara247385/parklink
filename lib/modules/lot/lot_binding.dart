import 'package:get/get.dart';

import 'lot_check_controller.dart';
import 'lot_controller.dart';

class LotBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LotController());
}

class LotCheckBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LotCheckController());
}
