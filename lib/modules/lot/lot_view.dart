import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/alert_model.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/parking_lot.dart';
import '../../data/models/permit.dart';
import 'lot_controller.dart';

class LotView extends GetView<LotController> {
  const LotView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final lot = controller.lot.value;
      if (lot == null) return _register(context);
      return DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: Text(lot.name),
            actions: const [AccountMenu()],
            bottom: TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
              Tab(text: 'tab_overview'.tr),
              Tab(text: 'tab_incidents'.tr),
              Tab(text: 'tab_permits'.tr),
              Tab(text: 'tab_settings'.tr),
            ]),
          ),
          body: TabBarView(children: [
            _Overview(controller: controller),
            _Incidents(controller: controller),
            _Permits(controller: controller),
            _Settings(lot: lot),
          ]),
        ),
      );
    });
  }

  Widget _register(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('lot_title'.tr), actions: const [AccountMenu()]),
        body: Form(
          key: controller.formKey,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Text('register_lot'.tr, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.name,
              validator: controller.required,
              decoration: InputDecoration(labelText: 'lot_name'.tr),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.address,
              validator: controller.required,
              decoration: InputDecoration(labelText: 'lot_address'.tr),
            ),
            const SizedBox(height: 24),
            Obx(() => FilledButton(
                  onPressed: controller.busy.value ? null : controller.register,
                  child: Text('lot_register_btn'.tr),
                )),
          ]),
        ),
      );
}

class _Overview extends StatelessWidget {
  const _Overview({required this.controller});
  final LotController controller;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Obx(() {
      final d = controller.dashboard.value;
      return ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 7, label: Text('last_n_days'.trParams({'n': '7'}))),
            ButtonSegment(value: 30, label: Text('last_n_days'.trParams({'n': '30'}))),
          ],
          selected: {controller.days.value},
          onSelectionChanged: (s) => controller.days.value = s.first,
        ),
        const SizedBox(height: 16),
        if (d == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${d.total}', style: t.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('total_incidents'.tr)),
          ]),
          SectionTitle('incidents_by_day'.tr),
          _DayBars(days: d.byDay),
          SectionTitle('peak_hours'.tr),
          _HourBars(byHour: d.byHour),
          SectionTitle('by_reason'.tr),
          if (d.byReason.isEmpty) Text('no_incidents'.tr),
          for (final e in (d.byReason.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
            _ReasonBar(reason: e.key, count: e.value, max: d.byReason.values.reduce((a, b) => a > b ? a : b)),
          SectionTitle('repeat_vehicles'.tr),
          Text('repeat_hint'.tr, style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          if (d.repeat.isEmpty) Text('no_repeat'.tr),
          for (final r in d.repeat)
            Card(
              child: ListTile(
                leading: const Icon(Icons.repeat),
                title: Text(r.ref, textDirection: ui.TextDirection.ltr),
                trailing: Text('${r.count}x', style: t.textTheme.titleMedium),
              ),
            ),
          const SizedBox(height: 8),
          Text('sample_data'.tr, style: t.textTheme.bodySmall),
        ],
      ]);
    });
  }
}

/// Simple bar chart, no chart package needed.
class _DayBars extends StatelessWidget {
  const _DayBars({required this.days});
  final List<DayCount> days;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final max = days.fold<int>(1, (m, d) => d.count > m ? d.count : m);
    return SizedBox(
      height: 120,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final d in days)
          Expanded(
            child: Tooltip(
              message: '${DateFormat('d MMM').format(d.day)}: ${d.count}',
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Container(
                  height: 4 + 112 * d.count / max,
                  decoration: BoxDecoration(
                    color: d.count == max ? cs.secondary : cs.primary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _ReasonBar extends StatelessWidget {
  const _ReasonBar({required this.reason, required this.count, required this.max});
  final AlertReason reason;
  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(reasonIcon(reason), size: 20),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(reason.trKey.tr, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: count / max, minHeight: 10, color: cs.primary),
          ),
        ),
        SizedBox(width: 32, child: Text('$count', textAlign: TextAlign.end)),
      ]),
    );
  }
}

class _Incidents extends StatelessWidget {
  const _Incidents({required this.controller});
  final LotController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.dashboard.value?.incidents ?? const <LotIncident>[];
      if (list.isEmpty) return Center(child: Text('no_incidents'.tr));
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final x = list[i];
          return Card(
            child: ListTile(
              leading: Icon(reasonIcon(x.reason)),
              title: Text(x.reason.trKey.tr),
              subtitle: Text('${x.vehicleRef}, ${fullTime(x.at)}'),
              trailing: Chip(
                visualDensity: VisualDensity.compact,
                label: Text(x.resolved ? 'resolved'.tr : 'open'.tr),
              ),
            ),
          );
        },
      );
    });
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.lot});
  final ParkingLot lot;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      ListTile(leading: const Icon(Icons.apartment), title: Text(lot.name), subtitle: Text(lot.address)),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('lot_code'.tr, style: t.textTheme.labelLarge),
            Row(children: [
              Expanded(
                child: SelectableText(lot.code,
                    textDirection: ui.TextDirection.ltr,
                    style: t.textTheme.headlineMedium?.copyWith(letterSpacing: 3, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => Clipboard.setData(ClipboardData(text: lot.code)),
              ),
            ]),
            Text('lot_code_hint'.tr, style: t.textTheme.bodySmall),
          ]),
        ),
      ),
    ]);
  }
}

