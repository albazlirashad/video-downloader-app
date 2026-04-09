import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/language_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(AppStrings.settingsLocalized),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(AppStrings.languageLocalized),
          _buildLanguageSelector(context),
          const SizedBox(height: 24),
          _buildSectionTitle('General'),
          _buildSettingsTile(
            icon: Icons.download,
            title: 'Default Quality',
            subtitle: '1080p',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.folder,
            title: 'Download Location',
            subtitle: 'Internal Storage',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Download completed',
            trailing: Switch(
              value: true,
              onChanged: (value) {},
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(AppStrings.aboutLocalized),
          _buildSettingsTile(
            icon: Icons.info,
            title: AppStrings.versionLocalized,
            subtitle: '1.0.0',
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.description,
            title: AppStrings.privacyPolicyLocalized,
            onTap: () {},
          ),
          _buildSettingsTile(
            icon: Icons.article,
            title: AppStrings.termsOfServiceLocalized,
            onTap: () {},
          ),
          const SizedBox(height: 24),
          _buildShareAppButton(context),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.accent,
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildLanguageOption(
                context: context,
                language: 'English',
                locale: const Locale('en'),
                isSelected: provider.isEnglish,
              ),
              const Divider(height: 1, color: AppColors.surface),
              _buildLanguageOption(
                context: context,
                language: 'العربية',
                locale: const Locale('ar'),
                isSelected: provider.isArabic,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String language,
    required Locale locale,
    required bool isSelected,
  }) {
    return ListTile(
      leading: Icon(
        Icons.language,
        color: isSelected ? AppColors.accent : AppColors.textSecondary,
      ),
      title: Text(
        language,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.accent : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppColors.accent)
          : null,
      onTap: () {
        context.read<LanguageProvider>().setLocale(locale);
      },
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary),
        title: Text(title),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(color: AppColors.textSecondary),
              )
            : null,
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _buildShareAppButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Share App coming soon!'),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.share, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  AppStrings.shareApp,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
