import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/alert_model.dart';
import 'alert_controller.dart';

class AlertView extends GetView<AlertController> {
  const AlertView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('alert_title'.tr)),
      body: Obx(() {
        final a = controller.alert.value;
        final v = controller.vehicle;
        final left = controller.left.value;
        final bg = a.isUrgent ? cs.errorContainer : cs.surfaceContainerHigh;
        final fg = a.isUrgent ? cs.onErrorContainer : cs.onSurface;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Icon(reasonIcon(a.reason), size: 32, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(a.reason.trKey.tr,
                    style: t.textTheme.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w700)),
              ),
              if (a.isPolice)
                Chip(avatar: const Icon(Icons.local_police_outlined, size: 18), label: Text('police_report'.tr)),
            ]),
          ),
          if (a.deadlineAt != null && a.reply != QuickReply.moved)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Card(
                color: left == Duration.zero ? cs.errorContainer : cs.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(
                    left == null || left == Duration.zero
                        ? 'deadline_over'.tr
                        : 'move_within'.trParams({'t': formatLeft(left)}),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          if (a.escalationLevel > 0 || a.secondaryNotified)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(spacing: 8, children: [
                if (a.escalationLevel > 0)
                  Chip(
                    avatar: const Icon(Icons.notifications_active_outlined, size: 18),
                    label: Text('esc_reminder'.trParams({'n': '${a.escalationLevel}'})),
                  ),
                if (a.secondaryNotified)
                  Chip(avatar: const Icon(Icons.group_outlined, size: 18), label: Text('esc_secondary'.tr)),
              ]),
            ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(fullTime(a.createdAt)),
            subtitle: Text(timeAgo(a.createdAt)),
          ),
          ListTile(leading: const Icon(Icons.place_outlined), title: Text(a.lotName ?? 'unknown_lot'.tr)),
          if (v != null)
            ListTile(
              leading: const Icon(Icons.directions_car_outlined),
              title: Text(v.plate, textDirection: TextDirection.ltr),
              subtitle: Text('${v.color} ${v.make} ${v.model}'),
            ),
          if (a.note != null && a.note!.isNotEmpty)
            Card(child: ListTile(title: Text(a.note!), subtitle: Text('scanner_note'.tr))),
          if (a.photoUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ClipRRect(borderRadius: BorderRadius.circular(12), child: PhotoImage(a.photoUrl!, fit: BoxFit.contain)),
            ),
          const SizedBox(height: 8),
          SectionTitle('quick_reply'.tr),
          for (final r in controller.replies)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: a.reply == r
                  ? FilledButton.icon(onPressed: null, icon: const Icon(Icons.check), label: Text(r.trKey.tr))
                  : OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: controller.sending.value ? null : () => controller.reply(r),
                      child: Text(r.trKey.tr),
                    ),
            ),
          Text('reply_hint'.tr, style: t.textTheme.bodySmall),
          if (!a.isPolice) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: controller.blockScanner,
              icon: Icon(Icons.block, color: cs.error),
              label: Text('block_scanner'.tr, style: TextStyle(color: cs.error)),
            ),
          ],
        ]);
      }),
    );
  }
}
