import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/alert_model.dart';
import '../../data/models/permit.dart';
import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';

class HomeController extends GetxController {
  final _api = Get.find<ApiService>();

  final vehicles = <Vehicle>[].obs;
  final alerts = <AlertModel>[].obs;
  final permits = <Permit>[].obs;
  final loading = true.obs;
  StreamSubscription<AlertModel>? _sub;

  final replyingId = RxnString();

  /// Alerts waiting for an answer, newest first (shown in "Needs your reply").
  List<AlertModel> get pending =>
      (alerts.where((a) => a.reply == null).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
          .take(3)
          .toList();

  /// Everything already answered.
  List<AlertModel> get recent => alerts.where((a) => a.reply != null).take(10).toList();

  /// One tap on the home card, same effect as replying on the alert screen.
  Future<void> quickReply(AlertModel a, QuickReply r) async {
    replyingId.value = a.id;
    try {
      await _api.sendReply(a.id, r);
      final i = alerts.indexWhere((x) => x.id == a.id);
      if (i != -1) {
        alerts[i] = alerts[i].copyWith(reply: r, status: AlertStatus.acknowledged, respondedAt: DateTime.now());
      }
      Get.snackbar('quick_reply'.tr, 'reply_sent'.tr);
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      replyingId.value = null;
    }
  }

  bool get canAddVehicle => vehicles.length < AppConfig.maxVehicles;

  Vehicle? vehicleFor(String id) => vehicles.firstWhereOrNull((v) => v.id == id);

  @override
  void onInit() {
    super.onInit();
    load();
    _sub = _api.incomingAlerts.listen(_onIncoming);
  }

  Future<void> load() async {
    loading.value = true;
    try {
      final v = _api.getVehicles();
      final a = _api.getAlerts(limit: 10);
      vehicles.assignAll(await v);
      alerts.assignAll(await a);
      permits.assignAll(await _api.getMyPermits());
    } finally {
      loading.value = false;
    }
  }

  void _onIncoming(AlertModel a) {
    // Re-notifications carry the same id: update in place instead of duplicating.
    final i = alerts.indexWhere((x) => x.id == a.id);
    i == -1 ? alerts.insert(0, a) : alerts[i] = a;
    Get.snackbar(
      a.escalationLevel > 0 ? 'esc_reminder'.trParams({'n': '${a.escalationLevel}'}) : 'alert_new'.tr,
      a.reason.trKey.tr,
      icon: const Icon(Icons.notifications_active_outlined),
      duration: const Duration(seconds: 6),
      onTap: (_) => openAlert(a),
    );
  }

  Future<void> openAlert(AlertModel a) async {
    await Get.toNamed(AppRoutes.alert, arguments: a);
    await load();
  }

  Future<void> addVehicle() async {
    final v = await Get.toNamed(AppRoutes.addVehicle);
    if (v is Vehicle) {
      vehicles.add(v);
      await openQr(v); // straight to the sticker after registering
    }
  }

  Future<void> openQr(Vehicle v) async {
    await Get.toNamed(AppRoutes.qr, arguments: v);
    await load();
  }

  Future<void> redeemPermit() async {
    await Get.toNamed(AppRoutes.permitRedeem);
    await load();
  }

  void openHistory(Vehicle v) => Get.toNamed(AppRoutes.history, arguments: v);

  void openSettings() => Get.toNamed(AppRoutes.settings);

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
