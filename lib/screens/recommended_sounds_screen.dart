import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RecommendedSoundsScreen extends StatefulWidget {
  final int tinnitusFrequency;

  const RecommendedSoundsScreen({
    super.key,
    required this.tinnitusFrequency,
  });

  @override
  State<RecommendedSoundsScreen> createState() =>
      _RecommendedSoundsScreenState();
}

class _RecommendedSoundsScreenState
    extends State<RecommendedSoundsScreen> {

  final AudioPlayer _player = AudioPlayer();
  String? _currentSound;

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  /* ------------------------------------------------ */
  /* 🔢 Fréquences les plus proches                  */
  /* ------------------------------------------------ */

  List<int> _closest(int target, List<int> available, int count) {
    final sorted = [...available]
      ..sort((a, b) =>
          (a - target).abs().compareTo((b - target).abs()));
    return sorted.take(count).toList();
  }

  /* ------------------------------------------------ */
  /* ▶ Lecture                                       */
  /* ------------------------------------------------ */

  Future<void> _play(String asset, Duration duration) async {
    await _player.stop();
    _currentSound = asset;

    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setSourceAsset(asset);
    await _player.setVolume(0.25);
    await _player.resume();

    Future.delayed(duration, () async {
      if (_currentSound == asset) {
        await _player.stop();
        _currentSound = null;
        setState(() {});
      }
    });

    setState(() {});
  }

  Future<void> _stop() async {
    await _player.stop();
    _currentSound = null;
    setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  /* ------------------------------------------------ */
  /* UI                                              */
  /* ------------------------------------------------ */

  @override
  Widget build(BuildContext context) {

    final f = widget.tinnitusFrequency;

    final pinkFreqs = List.generate(40, (i) => 250 + i * 250);
    final whiteFreqs = [500,1500,2500,3500,4500,5500,6500,7500,8500,9500];
    final brownFreqs = whiteFreqs;

    final pink = _closest(f, pinkFreqs, 3);
    final brown = _closest(f, brownFreqs, 2);
    final white = _closest(f, whiteFreqs, 2);

    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: const Text(
          'Programme sonore personnalisé',
          style: TextStyle(color: textMain),
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [

            _profileHeader(),

            const SizedBox(height: 24),

            _section(
              'Bruit rose (recommandé)',
              pink,
              'pink',
              const [
                'Programme principal',
                'Variation douce',
                'Variation dynamique',
              ],
            ),

            _section(
              'Bruit brun (relaxant)',
              brown,
              'brown',
              const [
                'Version profonde',
                'Version très douce',
              ],
            ),

            _section(
              'Bruit blanc',
              white,
              'white',
              const [
                'Version claire',
                'Version légère',
              ],
            ),

            const SizedBox(height: 20),

            if (_currentSound != null)
              ElevatedButton(
                onPressed: _stop,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Arrêter la lecture'),
              ),
          ],
        ),
      ),
    );
  }

  /* ------------------------------------------------ */
  /* 🎧 Header professionnel                         */
  /* ------------------------------------------------ */

  Widget _profileHeader() {

    String profile;
    String description;

    final freq = widget.tinnitusFrequency;

    if (freq < 2000) {
      profile = "Profil basse fréquence";
      description =
      "Votre analyse indique une tonalité grave. Les programmes proposés visent un masquage progressif et confortable.";
    } else if (freq < 5000) {
      profile = "Profil fréquence intermédiaire";
      description =
      "Votre profil se situe dans une zone médiane. Les sons recommandés sont ajustés pour un équilibre optimal.";
    } else {
      profile = "Profil haute fréquence";
      description =
      "Votre analyse révèle une tonalité aiguë. Les programmes proposés ciblent les fréquences élevées pour améliorer le confort auditif.";
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Analyse terminée',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile,
            style: const TextStyle(
              color: accent,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /* ------------------------------------------------ */
  /* 📦 Section                                      */
  /* ------------------------------------------------ */

  Widget _section(
      String title,
      List<int> freqs,
      String type,
      List<String> labels,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textMain,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < freqs.length; i++)
            _soundTile(type, freqs[i], labels[i]),
        ],
      ),
    );
  }

  /* ------------------------------------------------ */
  /* 🎵 Tile son                                     */
  /* ------------------------------------------------ */

  Widget _soundTile(String type, int freq, String label) {

    final file = 'sounds/$type/$type$freq.wav';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _btn('15 min', () => _play(file, const Duration(minutes: 15))),
            const SizedBox(width: 8),
            _btn('1 h', () => _play(file, const Duration(hours: 1))),
            const SizedBox(width: 8),
            _btn('2 h', () => _play(file, const Duration(hours: 2))),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _btn(String text, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: textMain,
          side: const BorderSide(color: accent),
        ),
        child: Text(text),
      ),
    );
  }
}