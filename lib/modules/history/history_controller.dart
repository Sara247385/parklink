import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/alert_model.dart';
import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';

class HistoryController extends GetxController {
  final _api = Get.find<ApiService>();

  final vehicle = Get.arguments as Vehicle;
  final items = <AlertModel>[].obs;
  final loading = true.obs;
  final filter = Rxn<AlertReason>();

  List<AlertModel> get filtered =>
      filter.value == null ? items : items.where((a) => a.reason == filter.value).toList();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      items.assignAll(await _api.getAlerts(vehicleId: vehicle.id));
    } finally {
      loading.value = false;
    }
  }

  Future<void> open(AlertModel a) async {
    await Get.toNamed(AppRoutes.alert, arguments: a);
    await load();
  }
}
