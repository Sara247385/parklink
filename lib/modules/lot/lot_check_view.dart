import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/models/permit.dart';
import 'lot_check_controller.dart';

class LotCheckView extends GetView<LotCheckController> {
  const LotCheckView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('check_title'.tr)),
      body: Column(children: [
        Expanded(
          flex: 3,
          child: ClipRect(
            child: MobileScanner(
              onDetect: (c) => controller.onDetect(c.barcodes.firstOrNull?.rawValue),
              errorBuilder: (_, __, ___) => Center(child: Text('camera_denied'.tr)),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: controller.manual,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: 'enter_code'.tr, hintText: 'PK482X'),
                onSubmitted: (_) => controller.checkManual(),
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => FilledButton(
                  onPressed: controller.busy.value ? null : controller.checkManual,
                  child: Text('check_vehicle'.tr),
                )),
            Obx(() {
              final e = controller.error.value;
              final r = controller.result.value;
              if (e != null) {
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(e, style: TextStyle(color: t.colorScheme.error)),
                );
              }
              return r == null ? const SizedBox.shrink() : _ResultCard(r: r);
            }),
          ]),
        ),
      ]),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.r});
  final PermitCheckResult r;

  @override
  Widget build(BuildContext context) {
    // Status is never conveyed by colour alone: icon + text as well.
    final (color, icon, key) = switch (r.check) {
      PermitCheck.authorized => (const Color(0xFF1F7A4D), Icons.check_circle, 'check_authorized'),
      PermitCheck.expired => (const Color(0xFFB26A00), Icons.history_toggle_off, 'check_expired'),
      PermitCheck.notAuthorized => (const Color(0xFFC4251C), Icons.cancel, 'check_not_authorized'),
    };
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(key.tr, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text('${r.color} ${r.make}, ...${r.plateTail}'),
            Text('${'vehicle_id'.tr}: ${r.vehicleRef}', textDirection: TextDirection.ltr),
            if (r.permitLabel != null) Text(r.permitLabel!),
          ]),
        ),
      ]),
    );
  }
}
