import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flutter/services.dart';

import '../../data/models/parking_lot.dart';
import '../../data/models/permit.dart';
import '../../data/services/api_service.dart';

class LotController extends GetxController {
  final _api = Get.find<ApiService>();

  final lot = Rxn<ParkingLot>();
  final dashboard = Rxn<LotDashboard>();
  final loading = true.obs;
  final busy = false.obs;
  final days = 7.obs;
  final permits = <Permit>[].obs;

  // permit form
  final permitLabel = TextEditingController();
  final permitType = PermitType.staff.obs;
  final permitDays = 30.obs;

  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final address = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    load();
    ever(days, (_) => _loadDashboard());
  }

  Future<void> load() async {
    loading.value = true;
    try {
      lot.value = await _api.getMyLot();
      if (lot.value != null) {
        await _loadDashboard();
        await loadPermits();
      }
    } finally {
      loading.value = false;
    }
  }

  Future<void> _loadDashboard() async {
    if (lot.value == null) return;
    dashboard.value = await _api.getLotDashboard(days.value);
  }

  Future<void> loadPermits() async => permits.assignAll(await _api.getLotPermits());

  /// Returns the created permit so the view can show its invite code.
  Future<Permit?> issuePermit() async {
    if (permitLabel.text.trim().isEmpty) {
      Get.snackbar('error'.tr, 'err_required'.tr);
      return null;
    }
    busy.value = true;
    try {
      final p = await _api.issuePermit(
        label: permitLabel.text,
        type: permitType.value,
        validDays: permitDays.value,
      );
      permitLabel.clear();
      await loadPermits();
      return p;
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
      return null;
    } finally {
      busy.value = false;
    }
  }

  Future<void> revoke(Permit p) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text('revoke'.tr),
      content: Text('revoke_confirm'.tr),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () => Get.back(result: true),
          child: Text('confirm'.tr),
        ),
      ],
    ));
    if (ok != true) return;
    await _api.revokePermit(p.id);
    await loadPermits();
  }

  void copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    Get.snackbar('copy_code'.tr, code);
  }

  String? required(String? v) => (v == null || v.trim().isEmpty) ? 'err_required'.tr : null;

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    busy.value = true;
    try {
      lot.value = await _api.registerLot(name: name.text, address: address.text);
      await _loadDashboard();
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    name.dispose();
    address.dispose();
    permitLabel.dispose();
    super.onClose();
  }
}
