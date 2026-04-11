import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/sound_option.dart';

const _nativeChannel = MethodChannel('reminder_app/battery');

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();
  static const _customKey = 'custom_sounds_list';

  Future<void> preview(SoundOption option) async {
    try {
      await _player.stop();
      if (option.id == 'vibration_only') return;

      if (option.type == SoundType.asset && option.assetPath != null) {
        await _player.setAsset(option.assetPath!).timeout(const Duration(seconds: 5));
        await _player.play();
      } else if (option.type == SoundType.system && option.systemUri != null) {
        // System sound URIs — use content URI directly
        final uri = Uri.parse(option.systemUri!);
        await _player
            .setAudioSource(AudioSource.uri(uri))
            .timeout(const Duration(seconds: 5));
        await _player.play();
      } else if (option.type == SoundType.custom && option.customPath != null) {
        final path = option.customPath!;
        // Support both content:// URIs and file paths
        final Uri uri;
        if (path.startsWith('content://') || path.startsWith('file://')) {
          uri = Uri.parse(path);
        } else {
          uri = Uri.file(path);
        }
        await _player
            .setAudioSource(AudioSource.uri(uri))
            .timeout(const Duration(seconds: 10));
        await _player.play();
      }
    } catch (e) {
      debugPrint('SoundService preview error: $e');
    }
  }

  Future<void> stopPreview() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  bool get isPlaying => _player.playing;

  Future<SoundOption?> pickCustomSound() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    if (file.path == null) return null;

    // File path o'rniga MediaStore content URI olishga harakat
    String? soundPath = file.path;
    try {
      final contentUri = await _nativeChannel.invokeMethod<String>(
        'getContentUriForPath',
        {'path': file.path},
      );
      if (contentUri != null) soundPath = contentUri;
    } catch (_) {}

    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final name = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');

    final option = SoundOption(
      id: id,
      name: name,
      type: SoundType.custom,
      customPath: soundPath,
      icon: Icons.music_note_rounded,
    );

    await _saveCustomSound(option);
    return option;
  }

  Future<void> _saveCustomSound(SoundOption option) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getCustomSounds();
    list.add(option);
    final encoded = list.map((s) => {
      'id': s.id,
      'name': s.name,
      'customPath': s.customPath,
    }).toList();
    await prefs.setString(_customKey, jsonEncode(encoded));
  }

  Future<List<SoundOption>> getCustomSounds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => SoundOption(
      id: e['id'] as String,
      name: e['name'] as String,
      type: SoundType.custom,
      customPath: e['customPath'] as String?,
      icon: Icons.music_note_rounded,
    )).toList();
  }

  Future<void> removeCustomSound(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getCustomSounds();
    list.removeWhere((s) => s.id == id);
    final encoded = list.map((s) => {
      'id': s.id,
      'name': s.name,
      'customPath': s.customPath,
    }).toList();
    await prefs.setString(_customKey, jsonEncode(encoded));
  }

  void dispose() {
    _player.dispose();
  }
}
