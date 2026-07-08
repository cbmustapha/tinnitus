import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'hearing_test_result_screen.dart';

class HearingTestToneScreen extends StatefulWidget {
  const HearingTestToneScreen({super.key});

  @override
  State<HearingTestToneScreen> createState() =>
      _HearingTestToneScreenState();
}

class _HearingTestToneScreenState extends State<HearingTestToneScreen> {

  final AudioPlayer _player = AudioPlayer();
  final user = FirebaseAuth.instance.currentUser;

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  final List<int> _frequencies = [250, 500, 1000, 2000, 4000, 8000];
  final List<int> _dbLevels = [20, 30, 40, 50, 60];

  int _freqIndex = 0;
  int _dbIndex = 0;

  String _currentEar = "left";

  final Map<int, int> _leftResults = {};
  final Map<int, int> _rightResults = {};

  bool _isTesting = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  /* ================= FIRESTORE STREAM ================= */

  Stream<QuerySnapshot> _hearingStream() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('tests')
        .where('type', isEqualTo: 'hearing')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots();
  }

  /* ================= BUILD ================= */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        backgroundColor: bgMain,
        elevation: 0,
        title: const Text(
          "Évaluation auditive",
          style: TextStyle(color: textMain),
        ),
      ),
      body: _isTesting
          ? _buildTestUI()
          : StreamBuilder<QuerySnapshot>(
        stream: _hearingStream(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return _buildStartButton();
          }

          final result = docs.first['result'];
          final leftScore = result['leftScore'];
          final rightScore = result['rightScore'];

          return _buildHistoryUI(leftScore, rightScore);
        },
      ),
    );
  }

  /* ================= HISTORIQUE ================= */

  Widget _buildHistoryUI(int leftScore, int rightScore) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [

          ElevatedButton(
            onPressed: _startNewTest,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text("Nouveau test"),
          ),

          const SizedBox(height: 32),

          _scoreCard("Oreille gauche", leftScore),
          const SizedBox(height: 20),
          _scoreCard("Oreille droite", rightScore),
        ],
      ),
    );
  }

  Widget _scoreCard(String title, int score) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textMain,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "$score / 10",
            style: const TextStyle(
              color: accent,
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Center(
      child: ElevatedButton(
        onPressed: _startNewTest,
        child: const Text("Commencer le test"),
      ),
    );
  }

  /* ================= START TEST ================= */

  void _startNewTest() {
    setState(() {
      _isTesting = true;
      _freqIndex = 0;
      _dbIndex = 0;
      _currentEar = "left";
      _leftResults.clear();
      _rightResults.clear();
    });

    _playSound();
  }

  /* ================= AUDIO ================= */

  Future<void> _playSound() async {
    await _player.stop();

    final freq = _frequencies[_freqIndex];
    final db = _dbLevels[_dbIndex];
    final asset = 'sounds/hearing/tone_${freq}_$db.wav';

    await _player.setBalance(_currentEar == "left" ? -1.0 : 1.0);
    await _player.setSourceAsset(asset);
    await _player.resume();
  }

  Future<void> _stopSound() async {
    await _player.stop();
  }

  /* ================= TEST LOGIC ================= */

  Future<void> _heard() async {
    await _stopSound();

    if (_currentEar == "left") {
      _leftResults[_frequencies[_freqIndex]] = _dbLevels[_dbIndex];
    } else {
      _rightResults[_frequencies[_freqIndex]] = _dbLevels[_dbIndex];
    }

    _nextFrequency();
  }

  Future<void> _notHeard() async {
    await _stopSound();

    if (_dbIndex < _dbLevels.length - 1) {
      _dbIndex++;
      await _playSound();
    } else {

      if (_currentEar == "left") {
        _leftResults[_frequencies[_freqIndex]] = 70;
      } else {
        _rightResults[_frequencies[_freqIndex]] = 70;
      }

      _nextFrequency();
    }
  }

  void _nextFrequency() {
    _dbIndex = 0;

    if (_freqIndex < _frequencies.length - 1) {
      setState(() => _freqIndex++);
      _playSound();
    } else {

      if (_currentEar == "left") {

        setState(() {
          _currentEar = "right";
          _freqIndex = 0;
        });

        _showEarSwitchMessage();
        _playSound();

      } else {
        _finishTest();
      }
    }
  }

  void _showEarSwitchMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Test terminé pour l’oreille gauche.\nNous passons maintenant à l’oreille droite.",
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _finishTest() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HearingTestResultScreen(
          resultsPerEar: {
            "left": _leftResults,
            "right": _rightResults,
          },
        ),
      ),
    );

    setState(() {
      _isTesting = false;
    });
  }

  /* ================= TEST UI ================= */

  Widget _buildTestUI() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: _testCard(),
    );
  }

  Widget _testCard() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Text(
              "Oreille ${_currentEar == "left" ? "Gauche" : "Droite"}",
              style: const TextStyle(
                color: textMain,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _playSound,
              child: const Text("Réécouter"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _heard,
              child: const Text("Oui"),
            ),

            const SizedBox(height: 10),

            OutlinedButton(
              onPressed: _notHeard,
              child: const Text("Non"),
            ),
          ],
        ),
      ),
    );
  }
}
