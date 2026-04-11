import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/reminder_provider.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/category_picker_sheet.dart';
import '../theme/app_colors.dart';

class StatisticsScreen extends StatelessWidget {
  final bool showBackButton;
  const StatisticsScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final provider = context.watch<ReminderProvider>();

    final total = provider.totalCount;
    final completed = provider.completedCount;
    final pending = provider.pendingCount;
    final overdue = provider.overdueCount;
    final today = provider.todayCount;
    final completionRate = total == 0 ? 0.0 : completed / total;
    final statsByCategory = provider.statsByCategory;

    return GradientScaffold(
      appBar: AppBar(
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () { HapticFeedback.selectionClick(); Navigator.pop(context); },
              )
            : null,
        automaticallyImplyLeading: showBackButton,
        title: const Text('Statistika'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overview cards
              _sectionTitle('Umumiy ko\'rinish', isDark),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _StatCard(value: total, label: 'Jami', icon: Icons.list_alt_rounded, color: primary, isDark: isDark)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(value: completed, label: 'Bajarildi', icon: Icons.check_circle_rounded, color: AppColors.lightSuccess, isDark: isDark)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _StatCard(value: pending, label: 'Kutilmoqda', icon: Icons.pending_rounded, color: const Color(0xFFFF9500), isDark: isDark)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(value: overdue, label: "O'tib ketdi", icon: Icons.alarm_off_rounded, color: AppColors.lightError, isDark: isDark)),
                ],
              ),
              const SizedBox(height: 10),
              _StatCard(value: today, label: 'Bugun', icon: Icons.today_rounded, color: const Color(0xFF5AC8FA), isDark: isDark, fullWidth: true),

              const SizedBox(height: 24),

              // Completion rate
              _sectionTitle('Bajarish foizi', isDark),
              const SizedBox(height: 10),
              _CompletionRateCard(rate: completionRate, completed: completed, total: total, isDark: isDark, primary: primary),

              const SizedBox(height: 24),

              // By category
              if (statsByCategory.isNotEmpty) ...[
                _sectionTitle('Kategoriya bo\'yicha', isDark),
                const SizedBox(height: 10),
                ...statsByCategory.entries.map((entry) {
                  final category = Category.fromId(entry.key);
                  final catTotal = entry.value['total']!;
                  final catDone = entry.value['completed']!;
                  final rate = catTotal == 0 ? 0.0 : catDone / catTotal;
                  return _CategoryStatRow(
                    category: category,
                    total: catTotal,
                    completed: catDone,
                    rate: rate,
                    isDark: isDark,
                    primary: primary,
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white38 : Colors.black38,
        letterSpacing: 0.5,
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final bool fullWidth;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white12 : Colors.white.withOpacity(0.8), width: 0.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value.toDouble()),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (_, v, __) => Text(
                      v.toInt().toString(),
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black, height: 1),
                    ),
                  ),
                  Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Completion Rate Card ─────────────────────────────────────────────────────

class _CompletionRateCard extends StatelessWidget {
  final double rate;
  final int completed;
  final int total;
  final bool isDark;
  final Color primary;

  const _CompletionRateCard({
    required this.rate,
    required this.completed,
    required this.total,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (rate * 100).toStringAsFixed(0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white12 : Colors.white.withOpacity(0.8), width: 0.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$completed / $total eslatma', style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : Colors.black54)),
                  Text('$percent%', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: primary, height: 1)),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: rate),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOut,
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 10,
                    backgroundColor: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RateLabel(color: primary, label: 'Bajarildi', isDark: isDark),
                  _RateLabel(color: AppColors.lightError, label: "Bajarilmadi", isDark: isDark),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RateLabel extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDark;
  const _RateLabel({required this.color, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
      ],
    );
  }
}

// ─── Category Stat Row ────────────────────────────────────────────────────────

class _CategoryStatRow extends StatelessWidget {
  final Category category;
  final int total;
  final int completed;
  final double rate;
  final bool isDark;
  final Color primary;

  const _CategoryStatRow({
    required this.category,
    required this.total,
    required this.completed,
    required this.rate,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.white12 : Colors.white.withOpacity(0.8), width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(category.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black)),
              ),
              Text('$completed/$total', style: TextStyle(fontSize: 13, color: isDark ? Colors.white54 : Colors.black45)),
              const SizedBox(width: 8),
              Text('${(rate * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: category.color)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: rate),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
