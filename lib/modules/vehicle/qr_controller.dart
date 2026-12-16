import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';
import '../../data/services/sticker_pdf.dart';

class QrController extends GetxController {
  final _api = Get.find<ApiService>();

  late final vehicle = (Get.arguments as Vehicle).obs;
  final busy = false.obs;
  final stickerSizeCm = 8.obs; // FR-10: 5 cm or 8 cm

  Future<void> regenerate() async {
    if (!await _confirm('regenerate'.tr, 'regenerate_confirm'.tr)) return;
    await _run(() async {
      vehicle.value = await _api.regenerateQr(vehicle.value.id);
      Get.snackbar('qr_sticker'.tr, 'regenerated'.tr);
    });
  }

  Future<void> setActive(bool active) =>
      _run(() async => vehicle.value = await _api.setVehicleActive(vehicle.value.id, active));

  Future<void> remove() async {
    if (!await _confirm('remove_vehicle'.tr, 'remove_confirm'.tr)) return;
    await _run(() async {
      await _api.removeVehicle(vehicle.value.id);
      Get.back();
    });
  }

  Future<void> sendTest() => _run(() async {
        await _api.sendTestAlert(vehicle.value.id);
        Get.snackbar('send_test'.tr, 'test_sent'.tr);
      });

  Future<void> printSticker() => _run(() async {
        final bytes = await StickerPdf.build(vehicle.value, sizeCm: stickerSizeCm.value);
        await Printing.layoutPdf(onLayout: (_) async => bytes, name: 'parklink-sticker');
      });

  Future<void> shareSticker() => _run(() async {
        final bytes = await StickerPdf.build(vehicle.value, sizeCm: stickerSizeCm.value);
        await Printing.sharePdf(bytes: bytes, filename: 'parklink-sticker-${stickerSizeCm.value}cm.pdf');
      });

  Future<void> _run(Future<void> Function() action) async {
    busy.value = true;
    try {
      await action();
    } on ApiException catch (e) {
      Get.snackbar('error'.tr, e.message.tr);
    } finally {
      busy.value = false;
    }
  }

  Future<bool> _confirm(String title, String body) async =>
      await Get.dialog<bool>(AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Get.back(result: true),
            child: Text('confirm'.tr),
          ),
        ],
      )) ??
      false;
}
