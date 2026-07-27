import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/app_providers.dart';
import '../widgets/glass_card.dart';

/// شاشة الإعدادات.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('إعادة تعيين التقدم'),
          content: const Text(
            'سيتم حذف كل تقدمك وإحصائياتك نهائيًا. هل أنت متأكد؟',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'حذف التقدم',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed ?? false) {
      await ref.read(progressProvider.notifier).reset();
      await ref.read(statsProvider.notifier).reset();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف التقدم بنجاح')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                GlassCard(
                  child: Column(
                    children: <Widget>[
                      _SettingSwitch(
                        icon: Icons.music_note_rounded,
                        title: 'الموسيقى',
                        value: settings.musicEnabled,
                        onChanged: notifier.setMusic,
                      ),
                      const Divider(height: 1),
                      _SettingSwitch(
                        icon: Icons.volume_up_rounded,
                        title: 'المؤثرات الصوتية',
                        value: settings.soundEnabled,
                        onChanged: notifier.setSound,
                      ),
                      const Divider(height: 1),
                      _SettingSwitch(
                        icon: Icons.vibration_rounded,
                        title: 'الاهتزاز',
                        value: settings.vibrationEnabled,
                        onChanged: notifier.setVibration,
                      ),
                      const Divider(height: 1),
                      _SettingSwitch(
                        icon: Icons.dark_mode_rounded,
                        title: 'الوضع الداكن',
                        value: settings.darkMode,
                        onChanged: notifier.setDarkMode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: ListTile(
                    leading: const Icon(
                      Icons.language_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      'اللغة',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    trailing: Text(
                      'العربية',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: ListTile(
                    onTap: () => _confirmReset(context, ref),
                    leading: const Icon(
                      Icons.delete_forever_rounded,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'إعادة تعيين التقدم',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final Future<void> Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      value: value,
      onChanged: (bool v) => onChanged(v),
    );
  }
}
