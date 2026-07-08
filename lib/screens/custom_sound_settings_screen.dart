import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/sound_model.dart';

class CustomSoundSettingsScreen extends StatefulWidget {
  final Sound sound;

  const CustomSoundSettingsScreen({
    super.key,
    required this.sound,
  });

  @override
  State<CustomSoundSettingsScreen> createState() =>
      _CustomSoundSettingsScreenState();
}

class _CustomSoundSettingsScreenState
    extends State<CustomSoundSettingsScreen> {
  final AudioPlayer _player = AudioPlayer();

  // 🔊 Réglages utilisateur
  double _intensity = 0.7;
  double _frequencyZone = 0.5; // 0 = grave | 1 = aigu
  double _waveType = 0.0;      // 0 = stable | 0.5 = ondulée | 1 = pulsée

  bool _isPlaying = false;
  Timer? _waveTimer;

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.loop);
  }

  /// ▶️ / ⏸ Lecture
  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _stopPlayback();
      return;
    }

    await _player.setSourceAsset(widget.sound.asset);
    await _applyAudioParameters();
    await _player.resume();

    _startWaveSimulation();

    setState(() => _isPlaying = true);
  }

  /// ⏹️ Stop propre
  Future<void> _stopPlayback() async {
    _waveTimer?.cancel();
    _waveTimer = null;

    await _player.pause();

    setState(() => _isPlaying = false);
  }

  /// ⚙️ Appliquer intensité + zone fréquentielle (simulation V1)
  Future<void> _applyAudioParameters() async {
    // Ajustement léger pour simuler grave ↔ aigu
    final double adjustedVolume =
    (_intensity + (_frequencyZone - 0.5) * 0.15).clamp(0.3, 1.0);

    await _player.setVolume(adjustedVolume);
  }

  /// 🌊 Simulation des ondes (stable / ondulée / pulsée)
  void _startWaveSimulation() {
    _waveTimer?.cancel();

    if (_waveType == 0) return;

    final Duration interval =
    _waveType < 0.5 ? const Duration(seconds: 2) : const Duration(seconds: 1);

    _waveTimer = Timer.periodic(interval, (_) {
      final double delta = _waveType < 0.5 ? 0.05 : 0.12;
      final double newVolume =
      (_intensity +
          (DateTime.now().second.isEven ? delta : -delta))
          .clamp(0.3, 1.0);

      _player.setVolume(newVolume);
    });
  }

  @override
  void dispose() {
    _waveTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: const Text(
          'Adapter le son',
          style: TextStyle(color: textMain),
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(),
          const SizedBox(height: 24),
          _intensitySlider(),
          const SizedBox(height: 24),
          _frequencySlider(),
          const SizedBox(height: 24),
          _waveTypeSlider(),
          const SizedBox(height: 32),
          _controls(context),
        ],
      ),
    );
  }

  /// 🧠 En-tête
  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.sound.name,
            style: const TextStyle(
              color: textMain,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajustez progressivement les paramètres selon votre ressenti. '
                'Il n’existe pas de réglage universel.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// 🔊 Intensité
  Widget _intensitySlider() {
    return _sliderCard(
      title: 'Intensité',
      value: _intensity,
      minLabel: 'Doux',
      maxLabel: 'Présent',
      onChanged: (v) async {
        setState(() => _intensity = v);
        await _applyAudioParameters();
      },
    );
  }

  /// 🎚️ Zone fréquentielle
  Widget _frequencySlider() {
    return _sliderCard(
      title: 'Zone fréquentielle',
      value: _frequencyZone,
      minLabel: 'Grave',
      maxLabel: 'Aigu',
      info: _frequencyLabel(),
      onChanged: (v) async {
        setState(() => _frequencyZone = v);
        await _applyAudioParameters();
      },
    );
  }

  /// 🌊 Type d’onde
  Widget _waveTypeSlider() {
    return _sliderCard(
      title: 'Type d’onde',
      value: _waveType,
      minLabel: 'Stable',
      maxLabel: 'Pulsée',
      onChanged: (v) {
        setState(() => _waveType = v);
        if (_isPlaying) {
          _startWaveSimulation();
        }
      },
    );
  }

  /// ℹ️ Info Hz indicative (non médicale)
  String _frequencyLabel() {
    final int hz = (250 + _frequencyZone * 7750).round();
    return '≈ $hz Hz (indicatif)';
  }

  /// 🎚️ Carte slider générique
  Widget _sliderCard({
    required String title,
    required double value,
    required String minLabel,
    required String maxLabel,
    required ValueChanged<double> onChanged,
    String? info,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: textMain, fontWeight: FontWeight.w600)),
          if (info != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(info,
                  style:
                  const TextStyle(color: Colors.white54, fontSize: 12)),
            ),
          Slider(
            value: value,
            min: 0,
            max: 1,
            activeColor: accent,
            inactiveColor: Colors.white24,
            onChanged: onChanged,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel, style: const TextStyle(color: Colors.white70)),
              Text(maxLabel, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ],
      ),
    );
  }

  /// ▶️ / ✅ Boutons
  Widget _controls(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _togglePlay,
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
          label: Text(_isPlaying ? 'Pause' : 'Écouter'),
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(48),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async {
            await _stopPlayback();
            Navigator.pop(context, {
              'sound': widget.sound,
              'intensity': _intensity,
              'frequencyZone': _frequencyZone,
              'waveType': _waveType,
            });
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: accent,
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: accent),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Utiliser ce son'),
        ),
      ],
    );
  }
}
