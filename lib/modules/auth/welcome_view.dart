import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../../app/translations/app_translations.dart';
import 'auth_controller.dart';

class WelcomeView extends GetView<AuthController> {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.language),
          onSelected: AppTranslations.change,
          itemBuilder: (_) => [
            for (final l in AppTranslations.languages) PopupMenuItem(value: l.code, child: Text(l.name)),
          ],
        ),
      ]),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            Icon(Icons.qr_code_2_rounded, size: 56, color: t.colorScheme.primary),
            const SizedBox(height: 16),
            Text('app_name'.tr, style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('welcome_tagline'.tr, style: t.textTheme.bodyLarge),
            const SizedBox(height: 32),
            Obx(() => controller.codeSent.value ? _otpStep(t) : _phoneStep()),
            Obx(() {
              final e = controller.error.value;
              if (e == null) return const SizedBox(height: 16);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(e, style: TextStyle(color: t.colorScheme.error)),
              );
            }),
            Obx(() {
              final sent = controller.codeSent.value;
              return FilledButton(
                onPressed: controller.loading.value ? null : (sent ? controller.verifyOtp : controller.sendOtp),
                child: controller.loading.value
                    ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(sent ? 'verify'.tr : 'send_code'.tr),
              );
            }),
            const SizedBox(height: 20),
            Row(children: [
              Icon(Icons.lock_outline, size: 18, color: t.colorScheme.outline),
              const SizedBox(width: 8),
              Expanded(child: Text('privacy_note'.tr, style: t.textTheme.bodySmall)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _phoneStep() => Directionality(
        // Phone digits always read left-to-right, even in Urdu.
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: controller.phoneCtrl,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          decoration: InputDecoration(
            labelText: 'phone_label'.tr,
            prefixText: '${AppConfig.defaultDialCode} ',
            hintText: '3XX XXXXXXX',
          ),
          onSubmitted: (_) => controller.sendOtp(),
        ),
      );

  Widget _otpStep(ThemeData t) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('otp_sent_to'.trParams({'phone': controller.phone}), style: t.textTheme.bodyMedium),
          const SizedBox(height: 12),
          TextField(
            controller: controller.otpCtrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
            textAlign: TextAlign.center,
            style: t.textTheme.headlineSmall?.copyWith(letterSpacing: 10),
            decoration: InputDecoration(labelText: 'otp_label'.tr),
            onSubmitted: (_) => controller.verifyOtp(),
          ),
          Row(children: [
            TextButton(onPressed: controller.editPhone, child: Text('change_number'.tr)),
            const Spacer(),
            Obx(() => TextButton(
                  onPressed: controller.resendIn.value > 0 ? null : controller.sendOtp,
                  child: Text(controller.resendIn.value > 0
                      ? 'resend_in'.trParams({'s': '${controller.resendIn.value}'})
                      : 'resend'.tr),
                )),
          ]),
        ],
      );
}
