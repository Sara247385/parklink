import 'package:get/get.dart';

import '../../data/services/api_service.dart';
import '../../data/services/mock_api_service.dart';

/// App-wide singletons. Replace MockApiService with a Firebase- or
/// REST-backed implementation of [ApiService] – nothing else changes.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiService>(MockApiService(), permanent: true);
  }
}
