import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/police_report.dart';
import '../../data/services/api_service.dart';

class PoliceReportController extends GetxController {
  final _api = Get.find<ApiService>();
  final _picker = ImagePicker();

  late final ScanLookup lookup = (Get.arguments as Map)['lookup'] as ScanLookup;
  late final String token = (Get.arguments as Map)['token'] as String;

  static const deadlineOptions = [5, 10, 15, 30]; // FR-36
  final reason = Rxn<PoliceReason>();
  final deadline = 15.obs;
  final photos = <String>[].obs;
  final position = Rxn<Position>();
  final gpsText = ''.obs;
  final locationNote = TextEditingController();
  final busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    gpsText.value = 'gps_getting'.tr;
    captureLocation();
  }

  Future<void> captureLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception('off');
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) throw Exception('denied');
     position.value = await Geolocator.getCurrentPosition(
  desiredAccuracy: LocationAccuracy.high,
);
      gpsText.value = 'gps_ok'.tr;
    } catch (_) {
      gpsText.value = 'gps_unavailable'.tr;
    }
  }

  Future<void> addPhoto(ImageSource source) async {
    if (photos.length >= 3) return;
    final x = await _picker.pickImage(source: source, imageQuality: 70, maxWidth: 1600);
    if (x != null) photos.add(x.path);
  }

  void removePhoto(int i) => photos.removeAt(i);

  Future<void> submit() async {
    if (reason.value == null) {
      Get.snackbar('error'.tr, 'pick_reason_first'.tr);
      return;
    }
    busy.value = true;
    try {
      await _api.submitReport(
        token: token,
        reason: reason.value!,
        photos: photos.toList(),
        deadlineMinutes: deadline.value,
        lat: position.value?.latitude,
        lng: position.value?.longitude,
        locationNote: locationNote.text.trim().isEmpty ? null : locationNote.text.trim(),
      );
      Get.until((r) => r.settings.name == AppRoutes.policeHome);
      Get.snackbar('report_title'.tr, 'report_sent'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    locationNote.dispose();
    super.onClose();
  }
}
