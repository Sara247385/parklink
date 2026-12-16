import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

import '../../data/models/police_report.dart';
import '../../data/services/api_service.dart';
import '../../data/services/case_pdf.dart';

class PoliceCaseController extends GetxController {
  final _api = Get.find<ApiService>();

  late final report = (Get.arguments as PoliceReport).obs;
  final left = Rxn<Duration>(); // time until deadline, null once passed
  final busy = false.obs;
  Timer? _tick, _poll;

  /// Escalation is possible only after the deadline, with no resolution.
  bool get canEscalate => report.value.isOverdue;

  @override
  void onInit() {
    super.onInit();
    _updateLeft();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _updateLeft());
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => refresh());
  }

  void _updateLeft() {
    final d = report.value.deadlineAt.difference(DateTime.now());
    left.value = (d.isNegative || !report.value.isOpen) ? null : d;
    report.refresh(); // re-evaluates isOverdue for the buttons
  }

  Future<void> refresh() async {
    final all = await _api.getReports();
    final fresh = all.where((r) => r.id == report.value.id);
    if (fresh.isNotEmpty) report.value = fresh.first;
  }

  Future<void> escalate(Escalation how) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text(how == Escalation.challan ? 'esc_challan'.tr : 'esc_tow'.tr),
      content: Text('tl_escalated'.tr),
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
    busy.value = true;
    try {
      report.value = await _api.escalateReport(report.value.id, how);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  Future<void> exportPdf() async {
    final bytes = await CasePdf.build(report.value);
    await Printing.sharePdf(bytes: bytes, filename: 'parklink-case-${report.value.id}.pdf');
  }

  @override
  void onClose() {
    _tick?.cancel();
    _poll?.cancel();
    super.onClose();
  }
}
