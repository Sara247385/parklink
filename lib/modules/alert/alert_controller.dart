import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/alert_model.dart';
import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';
import '../home/home_controller.dart';

class AlertController extends GetxController {
  final _api = Get.find<ApiService>();

  late final alert = (Get.arguments as AlertModel).obs;
  final sending = false.obs;
  final left = Rxn<Duration>(); // police deadline countdown
  Timer? _tick;
  StreamSubscription<AlertModel>? _sub;

  Vehicle? get vehicle =>
      Get.isRegistered<HomeController>() ? Get.find<HomeController>().vehicleFor(alert.value.vehicleId) : null;

  /// Replies offered: "I've moved my car" only for police reports.
  List<QuickReply> get replies => [
        for (final r in QuickReply.values)
          if (r != QuickReply.moved || alert.value.reportId != null) r,
      ];

  @override
  Future<void> onInit() async {
    super.onInit();
    _updateLeft();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _updateLeft());
    // Re-notifications and backup-contact updates for this alert.
    _sub = _api.incomingAlerts.listen((a) {
      if (a.id == alert.value.id) alert.value = a;
    });
  }

  @override
  Future<void> onReady() async {
    super.onReady();
    // Lets the scanner's page / police case show "Owner has seen it".
    if (alert.value.isNew) {
      alert.value = alert.value.copyWith(status: AlertStatus.seen);
      await _api.markSeen(alert.value.id);
    }
  }

  void _updateLeft() {
    final d = alert.value.deadlineAt;
    if (d == null || alert.value.reply == QuickReply.moved) return left.value = null;
    final diff = d.difference(DateTime.now());
    left.value = diff.isNegative ? Duration.zero : diff;
  }

  /// One-tap reply; relayed to the scanner or police case without revealing identity.
  Future<void> reply(QuickReply r) async {
    sending.value = true;
    try {
      await _api.sendReply(alert.value.id, r);
      alert.value = alert.value.copyWith(reply: r, status: AlertStatus.acknowledged, respondedAt: DateTime.now());
      Get.snackbar('quick_reply'.tr, 'reply_sent'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      sending.value = false;
    }
  }

  /// FR-15: block the scanner's phone without ever seeing it.
  Future<void> blockScanner() async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text('block_scanner'.tr),
      content: Text('block_confirm'.tr),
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
    try {
      await _api.blockScanner(alert.value.id);
      Get.snackbar('block_scanner'.tr, 'scanner_blocked'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    }
  }

  @override
  void onClose() {
    _tick?.cancel();
    _sub?.cancel();
    super.onClose();
  }
}
