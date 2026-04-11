import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reminder.dart';
import '../models/sound_option.dart';
import '../providers/reminder_provider.dart';
import '../screens/edit_reminder_screen.dart';
import '../theme/app_colors.dart';
import 'category_picker_sheet.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;

  const ReminderCard({super.key, required this.reminder});

  static Color _priorityColor(String p) => switch (p) {
    'high' => const Color(0xFFFF3B30),
    'low'  => const Color(0xFF8E8E93),
    _      => const Color(0xFFFF9500),
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPast = reminder.dateTime.isBefore(DateTime.now());
    final isDone = reminder.isCompleted;
    final dateStr = DateFormat('dd MMM, HH:mm').format(reminder.dateTime);
    final category = Category.fromId(reminder.categoryId);
    final priorityColor = _priorityColor(reminder.priority);
    final sound = [
      ...SoundOption.assetSounds,
      ...SoundOption.systemSounds,
    ].where((s) => s.id == reminder.soundId).toList();
    final soundName = sound.isNotEmpty ? sound.first.name : reminder.soundId;

    return Dismissible(
      key: Key(reminder.id),
      background: _swipeBackground(
        context,
        alignment: Alignment.centerLeft,
        color: AppColors.lightSuccess,
        icon: isDone ? Icons.refresh_rounded : Icons.check_rounded,
      ),
      secondaryBackground: _swipeBackground(
        context,
        alignment: Alignment.centerRight,
        color: AppColors.lightError,
        icon: Icons.delete_outline_rounded,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.read<ReminderProvider>().toggleComplete(reminder.id);
          return false;
        } else {
          return await _confirmDelete(context);
        }
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          context.read<ReminderProvider>().deleteReminder(reminder.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          // Priority left border

          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: isDone
                    ? (isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.white.withOpacity(0.4))
                    : (isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.65)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDone
                      ? Colors.transparent
                      : Colors.white.withOpacity(isDark ? 0.1 : 0.4),
                  width: 1,
                ),
                boxShadow: isDone
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditReminderScreen(reminder: reminder),
                    ),
                  ),
                  onLongPress: () => _showActionSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context
                              .read<ReminderProvider>()
                              .toggleComplete(reminder.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.lightSuccess.withOpacity(0.15)
                                  : isPast
                                      ? Colors.grey.withOpacity(0.1)
                                      : category.color.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDone
                                    ? AppColors.lightSuccess
                                    : isPast
                                        ? Colors.grey.shade400
                                        : category.color,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: isDone
                                  ? Icon(Icons.check_rounded,
                                      color: AppColors.lightSuccess, size: 22)
                                  : Text(
                                      category.emoji,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reminder.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: isDone
                                          ? Colors.grey
                                          : isDark
                                              ? Colors.white
                                              : const Color(0xFF1C1C1E),
                                    ),
                              ),
                              if (reminder.description != null &&
                                  reminder.description!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  reminder.description!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.black45,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              // Date + countdown row
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded, size: 13, color: isPast && !isDone ? AppColors.lightError : Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(dateStr, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: isPast && !isDone ? AppColors.lightError : Colors.grey)),
                                  if (reminder.repeatType != 'once') ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.repeat_rounded, size: 13, color: Colors.grey),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              // Countdown + Priority row
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      reminder.countdownText,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: isDone
                                            ? AppColors.lightSuccess
                                            : isPast
                                                ? AppColors.lightError
                                                : (isDark ? Colors.white54 : Colors.black45),
                                      ),
                                    ),
                                  ),
                                  // Priority badge
                                  if (!isDone)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: priorityColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        switch (reminder.priority) {
                                          'high' => '↑ Yuqori',
                                          'low'  => '↓ Past',
                                          _      => '— O\'rta',
                                        },
                                        style: TextStyle(fontSize: 10, color: priorityColor, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.music_note_rounded, size: 13, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(soundName, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.chevron_right_rounded,
                              color: isDark ? Colors.white30 : Colors.black26,
                              size: 20,
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () async {
                                HapticFeedback.mediumImpact();
                                final confirm = await _confirmDelete(context);
                                if (confirm == true && context.mounted) {
                                  context.read<ReminderProvider>().deleteReminder(reminder.id);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.lightError.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                  color: AppColors.lightError,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeBackground(
    BuildContext context, {
    required AlignmentGeometry alignment,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(icon, color: color, size: 28),
    );
  }

  Future<void> _showActionSheet(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final isDone = reminder.isCompleted;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xF01C1C1E) : const Color(0xF0F2F2F7),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white12 : Colors.white60,
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      reminder.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        letterSpacing: -0.4,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Tahrirlash
                _ActionTile(
                  icon: Icons.edit_rounded,
                  label: 'Tahrirlash',
                  color: primary,
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditReminderScreen(reminder: reminder),
                      ),
                    );
                  },
                ),
                Divider(height: 1, indent: 56, color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06)),
                // Nusxalash
                _ActionTile(
                  icon: Icons.copy_rounded,
                  label: 'Nusxalash',
                  color: const Color(0xFF5AC8FA),
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(context);
                    context.read<ReminderProvider>().duplicateReminder(reminder.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Nusxa yaratildi'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                Divider(height: 1, indent: 56, color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06)),
                // Bajarildi toggle
                _ActionTile(
                  icon: isDone ? Icons.refresh_rounded : Icons.check_circle_rounded,
                  label: isDone ? "Qayta ochish" : "Bajarildi deb belgilash",
                  color: isDone ? Colors.orange : AppColors.lightSuccess,
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(context);
                    context.read<ReminderProvider>().toggleComplete(reminder.id);
                  },
                ),
                Divider(height: 1, indent: 56, color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06)),
                // O'chirish
                _ActionTile(
                  icon: Icons.delete_rounded,
                  label: "O'chirish",
                  color: AppColors.lightError,
                  isDark: isDark,
                  onTap: () async {
                    Navigator.pop(context);
                    final confirm = await _confirmDelete(context);
                    if (confirm == true && context.mounted) {
                      context.read<ReminderProvider>().deleteReminder(reminder.id);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("O'chirishni tasdiqlang"),
        content: Text('"${reminder.title}" o\'chirilsinmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.lightError),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: label.contains("chirish") ? color : (isDark ? Colors.white : Colors.black),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
