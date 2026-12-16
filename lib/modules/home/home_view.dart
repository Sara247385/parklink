import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/config/app_config.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/ui_helpers.dart';
import '../../data/models/alert_model.dart';
import '../../data/models/vehicle.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.loading.value && controller.vehicles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final pending = controller.pending;
          final recent = controller.recent;
          final vehicles = controller.vehicles;
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                // Header
                Row(children: [
                  Expanded(
                    child: Text('app_name'.tr,
                        style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  TextButton(onPressed: controller.openSettings, child: Text('settings'.tr)),
                ]),

                // Needs your reply
                if (pending.isNotEmpty) ...[
                  SectionTitle('needs_reply'.tr),
                  for (final a in pending) _ReplyCard(alert: a, controller: controller),
                ],

                // My vehicles
                SectionTitle('my_vehicles'.tr,
                    trailing: 'vehicles_used'
                        .trParams({'n': '${vehicles.length}', 'm': '${AppConfig.maxVehicles}'})),
                if (vehicles.isEmpty)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('no_vehicles'.tr))
                else
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(children: [
                      for (final v in vehicles) _VehicleRow(vehicle: v, controller: controller),
                    ]),
                  ),
                if (controller.canAddVehicle) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: t.colorScheme.primaryContainer,
                      foregroundColor: t.colorScheme.onPrimaryContainer,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: controller.addVehicle,
                    child: Text('+ ${'add_vehicle'.tr}'),
                  ),
                ],

                // Recent alerts
                const SizedBox(height: 12),
                SectionTitle('recent_alerts'.tr),
                if (recent.isEmpty && pending.isEmpty)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('no_alerts'.tr)),
                for (final a in recent)
                  AlertTile(
                    alert: a,
                    subtitlePrefix: controller.vehicleFor(a.vehicleId)?.plate,
                    onTap: () => controller.openAlert(a),
                  ),

                // Parking permits
                const SizedBox(height: 4),
                SectionTitle('permits'.tr),
                for (final p in controller.permits)
                  Card(
                    child: ListTile(
                      title: Text(p.lotName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${'ptype_${p.type.name}'.tr}, ${'pstatus_${p.effective.name}'.tr}, '
                        '${'permit_valid_until'.trParams({'d': DateFormat('d MMM yyyy').format(p.validUntil)})}',
                      ),
                    ),
                  ),
                OutlinedButton(onPressed: controller.redeemPermit, child: Text('redeem_permit'.tr)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Red card for an alert that still needs an answer.
class _ReplyCard extends StatelessWidget {
  const _ReplyCard({required this.alert, required this.controller});
  final AlertModel alert;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final v = controller.vehicleFor(alert.vehicleId);
    final line = TextStyle(color: cs.onErrorContainer, height: 1.45);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.errorContainer, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(alert.reason.trKey.tr,
            style: t.textTheme.titleMedium?.copyWith(color: cs.onErrorContainer, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (v != null) Text('${v.plate}, ${v.color} ${v.make} ${v.model}', style: line, textDirection: null),
        if (alert.lotName != null) Text(alert.lotName!, style: line),
        Text(shortWhen(alert.createdAt), style: line),
        if (alert.isPolice) Text('reported_by_security'.tr, style: line.copyWith(color: AppColors.amber)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            flex: 3,
            child: Obx(() => FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.secondary,
                    foregroundColor: cs.onSecondary,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: controller.replyingId.value == alert.id
                      ? null
                      : () => controller.quickReply(alert, QuickReply.coming5),
                  child: Text(QuickReply.coming5.trKey.tr),
                )),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.onErrorContainer,
                side: BorderSide(color: cs.onErrorContainer.withOpacity(.7)),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => controller.openAlert(alert),
              child: Text('other_reply'.tr),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _VehicleRow extends StatelessWidget {
  const _VehicleRow({required this.vehicle, required this.controller});
  final Vehicle vehicle;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final active = vehicle.isActive;
    const compact = ButtonStyle(
      visualDensity: VisualDensity.compact,
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
      minimumSize: WidgetStatePropertyAll(Size(0, 36)),
      tapTargetSize: MaterialTapTargetSize.padded,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(children: [
        Row(children: [
          if (vehicle.photoUrl != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(8), child: PhotoImage(vehicle.photoUrl!, width: 36, height: 36)),
            const SizedBox(width: 10),
          ],
          _PlateChip(plate: vehicle.plate),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _StatusPill(active: active),
          ),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: Text('${vehicle.color} ${vehicle.make} ${vehicle.model}', style: t.textTheme.bodyMedium),
          ),
          TextButton(style: compact, onPressed: () => controller.openQr(vehicle), child: Text('qr_sticker'.tr)),
          TextButton(style: compact, onPressed: () => controller.openHistory(vehicle), child: Text('history'.tr)),
        ]),
      ]),
    );
  }
}

/// Number-plate chip: white, bold, spaced. Plates always read left to right.
class _PlateChip extends StatelessWidget {
  const _PlateChip({required this.plate});
  final String plate;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
        child: Text(
          plate,
          textDirection: ui.TextDirection.ltr,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 13),
        ),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: active ? AppColors.activeBg : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        active ? 'active'.tr : 'inactive'.tr,
        style: TextStyle(
          color: active ? AppColors.activeText : cs.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
