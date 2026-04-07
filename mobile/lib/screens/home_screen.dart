import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/reminder_card.dart';
import '../widgets/gradient_scaffold.dart';
import '../theme/app_colors.dart';
import 'add_reminder_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _filterIndex = 0;
  bool _searchVisible = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ReminderProvider>().fetchReminders());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final reminderProvider = context.watch<ReminderProvider>();
    final all = reminderProvider.reminders;
    final allUnfiltered = context.watch<ReminderProvider>().reminders;
    final pending = allUnfiltered.where((r) => !r.isCompleted).toList();
    final done = allUnfiltered.where((r) => r.isCompleted).toList();

    final today = DateTime.now();
    final todayCount = pending.where((r) =>
        r.dateTime.year == today.year &&
        r.dateTime.month == today.month &&
        r.dateTime.day == today.day).length;

    final displayed = switch (_filterIndex) {
      1 => all.where((r) => !r.isCompleted).toList(),
      2 => all.where((r) => r.isCompleted).toList(),
      _ => all,
    };

    return GradientScaffold(
      appBar: _buildAppBar(isDark, primary),
      body: SafeArea(
        child: Column(
          children: [
            if (_searchVisible)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Qidirish...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            context.read<ReminderProvider>().setSearchQuery('');
                            setState(() => _searchVisible = false);
                          },
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      onChanged: (q) => context.read<ReminderProvider>().setSearchQuery(q),
                    ),
                  ),
                ),
              ),

            if (allUnfiltered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primary.withOpacity(0.7), AppColors.lightSecondary.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _AnimatedStatItem(label: 'Jami', value: allUnfiltered.length, icon: Icons.list_alt_rounded),
                          Container(width: 1, height: 36, color: Colors.white24),
                          _AnimatedStatItem(label: 'Bugun', value: todayCount, icon: Icons.today_rounded),
                          Container(width: 1, height: 36, color: Colors.white24),
                          _AnimatedStatItem(label: 'Bajarilgan', value: done.length, icon: Icons.check_circle_outline_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Barchasi')),
                      ButtonSegment(value: 1, label: Text('Kutilmoqda')),
                      ButtonSegment(value: 2, label: Text('Bajarilgan')),
                    ],
                    selected: {_filterIndex},
                    onSelectionChanged: (s) => setState(() => _filterIndex = s.first),
                    style: const ButtonStyle(side: WidgetStatePropertyAll(BorderSide(color: Colors.transparent))),
                  ),
                ),
              ),
            ),

            Expanded(
              child: Builder(builder: (_) {
                if (reminderProvider.isLoading) {
                  return Center(child: CircularProgressIndicator(color: primary));
                }
                if (reminderProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 52, color: AppColors.lightError),
                        const SizedBox(height: 12),
                        Text(reminderProvider.error!, style: const TextStyle(color: AppColors.lightError), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => context.read<ReminderProvider>().fetchReminders(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Qayta urinish'),
                          style: OutlinedButton.styleFrom(foregroundColor: primary, side: BorderSide(color: primary)),
                        ),
                      ],
                    ),
                  );
                }
                if (displayed.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _filterIndex == 2 ? Icons.check_circle_outline_rounded : Icons.alarm_off_rounded,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _filterIndex == 2 ? "Bajarilgan eslatmalar yo'q" : _filterIndex == 1 ? "Kutilayotgan eslatmalar yo'q" : "Eslatmalar yo'q",
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: displayed.length,
                  itemBuilder: (_, i) => ReminderCard(reminder: displayed[i]),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, isDark, primary),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark, Color primary) {
    return AppBar(
      title: Text(
        'Eslatmalarim',
        style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1C1C1E)),
      ),
      actions: [
        IconButton(
          icon: Icon(_searchVisible ? Icons.search_off_rounded : Icons.search_rounded),
          onPressed: () {
            setState(() => _searchVisible = !_searchVisible);
            if (!_searchVisible) {
              _searchCtrl.clear();
              context.read<ReminderProvider>().setSearchQuery('');
            }
          },
        ),
        Consumer<ThemeProvider>(
          builder: (_, tp, __) => IconButton(
            icon: Icon(tp.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: tp.toggle,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context, bool isDark, Color primary) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.of(context).padding.bottom + 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withOpacity(isDark ? 0.12 : 0.5)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.1), blurRadius: 24, offset: const Offset(0, 8))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavItem(icon: Icons.home_rounded, label: 'Asosiy', isActive: true, color: primary, onTap: () {}),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const AddReminderScreen(),
                      transitionsBuilder: (_, anim, __, child) => SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
                        child: child,
                      ),
                      transitionDuration: const Duration(milliseconds: 350),
                    ),
                  ).then((_) => context.read<ReminderProvider>().fetchReminders()),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.lightPrimary, AppColors.lightSecondary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: primary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                  ),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Sozlamalar',
                  isActive: false,
                  color: primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.isActive, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isActive ? color : Colors.grey, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: isActive ? color : Colors.grey, fontWeight: isActive ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStatItem extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _AnimatedStatItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value.toDouble()),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOut,
          builder: (_, v, __) => Text(v.toInt().toString(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
