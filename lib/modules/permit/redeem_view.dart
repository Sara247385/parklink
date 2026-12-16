import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'redeem_controller.dart';

class RedeemView extends GetView<RedeemController> {
  const RedeemView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('redeem_permit'.tr)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller.code,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: 'permit_code'.tr, hintText: 'PRM-XXXX-XXXX'),
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => DropdownButtonFormField<String>(
              value: controller.vehicleId.value,
              decoration: InputDecoration(labelText: 'permit_vehicle'.tr),
              items: [
                for (final v in controller.vehicles)
                  DropdownMenuItem(value: v.id, child: Text('${v.plate}, ${v.color} ${v.make}')),
              ],
              onChanged: (v) => controller.vehicleId.value = v,
            )),
        const SizedBox(height: 24),
        Obx(() => FilledButton(
              onPressed: controller.busy.value ? null : controller.redeem,
              child: Text('redeem_btn'.tr),
            )),
      ]),
    );
  }
}
