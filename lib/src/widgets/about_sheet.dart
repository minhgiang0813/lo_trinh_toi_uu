import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../configs/app_config.dart';
import '../theme/app_theme.dart';

/// Bảng "Giới thiệu": tên app, phiên bản, tác giả, email liên hệ.
class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const AboutSheet(),
  );

  Future<void> _sendEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.authorEmail,
      query: 'subject=${Uri.encodeComponent('Góp ý: ${AppConfig.appName}')}',
    );
    var ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      // Máy không có app email: chép địa chỉ để người dùng tự gửi.
      await Clipboard.setData(const ClipboardData(text: AppConfig.authorEmail));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Đã chép địa chỉ email.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/icon/icon.png',
                    width: 56,
                    height: 56,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfig.appName,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        'Phiên bản ${AppConfig.appVersion}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(12),
            Text(
              'Sắp xếp các điểm dừng theo thời gian di chuyển nhanh nhất, '
              'giữ cố định điểm xuất phát và điểm kết thúc.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.muted,
              ),
            ),
            const Gap(16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text('Tác giả', style: theme.textTheme.bodySmall),
                    subtitle: Text(
                      AppConfig.authorName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 56),
                    child: Divider(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text('Email', style: theme.textTheme.bodySmall),
                    subtitle: Text(
                      AppConfig.authorEmail,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _sendEmail(context),
                  ),
                ],
              ),
            ),
            const Gap(12),
            Text(
              'Dữ liệu bản đồ và lộ trình: Google Maps Platform.\n'
              'App dùng Google Analytics để thống kê lượt sử dụng, '
              'không gửi địa chỉ bạn nhập.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
