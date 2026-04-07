import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reminder.dart';
import '../models/sound_option.dart';
import '../providers/reminder_provider.dart';
import '../screens/edit_reminder_screen.dart';
import '../theme/app_colors.dart';
import '../theme/glass_decoration.dart';
import 'category_picker_sheet.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;

  const ReminderCard({super.key, required this.reminder});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPast = reminder.dateTime.isBefore(DateTime.now());
    final isDone = reminder.isCompleted;
    final dateStr = DateFormat('dd MMM, HH:mm').format(reminder.dateTime);
    final category = Category.fromId(reminder.categoryId);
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
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 13,
                                    color: isPast && !isDone
                                        ? AppColors.lightError
                                        : Colors.grey,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    dateStr,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: isPast && !isDone
                                              ? AppColors.lightError
                                              : Colors.grey,
                                        ),
                                  ),
                                  if (isPast && !isDone) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightError
                                            .withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "O'tdi",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.lightError,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (reminder.repeatType != 'once') ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.repeat_rounded,
                                      size: 13,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.music_note_rounded,
                                      size: 13, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(
                                    soundName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? Colors.white30 : Colors.black26,
                          size: 20,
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
