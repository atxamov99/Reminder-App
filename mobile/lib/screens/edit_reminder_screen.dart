import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/sound_picker_sheet.dart';
import '../widgets/category_picker_sheet.dart';
import '../models/sound_option.dart';
import '../theme/app_colors.dart';

class EditReminderScreen extends StatefulWidget {
  final Reminder reminder;
  const EditReminderScreen({super.key, required this.reminder});

  @override
  State<EditReminderScreen> createState() => _EditReminderScreenState();
}

class _EditReminderScreenState extends State<EditReminderScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  final _titleFocus = FocusNode();
  final _descFocus = FocusNode();
  late DateTime? _selectedDate;
  late TimeOfDay? _selectedTime;
  bool _loading = false;

  late String _soundId;
  late String? _soundPath;
  late String _soundName;
  late String _repeatType;
  late String _categoryId;

  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    final r = widget.reminder;
    _titleCtrl = TextEditingController(text: r.title);
    _descCtrl = TextEditingController(text: r.description ?? '');
    _selectedDate = r.dateTime;
    _selectedTime = TimeOfDay.fromDateTime(r.dateTime);
    _soundId = r.soundId;
    _soundPath = r.soundPath;
    _repeatType = r.repeatType;
    _categoryId = r.categoryId;

    final allSounds = [...SoundOption.assetSounds, ...SoundOption.systemSounds];
    final found = allSounds.where((s) => s.id == _soundId).toList();
    _soundName = found.isNotEmpty ? found.first.name : _soundId;

    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _titleFocus.dispose();
    _descFocus.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(primary: AppColors.darkPrimary)
                : ColorScheme.light(primary: AppColors.lightPrimary),
          ),
          child: child!,
        );
      },
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    HapticFeedback.selectionClick();
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(primary: AppColors.darkPrimary)
                : ColorScheme.light(primary: AppColors.lightPrimary),
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _pickSound() async {
    HapticFeedback.selectionClick();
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
    HapticFeedback.selectionClick();
    final selected = await CategoryPickerSheet.show(context, selectedCategoryId: _categoryId);
    if (selected != null) setState(() => _categoryId = selected.id);
  }

  Future<void> _pickRepeat() async {
    HapticFeedback.selectionClick();
    final options = ['once', 'daily', 'weekly'];
    final labels = ['Bir marta', 'Har kun', 'Har hafta'];
    final icons = [Icons.looks_one_rounded, Icons.repeat_one_rounded, Icons.repeat_rounded];

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) {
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
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Takrorlanish',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          letterSpacing: -0.5,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(3, (i) {
                    final isSelected = _repeatType == options[i];
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _repeatType = options[i]);
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          child: Row(
                            children: [
                              Icon(
                                icons[i],
                                size: 20,
                                color: isSelected ? primary : (isDark ? Colors.white60 : Colors.black45),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  labels[i],
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: isDark ? Colors.white : Colors.black,
                                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_rounded, color: primary, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }
    if (_selectedDate == null || _selectedTime == null) return;
    HapticFeedback.mediumImpact();
    final dateTime = DateTime(
      _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
      _selectedTime!.hour, _selectedTime!.minute,
    );
    if (dateTime.isBefore(DateTime.now())) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vaqt kelajakda bo\'lishi kerak'),
          backgroundColor: AppColors.lightError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    final ok = await context.read<ReminderProvider>().updateReminder(
      widget.reminder.id,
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
      HapticFeedback.lightImpact();
      Navigator.pop(context);
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Eslatmani yangilab bo'lmadi"),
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
    final dateStr = _selectedDate != null
        ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
        : 'Sanani tanlang';
    final timeStr = _selectedTime != null
        ? _selectedTime!.format(context)
        : 'Vaqtni tanlang';
    final hasDate = _selectedDate != null;
    final hasTime = _selectedTime != null;

    return GradientScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            HapticFeedback.selectionClick();
            Navigator.pop(context);
          },
        ),
        title: const Text('Eslatmani tahrirlash'),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Description card
                    _LiquidGlassCard(
                      isDark: isDark,
                      child: Column(
                        children: [
                          _IosTextField(
                            controller: _titleCtrl,
                            focusNode: _titleFocus,
                            label: 'Sarlavha',
                            icon: Icons.title_rounded,
                            isDark: isDark,
                            primary: primary,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Sarlavha kiritilishi shart' : null,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) =>
                                FocusScope.of(context).requestFocus(_descFocus),
                          ),
                          Divider(
                            height: 1,
                            indent: 16,
                            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06),
                          ),
                          _IosTextField(
                            controller: _descCtrl,
                            focusNode: _descFocus,
                            label: 'Tavsif (ixtiyoriy)',
                            icon: Icons.notes_rounded,
                            isDark: isDark,
                            primary: primary,
                            maxLines: 2,
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Date & Time
                    Row(
                      children: [
                        Expanded(
                          child: _DateTimeTile(
                            icon: Icons.calendar_today_rounded,
                            label: dateStr,
                            hasValue: hasDate,
                            onTap: _pickDate,
                            isDark: isDark,
                            primary: primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DateTimeTile(
                            icon: Icons.access_time_rounded,
                            label: timeStr,
                            hasValue: hasTime,
                            onTap: _pickTime,
                            isDark: isDark,
                            primary: primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Settings group
                    _LiquidGlassCard(
                      isDark: isDark,
                      child: Column(
                        children: [
                          _IosSettingRow(
                            icon: Icons.repeat_rounded,
                            label: 'Takrorlanish',
                            value: repeatLabels[_repeatType] ?? 'Bir marta',
                            onTap: _pickRepeat,
                            isDark: isDark,
                            primary: primary,
                            showDivider: true,
                          ),
                          _IosSettingRow(
                            icon: Icons.label_rounded,
                            iconColor: category.color,
                            label: 'Kategoriya',
                            value: '${category.emoji} ${category.name}',
                            onTap: _pickCategory,
                            isDark: isDark,
                            primary: primary,
                            showDivider: true,
                          ),
                          _IosSettingRow(
                            icon: Icons.music_note_rounded,
                            label: 'Ovoz',
                            value: _soundName,
                            onTap: _pickSound,
                            isDark: isDark,
                            primary: primary,
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    _SpringSaveButton(
                      loading: _loading,
                      primary: primary,
                      onTap: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Liquid Glass Card ────────────────────────────────────────────────────────

class _LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const _LiquidGlassCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.white.withOpacity(0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.8),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─── iOS Text Field ───────────────────────────────────────────────────────────

class _IosTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final IconData icon;
  final bool isDark;
  final Color primary;
  final int maxLines;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const _IosTextField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.icon,
    required this.isDark,
    required this.primary,
    this.maxLines = 1,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      maxLines: maxLines,
      validator: validator,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      style: TextStyle(
        fontSize: 16,
        color: isDark ? Colors.white : Colors.black,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

// ─── Date/Time Tile ───────────────────────────────────────────────────────────

class _DateTimeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool hasValue;
  final VoidCallback onTap;
  final bool isDark;
  final Color primary;

  const _DateTimeTile({
    required this.icon,
    required this.label,
    required this.hasValue,
    required this.onTap,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: hasValue
                  ? primary.withOpacity(isDark ? 0.18 : 0.1)
                  : (isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.white.withOpacity(0.72)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasValue
                    ? primary.withOpacity(0.4)
                    : (isDark
                        ? Colors.white.withOpacity(0.12)
                        : Colors.white.withOpacity(0.8)),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: hasValue ? primary : (isDark ? Colors.white54 : Colors.black38),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                      color: hasValue
                          ? (isDark ? Colors.white : Colors.black)
                          : (isDark ? Colors.white54 : Colors.black45),
                    ),
                    overflow: TextOverflow.ellipsis,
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

// ─── iOS Setting Row ──────────────────────────────────────────────────────────

class _IosSettingRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool isDark;
  final Color primary;
  final bool showDivider;

  const _IosSettingRow({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
    required this.isDark,
    required this.primary,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: (iconColor ?? primary).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      size: 17,
                      color: iconColor ?? primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? const Color(0x73FFFFFF) : Colors.black38,
                        fontWeight: FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: isDark ? Colors.white24 : Colors.black26,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 58,
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06),
          ),
      ],
    );
  }
}

// ─── Spring Save Button ───────────────────────────────────────────────────────

class _SpringSaveButton extends StatefulWidget {
  final bool loading;
  final Color primary;
  final VoidCallback onTap;

  const _SpringSaveButton({
    required this.loading,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_SpringSaveButton> createState() => _SpringSaveButtonState();
}

class _SpringSaveButtonState extends State<_SpringSaveButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 300),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (!widget.loading) {
          HapticFeedback.lightImpact();
          _ctrl.forward();
        }
      },
      onTapUp: (_) {
        _ctrl.reverse();
        if (!widget.loading) widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.loading
                  ? [
                      AppColors.lightPrimary.withOpacity(0.5),
                      AppColors.lightSecondary.withOpacity(0.5),
                    ]
                  : const [AppColors.lightPrimary, AppColors.lightSecondary],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: widget.loading
                ? []
                : [
                    BoxShadow(
                      color: widget.primary.withOpacity(0.38),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.loading
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      key: ValueKey('text'),
                      'Yangilash',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        letterSpacing: -0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
