import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/glass_card.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  final bool showBackButton;
  const SettingsScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final themeProvider = context.watch<ThemeProvider>();

    return GradientScaffold(
      appBar: AppBar(
        leading: showBackButton
            ? IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context))
            : null,
        automaticallyImplyLeading: showBackButton,
        title: const Text('Sozlamalar'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            _SectionLabel(text: 'Interfeys', isDark: isDark),
            const SizedBox(height: 8),
            GlassCard(
              padding: EdgeInsets.zero,
              child: _SettingsTile(
                icon: Icons.dark_mode_rounded,
                iconColor: primary,
                title: 'Tema',
                subtitle: themeProvider.isDark ? "To'q (Dark)" : 'Yorqin (Light)',
                trailing: Switch.adaptive(value: themeProvider.isDark, onChanged: (_) => themeProvider.toggle(), activeColor: primary),
                isDark: isDark,
                showDivider: false,
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Ilova haqida', isDark: isDark),
            const SizedBox(height: 8),
            GlassCard(
              padding: EdgeInsets.zero,
              child: _SettingsTile(
                icon: Icons.info_outline_rounded,
                iconColor: primary,
                title: 'Versiya',
                subtitle: '2.0.0',
                isDark: isDark,
                showDivider: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionLabel({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: isDark ? Colors.white38 : Colors.black38, letterSpacing: 1.2, fontWeight: FontWeight.w600),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDark;
  final bool showDivider;

  const _SettingsTile({required this.icon, required this.iconColor, required this.title, required this.subtitle, this.trailing, this.onTap, required this.isDark, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text(subtitle, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 13)),
          trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right_rounded, color: isDark ? Colors.white30 : Colors.black26) : null),
        ),
        if (showDivider) Divider(height: 1, indent: 68, endIndent: 16, color: isDark ? Colors.white12 : Colors.black12),
      ],
    );
  }
}
