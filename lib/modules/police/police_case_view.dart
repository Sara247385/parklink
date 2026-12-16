import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parklink/data/models/alert_model.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/police_report.dart';
import 'police_case_controller.dart';

class PoliceCaseView extends GetView<PoliceCaseController> {
  const PoliceCaseView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('case_title'.tr)),
      body: Obx(() {
        final r = controller.report.value;
        final left = controller.left.value;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: r.isOverdue ? cs.errorContainer : cs.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.reason.trKey.tr, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('cstatus_${r.status.name}'.tr),
              if (r.isOpen) ...[
                const SizedBox(height: 8),
                Text(
                  left != null
                      ? 'deadline_in'.trParams({'t': formatLeft(left)})
                      : 'deadline_passed'.tr,
                  style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.directions_car_outlined),
            title: Text('${r.color} ${r.make}'),
            subtitle: Text('${'vehicle_id'.tr}: ${r.vehicleRef}, ...${r.plateTail}'),
          ),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: Text('${'officer'.tr}: ${r.officerId}'),
          ),
          if (r.lat != null || r.locationNote != null)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text([
                if (r.locationNote != null) r.locationNote!,
                if (r.lat != null) '${r.lat!.toStringAsFixed(5)}, ${r.lng!.toStringAsFixed(5)}',
              ].join('\n')),
            ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text('owner_status'.tr),
            subtitle: Text(r.ownerReply == null ? 'no_reply'.tr : r.ownerReply!.trKey.tr),
          ),
          if (r.photos.isNotEmpty)
            SizedBox(
              height: 96,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final p in r.photos)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: PhotoImage(p, width: 96, height: 96)),
                  ),
              ]),
            ),
          SectionTitle('case_title'.tr),
          for (final (i, e) in r.timeline.indexed) _TimelineRow(event: e, last: i == r.timeline.length - 1),
          const SizedBox(height: 16),
          if (r.isOpen) ...[
            if (!controller.canEscalate)
              Text('esc_locked'.tr, style: t.textTheme.bodySmall)
            else ...[
              FilledButton.icon(
                onPressed: controller.busy.value ? null : () => controller.escalate(Escalation.challan),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text('esc_challan'.tr),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: controller.busy.value ? null : () => controller.escalate(Escalation.tow),
                icon: const Icon(Icons.rv_hookup),
                label: Text('esc_tow'.tr),
              ),
            ],
          ] else if (r.outcome != null)
            ListTile(leading: const Icon(Icons.flag_outlined), title: Text('${'outcome'.tr}: ${r.outcome}')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: controller.exportPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text('export_pdf'.tr),
          ),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lock_outline, size: 18, color: cs.outline),
            const SizedBox(width: 8),
            Expanded(child: Text('owner_hidden'.tr, style: t.textTheme.bodySmall)),
          ]),
        ]);
      }),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event, required this.last});
  final TimelineEvent event;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final note = event.note == null ? '' : ' (${_note(event.note!)})';
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 28,
          child: Column(children: [
            const SizedBox(height: 6),
            Icon(Icons.circle, size: 12, color: cs.primary),
            if (!last) Expanded(child: Container(width: 2, color: cs.outlineVariant)),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${event.trKey.tr}$note', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(fullTime(event.at), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
      ]),
    );
  }

  /// Notes are enum names (reply or escalation type); show them translated.
  String _note(String n) {
    for (final k in ['reply_$n', 'esc_$n']) {
      if (k.tr != k) return k.tr;
    }
    return n;
  }
}
