import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Widget _buildLanguageOption(
    WidgetRef ref, {
    required String label,
    required String code,
    required String currentCode,
  }) {
    final isSelected = currentCode == code;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : const Icon(Icons.circle_outlined, color: AppColors.textMuted),
      onTap: () => ref.read(localeProvider.notifier).setLocale(Locale(code)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.profile_settings, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(l10n.profile_language, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildLanguageOption(
                    ref,
                    label: 'Français',
                    code: 'fr',
                    currentCode: currentLocale.languageCode,
                  ),
                  const Divider(height: 1),
                  _buildLanguageOption(
                    ref,
                    label: 'العربية (Arabe)',
                    code: 'ar',
                    currentCode: currentLocale.languageCode,
                  ),
                  const Divider(height: 1),
                  _buildLanguageOption(
                    ref,
                    label: 'English (Anglais)',
                    code: 'en',
                    currentCode: currentLocale.languageCode,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // About app
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('À propos de SAWTY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                    'Plateforme citoyenne démocratique pour la participation civique locale au Maroc. Version 1.0.0.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '© 2026 SAWTY (صوتي) • Tous droits réservés',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