/// 24-bucket bar chart for peak hours.
class _HourBars extends StatelessWidget {
  const _HourBars({required this.byHour});
  final List<int> byHour;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final max = byHour.fold<int>(1, (m, v) => v > m ? v : m);
    return Column(children: [
      SizedBox(
        height: 90,
        child: Directionality(
          textDirection: ui.TextDirection.ltr, // time axis reads left to right in every language
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var h = 0; h < 24; h++)
              Expanded(
                child: Tooltip(
                  message: '$h:00, ${byHour[h]}',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Container(
                      height: 3 + 84 * byHour[h] / max,
                      decoration: BoxDecoration(
                        color: byHour[h] == max ? cs.secondary : cs.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
      const Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('0', style: TextStyle(fontSize: 11)),
          Text('6', style: TextStyle(fontSize: 11)),
          Text('12', style: TextStyle(fontSize: 11)),
          Text('18', style: TextStyle(fontSize: 11)),
          Text('23', style: TextStyle(fontSize: 11)),
        ]),
      ),
    ]);
  }
}

class _Permits extends StatelessWidget {
  const _Permits({required this.controller});
  final LotController controller;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Obx(() {
      final list = controller.permits;
      return ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _issueSheet(context),
              icon: const Icon(Icons.add_card),
              label: Text('issue_permit'.tr),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => Get.toNamed(AppRoutes.lotCheck),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text('check_vehicle'.tr),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text('lot_permit_hint'.tr, style: t.textTheme.bodySmall),
        const SizedBox(height: 12),
        if (list.isEmpty) Text('no_permits'.tr),
        for (final p in list)
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(p.label),
              subtitle: Text(
                '${'ptype_${p.type.name}'.tr}, ${'pstatus_${p.effective.name}'.tr}\n'
                '${p.vehicleRef != null ? '${p.vehicleRef}, ' : ''}${'permit_valid_until'.trParams({'d': DateFormat('d MMM yyyy').format(p.validUntil)})}',
              ),
              isThreeLine: true,
              trailing: p.effective == PermitStatus.invited
                  ? IconButton(icon: const Icon(Icons.copy), onPressed: () => controller.copyCode(p.code))
                  : p.effective == PermitStatus.active
                      ? TextButton(onPressed: () => controller.revoke(p), child: Text('revoke'.tr))
                      : null,
            ),
          ),
      ]);
    });
  }

  Future<void> _issueSheet(BuildContext context) async {
    final c = controller;
    final created = await Get.bottomSheet<Permit>(
      Container(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Obx(() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('issue_permit'.tr, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(controller: c.permitLabel, decoration: InputDecoration(labelText: 'permit_label'.tr)),
                const SizedBox(height: 12),
                Text('permit_type'.tr, style: Theme.of(context).textTheme.labelLarge),
                Wrap(spacing: 8, children: [
                  for (final ty in PermitType.values)
                    ChoiceChip(
                      label: Text('ptype_${ty.name}'.tr),
                      selected: c.permitType.value == ty,
                      onSelected: (_) => c.permitType.value = ty,
                    ),
                ]),
                const SizedBox(height: 12),
                Text('valid_for'.tr, style: Theme.of(context).textTheme.labelLarge),
                Wrap(spacing: 8, children: [
                  for (final d in [1, 7, 30, 90, 365])
                    ChoiceChip(
                      label: Text('days_n'.trParams({'n': '$d'})),
                      selected: c.permitDays.value == d,
                      onSelected: (_) => c.permitDays.value = d,
                    ),
                ]),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: c.busy.value ? null : () async => Get.back(result: await c.issuePermit()),
                  child: Text('issue_permit'.tr),
                ),
              ])),
        ),
      ),
      isScrollControlled: true,
    );
    if (created != null) {
      await Get.dialog(AlertDialog(
        title: Text('permit_created'.tr),
        content: SelectableText(created.code,
            textDirection: ui.TextDirection.ltr,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2)),
        actions: [
          TextButton(onPressed: () => controller.copyCode(created.code), child: Text('copy_code'.tr)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Get.back(),
            child: Text('confirm'.tr),
          ),
        ],
      ));
    }
  }
}
