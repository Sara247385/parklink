import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'police_scan_controller.dart';

class PoliceScanView extends GetView<PoliceScanController> {
  const PoliceScanView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('scan_title'.tr)),
      body: Column(children: [
        Expanded(
          flex: 3,
          child: ClipRect(
            child: MobileScanner(
              onDetect: (capture) => controller.onDetect(capture.barcodes.firstOrNull?.rawValue),
              errorBuilder: (_, __, ___) => Center(child: Text('camera_denied'.tr)),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('scan_hint'.tr, style: t.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: controller.manual,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: 'enter_code'.tr, hintText: 'PK482X'),
                onSubmitted: (_) => controller.lookupManual(),
              ),
            ),
            Obx(() => controller.error.value == null
                ? const SizedBox(height: 12)
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(controller.error.value!, style: TextStyle(color: t.colorScheme.error)),
                  )),
            Obx(() => FilledButton(
                  onPressed: controller.busy.value ? null : controller.lookupManual,
                  child: Text('lookup'.tr),
                )),
          ]),
        ),
      ]),
    );
  }
}
