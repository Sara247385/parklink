import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/alert_model.dart';
import 'history_controller.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${'history'.tr}: ${controller.vehicle.plate}')),
      body: Column(children: [
        SizedBox(
          height: 56,
          child: Obx(() => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  _chip('all'.tr, controller.filter.value == null, () => controller.filter.value = null),
                  for (final r in AlertReason.values)
                    _chip(r.trKey.tr, controller.filter.value == r, () => controller.filter.value = r),
                ],
              )),
        ),
        Expanded(
          child: Obx(() {
            if (controller.loading.value) return const Center(child: CircularProgressIndicator());
            final list = controller.filtered;
            if (list.isEmpty) {
              return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('no_history'.tr)));
            }
            return RefreshIndicator(
              onRefresh: controller.load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: list.length,
                itemBuilder: (_, i) => AlertTile(alert: list[i], onTap: () => controller.open(list[i])),
              ),
            );
          }),
        ),
      ]),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );
}
