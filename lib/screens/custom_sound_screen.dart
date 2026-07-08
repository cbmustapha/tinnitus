import 'package:flutter/material.dart';
import '../data/sounds_data.dart';
import 'custom_sound_settings_screen.dart';


class CustomSoundScreen extends StatelessWidget {
  const CustomSoundScreen({super.key});

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: const Text(
          'Son personnalisé',
          style: TextStyle(color: textMain),
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _infoCard(),
          const SizedBox(height: 16),
          _soundsList(context),
        ],
      ),
    );
  }

  /// 🧠 Texte explicatif (médical / rassurant)
  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Choisissez un son de base que vous pourrez adapter ensuite '
            'selon votre ressenti. Il n’existe pas de réglage universel : '
            'prenez le temps d’explorer ce qui vous apporte le plus de confort.',
        style: TextStyle(color: Colors.white70, fontSize: 14),
      ),
    );
  }

  /// 🎧 Liste des sons personnalisables
  Widget _soundsList(BuildContext context) {
    return Column(
      children: sounds.map((sound) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: bgCard,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: const Icon(Icons.graphic_eq, color: accent),
            title: Text(
              sound.name,
              style: const TextStyle(color: textMain),
            ),
            subtitle: const Text(
              'Personnalisable',
              style: TextStyle(color: Colors.white70),
            ),
            trailing: const Icon(Icons.chevron_right, color: accent),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomSoundSettingsScreen(sound: sound),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}
