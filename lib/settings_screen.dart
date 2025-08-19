import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'animated_widgets.dart';
import 'app_state.dart';
import 'responsive.dart';
import 'package:flutter_animate/flutter_animate.dart';
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appSettings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: ResponsiveBuilder(
        mobile: _buildMobileSettings(context, ref, appSettings),
        tablet: _buildTabletSettings(context, ref, appSettings),
        desktop: _buildDesktopSettings(context, ref, appSettings),
      ),
    );
  }

  Widget _buildMobileSettings(BuildContext context, WidgetRef ref, AppSettings settings) {
    return SingleChildScrollView(
      padding: context.responsiveSafeArea,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _buildSettingsSections(context, ref, settings),
      ),
    );
  }

  Widget _buildTabletSettings(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: context.responsiveSafeArea,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildSettingsSections(context, ref, settings),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopSettings(BuildContext context, WidgetRef ref, AppSettings settings) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        padding: context.responsiveSafeArea,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildSettingsSections(context, ref, settings),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSettingsSections(BuildContext context, WidgetRef ref, AppSettings settings) {
    return [
      _buildSectionHeader(context, 'المظهر والعرض'),
      _buildAppearanceSection(context, ref, settings),

      const SizedBox(height: 24),

      _buildSectionHeader(context, 'الإشعارات'),
      _buildNotificationSection(context, ref, settings),

      const SizedBox(height: 24),

      _buildSectionHeader(context, 'اللغة والمنطقة'),
      _buildLanguageSection(context, ref, settings),

      const SizedBox(height: 24),

      _buildSectionHeader(context, 'حول التطبيق'),
      _buildAboutSection(context, ref),
    ];
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ).animate()
      .fadeIn(duration: 600.ms)
      .slideX(begin: -0.2, end: 0, duration: 600.ms);
  }

  Widget _buildAppearanceSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return ModernCard(
      child: Column(
        children: [
          _buildSettingsTile(
            context: context,
            icon: settings.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            title: 'المظهر الداكن',
            subtitle: 'تفعيل الوضع الليلي',
            trailing: Switch(
              value: settings.isDarkMode,
              onChanged: (_) => ref.read(appSettingsProvider.notifier).toggleTheme(),
            ),
          ),

          const Divider(),

          _buildSettingsTile(
            context: context,
            icon: Icons.text_fields_rounded,
            title: 'حجم الخط',
            subtitle: 'تخصيص حجم النص',
            trailing: DropdownButton<double>(
              value: settings.fontSize,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 12.0, child: Text('صغير')),
                DropdownMenuItem(value: 14.0, child: Text('متوسط')),
                DropdownMenuItem(value: 16.0, child: Text('كبير')),
                DropdownMenuItem(value: 18.0, child: Text('كبير جداً')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(appSettingsProvider.notifier).setFontSize(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return ModernCard(
      child: Column(
        children: [
          _buildSettingsTile(
            context: context,
            icon: Icons.notifications_rounded,
            title: 'الإشعارات',
            subtitle: 'تلقي إشعارات التطبيق',
            trailing: Switch(
              value: settings.notificationsEnabled,
              onChanged: (value) => 
                  ref.read(appSettingsProvider.notifier).setNotifications(value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection(BuildContext context, WidgetRef ref, AppSettings settings) {
    return ModernCard(
      child: Column(
        children: [
          _buildSettingsTile(
            context: context,
            icon: Icons.language_rounded,
            title: 'اللغة',
            subtitle: 'العربية',
            trailing: DropdownButton<String>(
              value: settings.language,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 'ar', child: Text('العربية')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(appSettingsProvider.notifier).setLanguage(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context, WidgetRef ref) {
    return ModernCard(
      child: Column(
        children: [
          _buildSettingsTile(
            context: context,
            icon: Icons.info_rounded,
            title: 'إصدار التطبيق',
            subtitle: '2.0.0+1',
            onTap: () => _showAboutDialog(context),
          ),

          const Divider(),

          _buildSettingsTile(
            context: context,
            icon: Icons.help_rounded,
            title: 'المساعدة والدعم',
            subtitle: 'احصل على المساعدة',
            onTap: () => _showHelpDialog(context),
          ),

          const Divider(),

          _buildSettingsTile(
            context: context,
            icon: Icons.privacy_tip_rounded,
            title: 'سياسة الخصوصية',
            subtitle: 'اطلع على سياسة الخصوصية',
            onTap: () => _showPrivacyDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: trailing ?? (onTap != null ? 
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ) : null),
      onTap: onTap,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حول التطبيق'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الأكاديمية الاحترافية المحسنة'),
            SizedBox(height: 8),
            Text('الإصدار: 2.0.0+1'),
            SizedBox(height: 8),
            Text('تطبيق تعليمي محدث بتصميم عصري ومتجاوب'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المساعدة والدعم'),
        content: const Text('للحصول على المساعدة، يمكنك التواصل معنا عبر البريد الإلكتروني أو زيارة موقعنا الإلكتروني.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سياسة الخصوصية'),
        content: const Text('نحن نحترم خصوصيتك ونحمي بياناتك الشخصية وفقاً لأفضل المعايير الأمنية.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }
}
