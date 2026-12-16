import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/services/api_service.dart';

class AddVehicleController extends GetxController {
  final _api = Get.find<ApiService>();

  final formKey = GlobalKey<FormState>();
  final plate = TextEditingController();
  final make = TextEditingController();
  final model = TextEditingController();
  final color = TextEditingController();
  final saving = false.obs;
  final photoPath = RxnString();

  Future<void> pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 1200);
    if (x != null) photoPath.value = x.path;
  }

  String? required(String? v) => (v == null || v.trim().isEmpty) ? 'err_required'.tr : null;

  String? plateValidator(String? v) {
    final r = required(v);
    if (r != null) return r;
    return v!.replaceAll(RegExp(r'[\s-]'), '').length < 3 ? 'err_plate'.tr : null;
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    saving.value = true;
    try {
      final v = await _api.addVehicle(
        plate: plate.text,
        make: make.text,
        model: model.text,
        color: color.text,
        photoPath: photoPath.value,
      );
      Get.back(result: v);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    for (final c in [plate, make, model, color]) {
      c.dispose();
    }
    super.onClose();
  }
}
