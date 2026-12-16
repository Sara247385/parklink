import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/alert_model.dart';
import 'hotspot_controller.dart';

class HotspotView extends GetView<HotspotController> {
  const HotspotView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('hotspot_title'.tr),
        actions: [IconButton(icon: const Icon(Icons.copy_all_outlined), tooltip: 'copy_csv'.tr, onPressed: controller.copyCsv)],
      ),
      body: Obx(() {
        final r = controller.report.value;
        return ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<int>(
            segments: [
              for (final d in [7, 30, 90]) ButtonSegment(value: d, label: Text('last_n_days'.trParams({'n': '$d'}))),
            ],
            selected: {controller.days.value},
            onSelectionChanged: (s) => controller.days.value = s.first,
          ),
          const SizedBox(height: 8),
          Text('hotspot_hint'.tr, style: t.textTheme.bodySmall),
          if (r == null)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else ...[
            SectionTitle('peak_hours'.tr),
            SizedBox(
              height: 80,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var h = 0; h < 24; h++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Container(
                          height: 3 + 74 * r.byHour[h] / r.byHour.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30),
                          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
            SectionTitle('hotspots'.tr),
            for (final (i, h) in r.hotspots.indexed)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 14, child: Text('${i + 1}')),
                      const SizedBox(width: 10),
                      Expanded(child: Text(h.name, style: t.textTheme.titleSmall)),
                      Text('${h.incidents}', style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: Icon(reasonIcon(h.topReason), size: 16),
                     label: Text(h.topReason.trKey.tr),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('${'avg_response'.tr}: ${'min_short'.trParams({'n': h.avgResponseMin.toStringAsFixed(0)})}'),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('${'resolved_rate'.tr}: ${(h.resolvedRate * 100).round()}%'),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('${'tow_rate'.tr}: ${(h.towRate * 100).round()}%'),
                      ),
                    ]),
                  ]),
                ),
              ),
          ],
        ]);
      }),
    );
  }
}
