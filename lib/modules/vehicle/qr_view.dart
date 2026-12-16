import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'qr_controller.dart';

class QrView extends GetView<QrController> {
  const QrView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('qr_sticker'.tr)),
      body: Obx(() {
        final v = controller.vehicle.value;
        final busy = controller.busy.value;
        return ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.colorScheme.outlineVariant),
              ),
              child: v.isActive
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      QrImageView(data: v.qr!.scanUrl, size: 220, backgroundColor: Colors.white),
                      const SizedBox(height: 4),
                      SelectableText(v.qr!.shortCode,
                          style: const TextStyle(color: Colors.black, fontSize: 20, letterSpacing: 4, fontWeight: FontWeight.w700)),
                    ])
                  : SizedBox(
                      width: 220,
                      height: 220,
                      child: Center(child: Icon(Icons.qr_code_2, size: 96, color: t.colorScheme.outlineVariant)),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text(v.isActive ? 'qr_privacy'.tr : 'qr_inactive'.tr, textAlign: TextAlign.center, style: t.textTheme.bodySmall),
          const SizedBox(height: 20),
          Text('sticker_size'.tr, style: t.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 5, label: Text('5 cm')),
              ButtonSegment(value: 8, label: Text('8 cm')),
            ],
            selected: {controller.stickerSizeCm.value},
            onSelectionChanged: (s) => controller.stickerSizeCm.value = s.first,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: v.isActive && !busy ? controller.printSticker : null,
                icon: const Icon(Icons.print_outlined),
                label: Text('print'.tr),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: v.isActive && !busy ? controller.shareSticker : null,
                icon: const Icon(Icons.ios_share),
                label: Text('share_pdf'.tr),
              ),
            ),
          ]),
          const Divider(height: 40),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Text('send_test'.tr),
            enabled: v.isActive && !busy,
            onTap: controller.sendTest,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.power_settings_new),
            title: Text('sticker_active'.tr),
            value: v.status.name == 'active',
            onChanged: busy ? null : controller.setActive,
          ),
          ListTile(
            leading: const Icon(Icons.autorenew),
            title: Text('regenerate'.tr),
            subtitle: Text('regenerate_sub'.tr),
            enabled: !busy,
            onTap: controller.regenerate,
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: t.colorScheme.error),
            title: Text('remove_vehicle'.tr, style: TextStyle(color: t.colorScheme.error)),
            subtitle: Text('remove_sub'.tr),
            enabled: !busy,
            onTap: controller.remove,
          ),
        ]);
      }),
    );
  }
}
