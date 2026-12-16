import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/translations/app_translations.dart';
import '../../app/widgets/ui_helpers.dart';
import 'settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  EdgeInsets get _pad => const EdgeInsets.symmetric(horizontal: 16);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Obx(() {
        final p = controller.prefs.value;
        String fmt(int m) => TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context);
        return ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
          Padding(padding: _pad, child: SectionTitle('notifications'.tr)),
          SwitchListTile(title: Text('push'.tr), value: p.push, onChanged: controller.setPush),
          SwitchListTile(
              title: Text('sms'.tr), subtitle: Text('sms_sub'.tr), value: p.sms, onChanged: controller.setSms),
          SwitchListTile(
              title: Text('masked_call'.tr),
              subtitle: Text('masked_call_sub'.tr),
              value: p.maskedCall,
              onChanged: controller.setCall),
          SwitchListTile(
              title: Text('quiet_hours'.tr),
              subtitle: Text('quiet_hours_sub'.tr),
              value: p.quietHours,
              onChanged: controller.setQuietHours),
          if (p.quietHours) ...[
            ListTile(
              contentPadding: const EdgeInsetsDirectional.only(start: 32, end: 16),
              title: Text('from'.tr),
              trailing: Text(fmt(p.quietStartMin)),
              onTap: () => controller.pickQuietTime(start: true),
            ),
            ListTile(
              contentPadding: const EdgeInsetsDirectional.only(start: 32, end: 16),
              title: Text('to'.tr),
              trailing: Text(fmt(p.quietEndMin)),
              onTap: () => controller.pickQuietTime(start: false),
            ),
          ],
          const Divider(height: 32),
          Padding(padding: _pad, child: SectionTitle('secondary_contact'.tr)),
          Padding(
            padding: _pad,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('secondary_sub'.tr, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              TextField(controller: controller.secName, decoration: InputDecoration(labelText: 'sec_name'.tr)),
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: controller.secPhone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'sec_phone'.tr, hintText: '+92 3XX XXXXXXX'),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: p.secondaryDelayMin,
                decoration: InputDecoration(labelText: 'sec_delay'.tr),
                items: [
                  for (final m in [5, 10, 15, 30])
                    DropdownMenuItem(value: m, child: Text('minutes_n'.trParams({'n': '$m'}))),
                ],
                onChanged: controller.setSecondaryDelay,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: controller.saveSecondary,
                child: Text('save_contact'.tr),
              ),
            ]),
          ),
          const Divider(height: 32),
          Padding(padding: _pad, child: SectionTitle('blocked_scanners'.tr)),
          if (controller.blocked.isEmpty)
            Padding(padding: _pad, child: Text('no_blocked'.tr))
          else
            for (final b in controller.blocked)
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(b.label, textDirection: TextDirection.ltr),
                subtitle: Text(fullTime(b.blockedAt)),
                trailing: TextButton(onPressed: () => controller.unblock(b), child: Text('unblock'.tr)),
              ),
          const Divider(height: 32),
          Padding(padding: _pad, child: SectionTitle('language'.tr)),
          for (final l in AppTranslations.languages)
            RadioListTile<String>(
              title: Text(l.name),
              value: l.code,
              groupValue: controller.lang.value,
              onChanged: (v) => controller.setLanguage(v!),
            ),
          const Divider(height: 32),
          Padding(padding: _pad, child: SectionTitle('security'.tr)),
          SwitchListTile(
              title: Text('app_lock'.tr), value: controller.lockEnabled.value, onChanged: controller.toggleLock),
          if (controller.lockEnabled.value)
            SwitchListTile(
                title: Text('biometric'.tr), value: controller.biometric.value, onChanged: controller.setBiometric),
          const Divider(height: 32),
          Padding(padding: _pad, child: SectionTitle('account'.tr)),
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(controller.pendingRole.value == null ? 'access_request'.tr : 'access_pending'.tr),
            enabled: controller.pendingRole.value == null,
            onTap: controller.openApply,
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
            title: Text('log_out'.tr),
            onTap: controller.logout,
          ),
        ]);
      }),
    );
  }
}
