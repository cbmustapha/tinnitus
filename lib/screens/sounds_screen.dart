import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/sounds_data.dart';
import 'custom_sound_screen.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  final AudioPlayer _player = AudioPlayer();

  int? _currentIndex;
  Timer? _sleepTimer;
  int? _selectedMinutes;

  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.loop);
  }

  /// ▶️ / ⏸ Gestion centrale du son
  Future<void> _toggleSound(int index) async {
    try {
      // ⏸ Si on clique sur le son déjà actif
      if (_currentIndex == index) {
        await _pauseSound();
        return;
      }

      // 🔴 Reset UI de l'ancien son AVANT de lancer le nouveau
      setState(() {
        _currentIndex = null;
      });

      _sleepTimer?.cancel();
      _selectedMinutes = null;

      await _player.pause();

      await _player.setSourceAsset(
        sounds[index].asset,
      );

      await _player.resume();

      // 🟢 Nouveau son actif
      setState(() {
        _currentIndex = index;
      });
    } catch (e) {
      debugPrint('Erreur audio: $e');
    }
  }

  /// ⏸ Pause propre (utilisée aussi par le minuteur)
  Future<void> _pauseSound() async {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _selectedMinutes = null;

    await _player.pause();

    setState(() {
      _currentIndex = null;
    });
  }

  /// ⏱️ Minuteur d'arrêt
  void _startTimer(int minutes) {
    _sleepTimer?.cancel();
    _selectedMinutes = minutes;

    _sleepTimer = Timer(
      Duration(minutes: minutes),
          () async {
        await _pauseSound();
      },
    );

    setState(() {});
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ⏱️ Minuteur
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Arrêt automatique',
                style: TextStyle(color: textMain, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                children: [15, 30, 60].map((minutes) {
                  final selected = _selectedMinutes == minutes;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$minutes min'),
                      selected: selected,
                      onSelected: _currentIndex == null
                          ? null
                          : (_) => _startTimer(minutes),
                      selectedColor: accent,
                      backgroundColor: bgCard,
                      labelStyle: TextStyle(
                        color: selected ? Colors.black : textMain,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        // 🎛️ SON PERSONNALISÉ (AJOUT)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CustomSoundScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withOpacity(0.4)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.tune, color: accent, size: 28),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Créer un son personnalisé',
                          style: TextStyle(
                            color: textMain,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Adapter le son selon votre ressenti',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: accent),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),
        const Divider(color: Colors.white12),

        // 🎧 Liste des sons
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sounds.length,
            itemBuilder: (context, index) {
              final sound = sounds[index];
              final isPlaying = _currentIndex == index;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(
                    sound.name,
                    style: const TextStyle(color: textMain),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                      color: isPlaying ? accent : textMain,
                      size: 32,
                    ),
                    onPressed: () => _toggleSound(index),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
