import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/widgets/ui_helpers.dart';
import '../../data/models/police_report.dart';
import 'police_report_controller.dart';

class PoliceReportView extends GetView<PoliceReportController> {
  const PoliceReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = controller.lookup;
    return Scaffold(
      appBar: AppBar(title: Text('report_title'.tr)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.directions_car_outlined),
            title: Text('${v.color} ${v.make}'),
            subtitle: Text('${'vehicle_id'.tr}: ${v.vehicleRef}'),
            trailing: Text('...${v.plateTail}', textDirection: TextDirection.ltr, style: t.textTheme.titleMedium),
          ),
        ),
        SectionTitle('report_reason'.tr),
        Obx(() => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in PoliceReason.values)
                ChoiceChip(
                  label: Text(r.trKey.tr),
                  selected: controller.reason.value == r,
                  onSelected: (_) => controller.reason.value = r,
                ),
            ])),
        SectionTitle('response_deadline'.tr),
        Obx(() => Wrap(spacing: 8, children: [
              for (final m in PoliceReportController.deadlineOptions)
                ChoiceChip(
                  label: Text('minutes_n'.trParams({'n': '$m'})),
                  selected: controller.deadline.value == m,
                  onSelected: (_) => controller.deadline.value = m,
                ),
            ])),
        SectionTitle('photo_evidence'.tr),
        Obx(() => Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < controller.photos.length; i++)
                Stack(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: PhotoImage(controller.photos[i], width: 88, height: 88),
                  ),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: InkWell(
                      onTap: () => controller.removePhoto(i),
                      child: const CircleAvatar(radius: 12, child: Icon(Icons.close, size: 14)),
                    ),
                  ),
                ]),
              if (controller.photos.length < 3) ...[
                OutlinedButton.icon(
                  onPressed: () => controller.addPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text('photo_camera'.tr),
                ),
                OutlinedButton.icon(
                  onPressed: () => controller.addPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text('photo_gallery'.tr),
                ),
              ],
            ])),
        SectionTitle('location'.tr),
        Obx(() => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.my_location),
              title: Text(controller.gpsText.value),
            )),
        TextField(controller: controller.locationNote, decoration: InputDecoration(labelText: 'location_note'.tr)),
        const SizedBox(height: 24),
        Obx(() => FilledButton.icon(
              onPressed: controller.busy.value ? null : controller.submit,
              icon: const Icon(Icons.send),
              label: Text('submit_report'.tr),
            )),
      ]),
    );
  }
}
