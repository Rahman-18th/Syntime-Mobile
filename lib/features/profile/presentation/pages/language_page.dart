import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/profile_setting_widgets.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: 'Language',
      children: [
        const ProfileSectionTitle(title: 'Choose Language'),
        ProfileSectionCard(
          children: [
            RadioGroup<String>(
              groupValue: selectedLanguage,
              onChanged: _changeLanguage,
              child: Column(
                children: [
                  _LanguageOption(
                    title: 'English',
                    subtitle: 'Use English as application language',
                    value: 'English',
                    isSelected: selectedLanguage == 'English',
                    onTap: () => _changeLanguage('English'),
                  ),
                  const Divider(height: 1),
                  _LanguageOption(
                    title: 'Bahasa Indonesia',
                    subtitle: 'Gunakan Bahasa Indonesia pada aplikasi',
                    value: 'Bahasa Indonesia',
                    isSelected: selectedLanguage == 'Bahasa Indonesia',
                    onTap: () => _changeLanguage('Bahasa Indonesia'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfilePrimaryButton(
          label: 'Save Language',
          icon: Icons.save_outlined,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Language changed to $selectedLanguage.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    );
  }

  void _changeLanguage(String? value) {
    if (value == null) return;
    setState(() => selectedLanguage = value);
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