import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/auth_result.dart';
import 'apply_controller.dart';

class ApplyView extends GetView<ApplyController> {
  const ApplyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('apply_title'.tr)),
      body: Form(
        key: controller.formKey,
        child: Obx(() {
          final police = controller.role.value == UserRole.police;
          return ListView(padding: const EdgeInsets.all(20), children: [
            SegmentedButton<UserRole>(
              segments: [
                ButtonSegment(value: UserRole.police, label: Text('role_police'.tr), icon: const Icon(Icons.local_police_outlined)),
                ButtonSegment(value: UserRole.lotAdmin, label: Text('role_lot'.tr), icon: const Icon(Icons.apartment)),
              ],
              selected: {controller.role.value},
              onSelectionChanged: (s) => controller.role.value = s.first,
            ),
            const SizedBox(height: 20),
            if (police) ...[
              TextFormField(
                controller: controller.badge,
                validator: controller.required,
                decoration: InputDecoration(labelText: 'badge_id'.tr),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.station,
                validator: controller.required,
                decoration: InputDecoration(labelText: 'station'.tr),
              ),
            ] else
              TextFormField(
                controller: controller.lotName,
                validator: controller.required,
                decoration: InputDecoration(labelText: 'lot_name'.tr),
              ),
            const SizedBox(height: 12),
            Text('apply_note'.tr, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: controller.busy.value ? null : controller.submit,
              child: Text('apply_btn'.tr),
            ),
          ]);
        }),
      ),
    );
  }
}
