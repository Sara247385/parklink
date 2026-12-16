import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/widgets/ui_helpers.dart';
import '../../data/models/police_report.dart';
import 'police_home_controller.dart';

class PoliceHomeView extends GetView<PoliceHomeController> {
  const PoliceHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('police_title'.tr), actions: [
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: 'hotspots'.tr,
            onPressed: () => Get.toNamed(AppRoutes.policeHotspots),
          ),
          const AccountMenu(),
        ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.scan,
        icon: const Icon(Icons.qr_code_scanner),
        label: Text('scan_vehicle'.tr),
      ),
      body: Obx(() {
        if (controller.loading.value) return const Center(child: CircularProgressIndicator());
        final active = controller.active, closed = controller.closed;
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
            SectionTitle('active_cases'.tr, trailing: '${active.length}'),
            if (controller.reports.isEmpty)
              Padding(padding: const EdgeInsets.all(8), child: Text('no_cases'.tr)),
            ...active.map((r) => CaseTile(report: r, onTap: () => controller.openCase(r))),
            if (closed.isNotEmpty) ...[
              const SizedBox(height: 16),
              SectionTitle('closed_cases'.tr, trailing: '${closed.length}'),
              ...closed.map((r) => CaseTile(report: r, onTap: () => controller.openCase(r))),
            ],
          ]),
        );
      }),
    );
  }
}

class CaseTile extends StatelessWidget {
  const CaseTile({super.key, required this.report, required this.onTap});
  final PoliceReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final overdue = report.isOverdue;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: overdue ? cs.errorContainer : cs.secondaryContainer,
          child: Icon(overdue ? Icons.timer_off_outlined : Icons.local_police_outlined),
        ),
        title: Text(report.reason.trKey.tr),
        subtitle: Text(
          '${report.vehicleRef}, ${report.color} ${report.make}\n'
          '${'cstatus_${report.status.name}'.tr}${overdue ? ', ${'deadline_passed'.tr}' : ''}',
        ),
        isThreeLine: true,
        trailing: Text(timeAgo(report.createdAt), style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}
