import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/reminder_card.dart';
import '../widgets/gradient_scaffold.dart';
import '../theme/app_colors.dart';
import 'add_reminder_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _currentTab = ValueNotifier<int>(0);
  final _showNav = ValueNotifier<bool>(true);
  late PageController _pageController;
  OverlayEntry? _navEntry;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReminderProvider>().fetchReminders();
      _insertNavBar();
    });
  }

  void _insertNavBar() {
    _navEntry = OverlayEntry(
      builder: (_) => _NavBarOverlay(
        tabNotifier: _currentTab,
        pageController: _pageController,
        onTabTap: _goToTab,
        showNotifier: _showNav,
      ),
    );
    Overlay.of(context).insert(_navEntry!);
  }

  @override
  void dispose() {
    _navEntry?.remove();
    _currentTab.dispose();
    _showNav.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    HapticFeedback.selectionClick();
    _showNav.value = true;
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
    _currentTab.value = index;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAddScreen() {
    HapticFeedback.mediumImpact();
    _showNav.value = false;
    Navigator.push(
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
    ).then((_) {
      if (mounted) {
        _showNav.value = true;
        context.read<ReminderProvider>().fetchReminders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (i) => _currentTab.value = i,
        children: [
          _HomeTab(onAddTap: _openAddScreen),
          const StatisticsScreen(showBackButton: false),
          const SettingsScreen(showBackButton: false),
        ],
      ),
    );
  }
}

class _NavBarOverlay extends StatelessWidget {
  final ValueNotifier<int> tabNotifier;
  final PageController pageController;
  final ValueChanged<int> onTabTap;
  final ValueNotifier<bool> showNotifier;

  const _NavBarOverlay({
    required this.tabNotifier,
    required this.pageController,
    required this.onTabTap,
    required this.showNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: showNotifier,
      builder: (_, show, __) => Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: AnimatedSlide(
          offset: show ? Offset.zero : const Offset(0, 1.5),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: Consumer<ThemeProvider>(
            builder: (_, tp, __) {
              final isDark = tp.isDark;
              final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
              return ValueListenableBuilder<int>(
                valueListenable: tabNotifier,
                builder: (_, currentTab, __) => _IosNavBar(
                  currentTab: currentTab,
                  primary: primary,
                  isDark: isDark,
                  onTabTap: onTabTap,
                  pageController: pageController,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─── iOS 26-style Navbar ─────────────────────────────────────────────────────

class _IosNavBar extends StatefulWidget {
  final int currentTab;
  final Color primary;
  final bool isDark;
  final ValueChanged<int> onTabTap;
  final PageController pageController;

  const _IosNavBar({
    required this.currentTab,
    required this.primary,
    required this.isDark,
    required this.onTabTap,
    required this.pageController,
  });

  @override
  State<_IosNavBar> createState() => _IosNavBarState();
}

class _IosNavBarState extends State<_IosNavBar> {
  double _navBarWidth = 300;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 12),
      child: GestureDetector(
        onHorizontalDragUpdate: (d) {
          if (!widget.pageController.hasClients) return;
          final pos = widget.pageController.position;
          final sensitivity = pos.viewportDimension / (_navBarWidth * 0.55);
          final newOffset = (pos.pixels - d.delta.dx * sensitivity)
              .clamp(pos.minScrollExtent, pos.maxScrollExtent);
          pos.jumpTo(newOffset);
        },
        onHorizontalDragEnd: (d) {
          if (!widget.pageController.hasClients) return;
          final page = (widget.pageController.page ?? 0).round().clamp(0, 2);
          widget.pageController.animateToPage(
            page,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          );
          HapticFeedback.selectionClick();
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            _navBarWidth = constraints.maxWidth;
            return AnimatedBuilder(
              animation: widget.pageController,
              builder: (context, _) {
                double page = widget.currentTab.toDouble();
                if (widget.pageController.hasClients) {
                  page = widget.pageController.page ?? page;
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Container(
                      height: 68,
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? Colors.white.withOpacity(0.10)
                            : Colors.white.withOpacity(0.72),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: widget.isDark
                              ? Colors.white.withOpacity(0.13)
                              : Colors.white.withOpacity(0.55),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(widget.isDark ? 0.32 : 0.10),
                            blurRadius: 28,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _NavTab(icon: Icons.home_rounded, label: 'Asosiy', index: 0, page: page, primary: widget.primary, isDark: widget.isDark, onTap: widget.onTabTap),
                          _NavTab(icon: Icons.bar_chart_rounded, label: 'Statistika', index: 1, page: page, primary: widget.primary, isDark: widget.isDark, onTap: widget.onTabTap),
                          _NavTab(icon: Icons.settings_rounded, label: 'Sozlamalar', index: 2, page: page, primary: widget.primary, isDark: widget.isDark, onTap: widget.onTabTap),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NavTab extends StatefulWidget {
  final IconData icon;
  final String label;
  final int index;
  final double page;
  final Color primary;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.index,
    required this.page,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_NavTab> createState() => _NavTabState();
}

class _NavTabState extends State<_NavTab> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.82).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeValue = (1.0 - (widget.page - widget.index).abs()).clamp(0.0, 1.0);
    final isActive = activeValue > 0.5;
    final inactiveColor = widget.isDark ? Colors.white38 : Colors.black38;
    final activeColor = Color.lerp(inactiveColor, widget.primary, activeValue)!;

    return Expanded(
      child: Listener(
        onPointerDown: (_) => _ctrl.forward(),
        onPointerUp: (_) => _ctrl.reverse(),
        onPointerCancel: (_) => _ctrl.reverse(),
        child: GestureDetector(
          onTap: () => widget.onTap(widget.index),
          behavior: HitTestBehavior.opaque,
          child: ScaleTransition(
            scale: _scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? widget.primary.withOpacity(widget.isDark ? 0.22 : 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: 1.0 + activeValue * 0.18,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(widget.icon, size: 22, color: activeColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
                      color: activeColor,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Home Tab Content ─────────────────────────────────────────────────────────

class _HomeTab extends StatefulWidget {
  final VoidCallback onAddTap;
  const _HomeTab({required this.onAddTap});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  int _filterIndex = 0;
  bool _searchVisible = false;
  final _searchCtrl = TextEditingController();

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
      appBar: _buildAppBar(isDark, primary, context),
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
                          _StatItem(label: 'Jami', value: allUnfiltered.length, icon: Icons.list_alt_rounded),
                          Container(width: 1, height: 36, color: Colors.white24),
                          _StatItem(label: 'Bugun', value: todayCount, icon: Icons.today_rounded),
                          Container(width: 1, height: 36, color: Colors.white24),
                          _StatItem(label: 'Bajarilgan', value: done.length, icon: Icons.check_circle_outline_rounded),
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
                      ButtonSegment(value: 1, label: Text('Kutilmoq')),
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
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark, Color primary, BuildContext context) {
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
        IconButton(
          icon: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primary, AppColors.lightSecondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
          ),
          onPressed: widget.onAddTap,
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
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _StatItem({required this.label, required this.value, required this.icon});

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
