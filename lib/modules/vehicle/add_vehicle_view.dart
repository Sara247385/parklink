import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widgets/ui_helpers.dart';
import 'add_vehicle_controller.dart';

class AddVehicleView extends GetView<AddVehicleController> {
  const AddVehicleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('add_vehicle'.tr)),
      body: Form(
        key: controller.formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextFormField(
              controller: controller.plate,
              textCapitalization: TextCapitalization.characters,
              validator: controller.plateValidator,
              decoration: InputDecoration(labelText: 'plate'.tr, helperText: 'plate_hint'.tr, hintText: 'ICT-AB-482'),
            ),
          ),
          const SizedBox(height: 16),
          _field(controller.make, 'make', 'Toyota'),
          const SizedBox(height: 16),
          _field(controller.model, 'model', 'Corolla'),
          const SizedBox(height: 16),
          _field(controller.color, 'color', 'White'),
          const SizedBox(height: 20),
          Text('car_photo'.tr, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Obx(() {
            final p = controller.photoPath.value;
            return Row(children: [
              if (p != null)
                ClipRRect(borderRadius: BorderRadius.circular(10), child: PhotoImage(p, width: 72, height: 72)),
              if (p != null) const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: controller.pickPhoto,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text('add_photo'.tr),
              ),
              if (p != null) IconButton(onPressed: () => controller.photoPath.value = null, icon: const Icon(Icons.close)),
            ]);
          }),
          const SizedBox(height: 4),
          Text('car_photo_hint'.tr, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          Obx(() => FilledButton(
                onPressed: controller.saving.value ? null : controller.save,
                child: controller.saving.value
                    ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text('save_vehicle'.tr),
              )),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String labelKey, String hint) => TextFormField(
        controller: c,
        textCapitalization: TextCapitalization.words,
        validator: controller.required,
        decoration: InputDecoration(labelText: labelKey.tr, hintText: hint),
      );
}
