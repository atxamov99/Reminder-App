import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/sound_option.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';

class SoundPickerSheet extends StatefulWidget {
  final String selectedSoundId;
  final String? selectedSoundPath;
  final void Function(SoundOption) onSelected;

  const SoundPickerSheet({
    super.key,
    required this.selectedSoundId,
    this.selectedSoundPath,
    required this.onSelected,
  });

  static Future<SoundOption?> show(
    BuildContext context, {
    required String selectedSoundId,
    String? selectedSoundPath,
  }) {
    return showModalBottomSheet<SoundOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SoundPickerSheet(
        selectedSoundId: selectedSoundId,
        selectedSoundPath: selectedSoundPath,
        onSelected: (opt) => Navigator.pop(context, opt),
      ),
    );
  }

  @override
  State<SoundPickerSheet> createState() => _SoundPickerSheetState();
}

class _SoundPickerSheetState extends State<SoundPickerSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late String _selectedId;
  List<SoundOption> _customSounds = [];
  String? _playingId;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _selectedId = widget.selectedSoundId;
    _loadCustomSounds();
  }

  Future<void> _loadCustomSounds() async {
    final list = await SoundService.instance.getCustomSounds();
    if (mounted) setState(() => _customSounds = list);
  }

  Future<void> _preview(SoundOption option) async {
    setState(() => _playingId = option.id);
    await SoundService.instance.preview(option);
    await Future.delayed(const Duration(seconds: 3));
    await SoundService.instance.stopPreview();
    if (mounted) setState(() => _playingId = null);
  }

  Future<void> _addCustomSound() async {
    final option = await SoundService.instance.pickCustomSound();
    if (option != null) {
      await _loadCustomSounds();
      setState(() => _selectedId = option.id);
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    SoundService.instance.stopPreview();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xE60A0A0F)
                : const Color(0xE6FFFFFF),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withOpacity(isDark ? 0.1 : 0.5),
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Ovoz tanlang',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TabBar(
                controller: _tabCtrl,
                indicatorColor: primary,
                labelColor: primary,
                tabs: const [
                  Tab(text: 'Asset'),
                  Tab(text: 'Tizim'),
                  Tab(text: 'Mening'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _buildSoundList(SoundOption.assetSounds),
                    _buildSoundList(SoundOption.systemSounds),
                    _buildCustomTab(),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20, 8, 20, MediaQuery.of(context).padding.bottom + 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.lightPrimary, AppColors.lightSecondary],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextButton(
                      onPressed: () {
                        final all = [
                          ...SoundOption.assetSounds,
                          ...SoundOption.systemSounds,
                          ..._customSounds,
                        ];
                        final selected = all.firstWhere(
                          (s) => s.id == _selectedId,
                          orElse: () => SoundOption.assetSounds.first,
                        );
                        widget.onSelected(selected);
                      },
                      child: const Text(
                        'Saqlash',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoundList(List<SoundOption> sounds) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: sounds.length,
      itemBuilder: (_, i) {
        final s = sounds[i];
        final isSelected = _selectedId == s.id;
        final isPlaying = _playingId == s.id;

        return GestureDetector(
          onTap: () => setState(() => _selectedId = s.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? primary.withOpacity(0.15)
                  : (isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? primary : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(s.icon, color: isSelected ? primary : null, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.name,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? primary : null,
                    ),
                  ),
                ),
                if (s.id != 'vibration_only')
                  IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(isPlaying),
                        color: primary,
                        size: 22,
                      ),
                    ),
                    onPressed: () => _preview(s),
                  ),
                if (isSelected)
                  Icon(Icons.check_circle_rounded, color: primary, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addCustomSound,
              icon: const Icon(Icons.add_rounded),
              label: const Text("Musiqa qo'shish"),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        Expanded(
          child: _customSounds.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.music_off_rounded,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        "Hali musiqa qo'shilmagan",
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : _buildSoundList(_customSounds),
        ),
      ],
    );
  }
}
