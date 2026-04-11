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
      useSafeArea: true,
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
  bool _isLoading = false;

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

  Future<void> _togglePreview(SoundOption option) async {
    if (_playingId == option.id) {
      // Stop current
      await SoundService.instance.stopPreview();
      if (mounted) setState(() => _playingId = null);
    } else {
      // Stop previous, play new
      if (_playingId != null) {
        await SoundService.instance.stopPreview();
      }
      setState(() => _playingId = option.id);
      await SoundService.instance.preview(option);
      // Auto-stop after 8 seconds
      await Future.delayed(const Duration(seconds: 8));
      if (mounted && _playingId == option.id) {
        await SoundService.instance.stopPreview();
        if (mounted) setState(() => _playingId = null);
      }
    }
  }

  Future<void> _addCustomSound() async {
    setState(() => _isLoading = true);
    final option = await SoundService.instance.pickCustomSound();
    setState(() => _isLoading = false);
    if (option != null) {
      await _loadCustomSounds();
      if (mounted) setState(() => _selectedId = option.id);
    }
  }

  Future<void> _deleteCustomSound(SoundOption option) async {
    await SoundService.instance.removeCustomSound(option.id);
    if (_selectedId == option.id) {
      setState(() => _selectedId = 'system_alarm');
    }
    await _loadCustomSounds();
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
    final sheetBg = isDark
        ? const Color(0xF01C1C1E)
        : const Color(0xF0F2F2F7);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(
                color: isDark ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.6),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            children: [
              // Handle + header
              _buildHeader(isDark, primary),
              // Segmented tabs (iOS style)
              _buildSegmentedControl(isDark, primary),
              const SizedBox(height: 8),
              // Content
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _buildSoundList(SoundOption.assetSounds, isDark, primary),
                    _buildSoundList(SoundOption.systemSounds, isDark, primary),
                    _buildCustomTab(isDark, primary),
                  ],
                ),
              ),
              // Save button
              _buildSaveButton(isDark, primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color primary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black.withOpacity(0.18),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Ovoz tanlang',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              if (_playingId != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up_rounded, size: 14, color: primary),
                      const SizedBox(width: 4),
                      Text(
                        'Ijro etilmoqda',
                        style: TextStyle(
                          fontSize: 12,
                          color: primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl(bool isDark, Color primary) {
    final labels = ['App', 'Tizim', 'Mening'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AnimatedBuilder(
        animation: _tabCtrl,
        builder: (_, __) {
          return Container(
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: List.generate(labels.length, (i) {
                final isSelected = _tabCtrl.index == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _tabCtrl.animateTo(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? Colors.white.withOpacity(0.2) : Colors.white)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: isSelected
                            ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2))]
                            : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? (isDark ? Colors.white : Colors.black)
                              : (isDark ? Colors.white54 : Colors.black38),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSoundList(List<SoundOption> sounds, bool isDark, Color primary) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      itemCount: sounds.length,
      itemBuilder: (_, i) {
        final s = sounds[i];
        final isSelected = _selectedId == s.id;
        final isPlaying = _playingId == s.id;

        return _SoundTile(
          option: s,
          isSelected: isSelected,
          isPlaying: isPlaying,
          isDark: isDark,
          primary: primary,
          onTap: () => setState(() => _selectedId = s.id),
          onPlayTap: s.id != 'vibration_only' ? () => _togglePreview(s) : null,
        );
      },
    );
  }

  Widget _buildCustomTab(bool isDark, Color primary) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: _isLoading
              ? Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: primary),
                    ),
                  ),
                )
              : GestureDetector(
                  onTap: _addCustomSound,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: primary.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_rounded, color: primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "Musiqadan tanlash",
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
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
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.music_note_rounded,
                          size: 32,
                          color: isDark ? Colors.white30 : Colors.black26,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Hali musiqa qo'shilmagan",
                        style: TextStyle(
                          color: isDark ? Colors.white38 : Colors.black38,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Yuqoridagi tugmani bosing",
                        style: TextStyle(
                          color: isDark ? Colors.white24 : Colors.black26,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  itemCount: _customSounds.length,
                  itemBuilder: (_, i) {
                    final s = _customSounds[i];
                    final isSelected = _selectedId == s.id;
                    final isPlaying = _playingId == s.id;
                    return _SoundTile(
                      option: s,
                      isSelected: isSelected,
                      isPlaying: isPlaying,
                      isDark: isDark,
                      primary: primary,
                      onTap: () => setState(() => _selectedId = s.id),
                      onPlayTap: () => _togglePreview(s),
                      onDelete: () => _deleteCustomSound(s),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(bool isDark, Color primary) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).padding.bottom + 16),
      child: GestureDetector(
        onTap: () {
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
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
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
          alignment: Alignment.center,
          child: const Text(
            'Saqlash',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _SoundTile extends StatelessWidget {
  final SoundOption option;
  final bool isSelected;
  final bool isPlaying;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;
  final VoidCallback? onPlayTap;
  final VoidCallback? onDelete;

  const _SoundTile({
    required this.option,
    required this.isSelected,
    required this.isPlaying,
    required this.isDark,
    required this.primary,
    required this.onTap,
    this.onPlayTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? primary.withOpacity(0.12)
            : (isDark ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? primary.withOpacity(0.5) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primary.withOpacity(0.2)
                        : (isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    option.icon,
                    color: isSelected ? primary : (isDark ? Colors.white54 : Colors.black38),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.name,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? primary
                          : (isDark ? const Color(0xDEFFFFFF) : const Color(0xDE000000)),
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (onDelete != null) ...[
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red.shade400),
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
                if (onPlayTap != null) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onPlayTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isPlaying ? primary : primary.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                          key: ValueKey(isPlaying),
                          color: isPlaying ? Colors.white : primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_circle_rounded, color: primary, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
