import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

class ReminderTemplate {
  final String emoji;
  final String title;
  final String categoryId;
  final String soundId;
  final String soundName;
  final String priority;

  const ReminderTemplate({
    required this.emoji,
    required this.title,
    required this.categoryId,
    required this.soundId,
    required this.soundName,
    required this.priority,
  });
}

class TemplatesSheet extends StatelessWidget {
  const TemplatesSheet({super.key});

  static const List<ReminderTemplate> _templates = [
    ReminderTemplate(emoji: '💊', title: 'Dori ichish', categoryId: 'health', soundId: 'gentle_bell', soundName: 'Gentle Bell', priority: 'high'),
    ReminderTemplate(emoji: '🏃', title: 'Sport', categoryId: 'health', soundId: 'forest_birds', soundName: 'Forest Birds', priority: 'medium'),
    ReminderTemplate(emoji: '📅', title: 'Uchrashuv', categoryId: 'work', soundId: 'system_alarm', soundName: 'Default Alarm', priority: 'high'),
    ReminderTemplate(emoji: '📚', title: "O'qish", categoryId: 'personal', soundId: 'ocean_waves', soundName: 'Ocean Waves', priority: 'medium'),
    ReminderTemplate(emoji: '⏰', title: "Uyg'onish", categoryId: 'general', soundId: 'classic_alarm', soundName: 'Classic Alarm', priority: 'high'),
    ReminderTemplate(emoji: '🍽️', title: 'Ovqat vaqti', categoryId: 'health', soundId: 'gentle_bell', soundName: 'Gentle Bell', priority: 'low'),
    ReminderTemplate(emoji: '💧', title: 'Suv ichish', categoryId: 'health', soundId: 'rain_drops', soundName: 'Rain Drops', priority: 'low'),
    ReminderTemplate(emoji: '📝', title: 'Vazifa', categoryId: 'work', soundId: 'system_notification', soundName: 'Notification Sound', priority: 'medium'),
    ReminderTemplate(emoji: '🧘', title: 'Meditatsiya', categoryId: 'personal', soundId: 'forest_birds', soundName: 'Forest Birds', priority: 'low'),
    ReminderTemplate(emoji: '🛒', title: 'Xarid qilish', categoryId: 'personal', soundId: 'system_alarm', soundName: 'Default Alarm', priority: 'medium'),
  ];

  static Future<ReminderTemplate?> show(BuildContext context) {
    return showModalBottomSheet<ReminderTemplate>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => const TemplatesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xF01C1C1E) : const Color(0xF0F2F2F7),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(color: isDark ? Colors.white12 : Colors.white60, width: 0.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Shablonlar', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, letterSpacing: -0.5, color: isDark ? Colors.white : Colors.black)),
                          const SizedBox(height: 2),
                          Text('Tayyor eslatma turlaridan tanlang', style: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.black38)),
                        ],
                      ),
                    ),
                    Icon(Icons.auto_awesome_rounded, color: primary, size: 24),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Grid
              SizedBox(
                height: 280,
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: _templates.length,
                  itemBuilder: (_, i) => _TemplateTile(
                    template: _templates[i],
                    isDark: isDark,
                    primary: primary,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context, _templates[i]);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  final ReminderTemplate template;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  const _TemplateTile({
    required this.template,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.8),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? Colors.white12 : Colors.black.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              Text(template.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  template.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
