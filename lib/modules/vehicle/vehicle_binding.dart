import 'package:get/get.dart';

import 'add_vehicle_controller.dart';
import 'qr_controller.dart';

class AddVehicleBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => AddVehicleController());
}

class QrBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => QrController());
}
