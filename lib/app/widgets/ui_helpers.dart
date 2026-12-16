import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/models/alert_model.dart';
import '../../data/services/storage_service.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../translations/app_translations.dart';

IconData reasonIcon(AlertReason r) => switch (r) {
      AlertReason.blocking => Icons.block_rounded,
      AlertReason.extraSpace => Icons.open_in_full_rounded,
      AlertReason.lightsDoor => Icons.lightbulb_outline_rounded,
      AlertReason.accident => Icons.car_crash_outlined,
      AlertReason.suspicious => Icons.visibility_outlined,
      AlertReason.emergency => Icons.emergency_outlined,
      AlertReason.other => Icons.chat_bubble_outline_rounded,
    };

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just_now'.tr;
  if (d.inHours < 1) return 'mins_ago'.trParams({'n': '${d.inMinutes}'});
  if (d.inDays < 1) return 'hours_ago'.trParams({'n': '${d.inHours}'});
  return DateFormat('d MMM yyyy').format(t);
}

String fullTime(DateTime t) => DateFormat('d MMM yyyy, h:mm a').format(t);

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(children: [
        Expanded(child: Text(text, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        if (trailing != null) Text(trailing!, style: t.bodySmall),
      ]),
    );
  }
}

/// "14 min ago", "3 h ago", or a short date once it is older than a day.
String shortWhen(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just_now'.tr;
  if (d.inHours < 1) return 'mins_ago'.trParams({'n': '${d.inMinutes}'});
  if (d.inDays < 1) return 'hours_ago'.trParams({'n': '${d.inHours}'});
  return DateFormat('d MMM').format(t);
}

String replyShort(QuickReply r) => 'rshort_${r.name}'.tr;

/// Police promises ("coming in 5 min") lapse once the deadline, or 24 h, has passed.
bool alertExpired(AlertModel a) {
  if (!a.isPolice || a.reply == null || a.reply == QuickReply.moved || a.reply == QuickReply.notMyCar) return false;
  return DateTime.now().isAfter(a.deadlineAt ?? a.createdAt.add(const Duration(hours: 24)));
}

/// Shared row for alerts on Home and History.
class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert, this.subtitlePrefix, this.onTap});
  final AlertModel alert;
  final String? subtitlePrefix;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final details = [
      if (subtitlePrefix != null) subtitlePrefix!,
      if (alert.lotName != null) alert.lotName!,
      shortWhen(alert.createdAt),
    ].join(', ');
    final r = alert.reply;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(alert.reason.trKey.tr, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 4),
            Text(details, style: t.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            if (alert.isPolice) ...[
              const SizedBox(height: 4),
              Text('reported_by_security'.tr, style: t.textTheme.bodySmall?.copyWith(color: AppColors.amber)),
            ],
            const SizedBox(height: 4),
            Text(
              r == null
                  ? 'awaiting_reply'.tr
                  : (alertExpired(alert) ? 'you_replied_expired' : 'you_replied').trParams({'r': replyShort(r)}),
              style: t.textTheme.bodySmall?.copyWith(color: cs.primary),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Photos come from the server (http) or from the device (mock / just picked).
class PhotoImage extends StatelessWidget {
  const PhotoImage(this.path, {super.key, this.fit = BoxFit.cover, this.width, this.height});
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final broken = const Icon(Icons.broken_image_outlined);
    return path.startsWith('http')
        ? Image.network(path, fit: fit, width: width, height: height, errorBuilder: (_, __, ___) => broken)
        : Image.file(File(path), fit: fit, width: width, height: height, errorBuilder: (_, __, ___) => broken);
  }
}

String formatLeft(Duration d) {
  final m = d.inMinutes, s = d.inSeconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Language picker + logout, used by the police and lot admin app bars.
class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (v) async {
        if (v == 'logout') {
          await Get.find<StorageService>().logout();
          Get.offAllNamed(AppRoutes.welcome);
        } else {
          AppTranslations.change(v);
        }
      },
      itemBuilder: (_) => [
        for (final l in AppTranslations.languages) PopupMenuItem(value: l.code, child: Text(l.name)),
        const PopupMenuDivider(),
        PopupMenuItem(value: 'logout', child: Text('log_out'.tr)),
      ],
    );
  }
}
