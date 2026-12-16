import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/translations/app_translations.dart';
import '../../data/models/auth_result.dart';
import '../../data/models/contact_preferences.dart';
import '../../data/services/api_service.dart';
import '../../data/services/storage_service.dart';

class SettingsController extends GetxController {
  final _api = Get.find<ApiService>();
  final _storage = Get.find<StorageService>();

  final prefs = const ContactPreferences().obs;
  final lang = 'en'.obs;
  final lockEnabled = false.obs;
  final biometric = false.obs;
  final blocked = <BlockedScanner>[].obs;
  final pendingRole = Rxn<UserRole>();

  final secName = TextEditingController();
  final secPhone = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();
    lang.value = _storage.languageCode;
    lockEnabled.value = _storage.lockEnabled;
    biometric.value = _storage.biometricEnabled;
    pendingRole.value = _storage.pendingRole;
    prefs.value = await _api.getPreferences();
    secName.text = prefs.value.secondaryName;
    secPhone.text = prefs.value.secondaryPhone;
    blocked.assignAll(await _api.getBlockedScanners());
    // Pick up an approval that happened since last login.
    final account = await _api.refreshAccount();
    await _storage.setAccount(account);
    pendingRole.value = account.pendingRole;
  }

  void _save(ContactPreferences p) {
    prefs.value = p;
    _api.savePreferences(p);
  }

  // Owner must stay reachable: at least one of push / SMS stays on.
  void setPush(bool v) {
    if (!v && !prefs.value.sms) return _warn();
    _save(prefs.value.copyWith(push: v));
  }

  void setSms(bool v) {
    if (!v && !prefs.value.push) return _warn();
    _save(prefs.value.copyWith(sms: v));
  }

  void setCall(bool v) => _save(prefs.value.copyWith(maskedCall: v));
  void setQuietHours(bool v) => _save(prefs.value.copyWith(quietHours: v));

  void _warn() => Get.snackbar('notifications'.tr, 'one_channel'.tr);

  Future<void> pickQuietTime({required bool start}) async {
    final cur = start ? prefs.value.quietStartMin : prefs.value.quietEndMin;
    final t = await showTimePicker(
      context: Get.context!,
      initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60),
    );
    if (t == null) return;
    final m = t.hour * 60 + t.minute;
    _save(start ? prefs.value.copyWith(quietStartMin: m) : prefs.value.copyWith(quietEndMin: m));
  }

  // ---- backup contact (FR-14)
  void saveSecondary() {
    _save(prefs.value.copyWith(
      secondaryName: secName.text.trim(),
      secondaryPhone: secPhone.text.replaceAll(RegExp(r'[^\d+]'), ''),
    ));
    Get.snackbar('secondary_contact'.tr, 'contact_saved'.tr);
  }

  void setSecondaryDelay(int? m) {
    if (m != null) _save(prefs.value.copyWith(secondaryDelayMin: m));
  }

  // ---- blocklist (FR-15)
  Future<void> unblock(BlockedScanner b) async {
    await _api.unblockScanner(b.id);
    blocked.remove(b);
  }

  void setLanguage(String code) {
    lang.value = code;
    AppTranslations.change(code);
  }

  Future<void> toggleLock(bool on) async {
    if (!on) {
      await _storage.setPin(null);
      lockEnabled.value = false;
      biometric.value = false;
      return;
    }
    final pin = await _askPin();
    if (pin == null) return;
    await _storage.setPin(pin);
    lockEnabled.value = true;
  }

  void setBiometric(bool v) {
    _storage.biometricEnabled = v;
    biometric.value = v;
  }

  Future<String?> _askPin() async {
    final ctrl = TextEditingController();
    final result = await Get.dialog<String>(AlertDialog(
      title: Text('set_pin'.tr),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () => ctrl.text.length == 4 ? Get.back(result: ctrl.text) : null,
          child: Text('save'.tr),
        ),
      ],
    ));
    ctrl.dispose();
    return result;
  }

  Future<void> openApply() async {
    await Get.toNamed(AppRoutes.apply);
    pendingRole.value = _storage.pendingRole;
  }

  Future<void> logout() async {
    await _storage.logout();
    Get.offAllNamed(AppRoutes.welcome);
  }

  @override
  void onClose() {
    secName.dispose();
    secPhone.dispose();
    super.onClose();
  }
}
