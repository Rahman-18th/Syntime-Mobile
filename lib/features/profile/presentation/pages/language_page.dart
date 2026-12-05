import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/profile_setting_widgets.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  late String _selectedCode;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCode = AppLanguageController.currentCode.value;
  }

  Future<void> _saveLanguage() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await AppLanguageController.setLanguage(_selectedCode);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppL10n.t(context, 'language_saved')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: AppL10n.t(context, 'language'),
      children: [
        ProfileSectionTitle(title: AppL10n.t(context, 'choose_language')),
        ProfileSectionCard(
          children: [
            RadioGroup<String>(
              groupValue: _selectedCode,
              onChanged: _changeLanguage,
              child: Column(
                children: [
                  _LanguageOption(
                    title: 'English',
                    subtitle: 'Use English as application language',
                    value: AppLanguageController.english,
                    isSelected: _selectedCode == AppLanguageController.english,
                    onTap: () => _changeLanguage(AppLanguageController.english),
                  ),
                  const Divider(height: 1),
                  _LanguageOption(
                    title: 'Bahasa Indonesia',
                    subtitle: 'Gunakan Bahasa Indonesia pada aplikasi',
                    value: AppLanguageController.indonesian,
                    isSelected:
                        _selectedCode == AppLanguageController.indonesian,
                    onTap: () =>
                        _changeLanguage(AppLanguageController.indonesian),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfilePrimaryButton(
          label: AppL10n.t(context, 'save_language'),
          icon: Icons.save_outlined,
          onTap: _saveLanguage,
        ),
      ],
    );
  }

  void _changeLanguage(String? value) {
    if (value == null) return;
    setState(() => _selectedCode = value);
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor:
                  isSelected ? AppColors.primary : AppColors.primaryLight,
              child: Icon(
                Icons.language_rounded,
                color: isSelected ? Colors.white : AppColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}