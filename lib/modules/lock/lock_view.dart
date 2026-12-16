import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'lock_controller.dart';

class LockView extends GetView<LockController> {
  const LockView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const Spacer(),
          Icon(Icons.lock_outline_rounded, size: 48, color: t.colorScheme.primary),
          const SizedBox(height: 16),
          Text('lock_title'.tr, style: t.textTheme.titleLarge),
          const SizedBox(height: 24),
          Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(LockController.pinLength, (i) {
                  final filled = i < controller.pin.value.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? t.colorScheme.primary : null,
                      border: Border.all(color: t.colorScheme.primary, width: 2),
                    ),
                  );
                }),
              )),
          Obx(() => SizedBox(
                height: 40,
                child: Center(
                  child: Text(controller.error.value ?? '', style: TextStyle(color: t.colorScheme.error)),
                ),
              )),
          Directionality(textDirection: TextDirection.ltr, child: _keypad(t)),
          Obx(() => controller.canBiometric.value
              ? TextButton.icon(
                  onPressed: controller.biometric,
                  icon: const Icon(Icons.fingerprint),
                  label: Text('use_biometric'.tr),
                )
              : const SizedBox(height: 48)),
          const Spacer(),
        ]),
      ),
    );
  }

  Widget _keypad(ThemeData t) {
    Widget key(String label, {VoidCallback? onTap, IconData? icon}) => SizedBox(
          width: 84,
          height: 72,
          child: TextButton(
            onPressed: onTap ?? () => controller.addDigit(label),
            child: icon != null ? Icon(icon) : Text(label, style: t.textTheme.headlineSmall),
          ),
        );
    return Column(children: [
      for (final row in [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
      ])
        Row(mainAxisAlignment: MainAxisAlignment.center, children: row.map((d) => key(d)).toList()),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const SizedBox(width: 84),
        key('0'),
        key('', onTap: controller.backspace, icon: Icons.backspace_outlined),
      ]),
    ]);
  }
}
