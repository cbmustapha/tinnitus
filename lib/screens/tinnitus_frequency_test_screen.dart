import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/test_service.dart';
import 'recommended_sounds_screen.dart';

class TinnitusFrequencyTestScreen extends StatefulWidget {
  final Map<String, String> previousAnswers;

  const TinnitusFrequencyTestScreen({
    super.key,
    required this.previousAnswers,
  });

  @override
  State<TinnitusFrequencyTestScreen> createState() =>
      _TinnitusFrequencyTestScreenState();
}

class _TinnitusFrequencyTestScreenState
    extends State<TinnitusFrequencyTestScreen> {

  final AudioPlayer _player = AudioPlayer();
  final TestService _testService = TestService();

  final List<int> _frequencies =
  List.generate(40, (i) => 250 + (i * 250));

  int _minIndex = 0;
  int _maxIndex = 39;
  int _currentIndex = 20;
  int _step = 0;

  bool _questionnaireDone = false;

  final Map<String, String> _medicalAnswers = {};

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.stop);
  }

  Widget _question(String key, String question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: const TextStyle(color: textMain)),
        const SizedBox(height: 8),
        Row(
          children: [
            _choice(key, "Oui"),
            const SizedBox(width: 12),
            _choice(key, "Non"),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _choice(String key, String value) {
    return ChoiceChip(
      label: Text(value),
      selected: _medicalAnswers[key] == value,
      onSelected: (_) {
        setState(() {
          _medicalAnswers[key] = value;
        });
      },
      selectedColor: accent,
    );
  }

  Widget _buildQuestionnaire() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text(
              "Quelques questions avant le test",
              style: TextStyle(
                color: textMain,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _question("noiseExposure", "Exposition récente à un bruit fort ?"),
            _question("stress", "Êtes-vous actuellement stressé ?"),
            _question("hearingLoss", "Ressentez-vous une perte auditive ?"),
            _question("jawPain", "Douleurs mâchoire ou cervicales ?"),
            _question("pulsatile", "Le son est-il synchronisé avec votre pouls ?"),
            _question("emotionalShock",
                "Votre acouphène fait-il suite à un choc émotionnel ?"),
            _question("physicalTrauma",
                "Votre acouphène fait-il suite à un accident ou un choc physique ?"),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _questionnaireDone = true;
                });
                _playCurrent();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
              ),
              child: const Text("Commencer le test"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _playCurrent() async {
    await _player.stop();
    final freq = _frequencies[_currentIndex];
    await _player.setSourceAsset('sounds/frequency/$freq.wav');
    await _player.setVolume(0.25);
    await _player.resume();
  }

  Future<void> _answerHigher() async {
    await _player.stop();
    _minIndex = _currentIndex + 1;
    _nextStep();
  }

  Future<void> _answerLower() async {
    await _player.stop();
    _maxIndex = _currentIndex - 1;
    _nextStep();
  }

  Future<void> _answerMatch() async {
    await _player.stop();
    await _finishTest();
  }

  Future<void> _nextStep() async {
    _step++;

    if (_step >= 6 || _minIndex > _maxIndex) {
      await _finishTest();
      return;
    }

    setState(() {
      _currentIndex = (_minIndex + _maxIndex) ~/ 2;
    });

    await _playCurrent();
  }

  Future<void> _finishTest() async {
    final freq = _frequencies[_currentIndex];

    await _testService.saveTest(
      type: "tinnitus",
      result: {
        "frequency": freq,
        "initialAnswers": widget.previousAnswers,
        "medicalAnswers": _medicalAnswers,
      },
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendedSoundsScreen(
          tinnitusFrequency: freq,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: const Text(
          'Identification de votre acouphène',
          style: TextStyle(color: textMain),
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _questionnaireDone
            ? _buildTestCard()
            : _buildQuestionnaire(),
      ),
    );
  }

  Widget _buildTestCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Comparez le son avec votre acouphène',
            style: TextStyle(color: textMain),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _playCurrent,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: const Text('Réécouter'),
          ),
          const SizedBox(height: 24),
          _choiceButton('Plus grave', _answerLower),
          const SizedBox(height: 12),
          _choiceButton('Plus aigu', _answerHigher),
          const SizedBox(height: 12),
          _choiceButton('Très proche', _answerMatch),
        ],
      ),
    );
  }

  Widget _choiceButton(String text, VoidCallback action) {
    return OutlinedButton(
      onPressed: action,
      style: OutlinedButton.styleFrom(
        foregroundColor: textMain,
        side: const BorderSide(color: accent),
      ),
      child: Text(text),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}