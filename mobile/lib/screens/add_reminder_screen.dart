import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/reminder_provider.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/glass_card.dart';
import '../widgets/sound_picker_sheet.dart';
import '../widgets/category_picker_sheet.dart';
import '../models/sound_option.dart';
import '../theme/app_colors.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _loading = false;

  String _soundId = 'system_alarm';
  String? _soundPath;
  String _soundName = 'Default Alarm';
  String _repeatType = 'once';
  String _categoryId = 'general';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(data: Theme.of(context), child: child!),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _pickSound() async {
    final selected = await SoundPickerSheet.show(
      context,
      selectedSoundId: _soundId,
      selectedSoundPath: _soundPath,
    );
    if (selected != null) {
      setState(() {
        _soundId = selected.id;
        _soundPath = selected.customPath;
        _soundName = selected.name;
      });
    }
  }

  Future<void> _pickCategory() async {
    final selected = await CategoryPickerSheet.show(context, selectedCategoryId: _categoryId);
    if (selected != null) setState(() => _categoryId = selected.id);
  }

  Future<void> _pickRepeat() async {
    final options = ['once', 'daily', 'weekly'];
    final labels = ['Bir marta', 'Har kun', 'Har hafta'];
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Takrorlanish', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(3, (i) {
                final isSelected = _repeatType == options[i];
                final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
                return ListTile(
                  title: Text(labels[i]),
                  trailing: isSelected ? Icon(Icons.check_circle_rounded, color: primary) : null,
                  onTap: () {
                    setState(() => _repeatType = options[i]);
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sana va vaqtni tanlang'),
          backgroundColor: AppColors.lightWarning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    final dateTime = DateTime(
      _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
      _selectedTime!.hour, _selectedTime!.minute,
    );
    setState(() => _loading = true);
    final ok = await context.read<ReminderProvider>().addReminder(
      _titleCtrl.text.trim(),
      _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      dateTime,
      soundId: _soundId,
      soundPath: _soundPath,
      repeatType: _repeatType,
      categoryId: _categoryId,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Eslatma qo'shib bo'lmadi"),
          backgroundColor: AppColors.lightError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final category = Category.fromId(_categoryId);
    final repeatLabels = {'once': 'Bir marta', 'daily': 'Har kun', 'weekly': 'Har hafta'};
    final dateStr = _selectedDate != null ? DateFormat('dd/MM/yyyy').format(_selectedDate!) : 'Sanani tanlang';
    final timeStr = _selectedTime != null ? _selectedTime!.format(context) : 'Vaqtni tanlang';

    return GradientScaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
        title: const Text('Yangi eslatma'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(labelText: 'Sarlavha *', prefixIcon: Icon(Icons.title_rounded)),
                        validator: (v) => v == null || v.isEmpty ? 'Sarlavha kiritilishi shart' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Tavsif (ixtiyoriy)', prefixIcon: Icon(Icons.notes_rounded)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _PickerTile(icon: Icons.calendar_today_rounded, label: dateStr, onTap: _pickDate, isDark: isDark)),
                    const SizedBox(width: 10),
                    Expanded(child: _PickerTile(icon: Icons.access_time_rounded, label: timeStr, onTap: _pickTime, isDark: isDark)),
                  ],
                ),
                const SizedBox(height: 12),
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingRow(icon: Icons.repeat_rounded, label: 'Takrorlanish', value: repeatLabels[_repeatType] ?? 'Bir marta', onTap: _pickRepeat, isDark: isDark, showDivider: true),
                      _SettingRow(icon: Icons.label_rounded, iconColor: category.color, label: 'Kategoriya', value: '${category.emoji} ${category.name}', onTap: _pickCategory, isDark: isDark, showDivider: true),
                      _SettingRow(icon: Icons.music_note_rounded, label: 'Ovoz', value: _soundName, onTap: _pickSound, isDark: isDark, showDivider: false),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.lightPrimary, AppColors.lightSecondary]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: primary.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: TextButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Saqlash', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 17)),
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

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _PickerTile({required this.icon, required this.label, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18, color: isDark ? Colors.white60 : Colors.black45),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: isDark ? Colors.white70 : Colors.black54),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool isDark;
  final bool showDivider;

  const _SettingRow({required this.icon, this.iconColor, required this.label, required this.value, required this.onTap, required this.isDark, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: showDivider ? BorderRadius.zero : const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor ?? (isDark ? Colors.white60 : Colors.black45)),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
                Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: isDark ? Colors.white54 : Colors.black38)),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 18, color: isDark ? Colors.white30 : Colors.black26),
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, indent: 20, endIndent: 20, color: isDark ? Colors.white12 : Colors.black12),
      ],
    );
  }
}
