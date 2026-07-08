import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HearingTestResultScreen extends StatefulWidget {
  final Map<String, Map<int, int>> resultsPerEar;

  const HearingTestResultScreen({
    super.key,
    required this.resultsPerEar,
  });

  @override
  State<HearingTestResultScreen> createState() =>
      _HearingTestResultScreenState();
}

class _HearingTestResultScreenState
    extends State<HearingTestResultScreen> {

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  late int leftScore;
  late int rightScore;

  @override
  void initState() {
    super.initState();
    leftScore = _calculateScore(widget.resultsPerEar['left'] ?? {});
    rightScore = _calculateScore(widget.resultsPerEar['right'] ?? {});
    _saveResult();
  }

  Future<void> _saveResult() async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('tests')
        .add({
      "type": "hearing",
      "createdAt": FieldValue.serverTimestamp(),
      "result": {
        "leftScore": leftScore,
        "rightScore": rightScore,
      }
    });
  }

  int _calculateScore(Map<int, int> results) {
    if (results.isEmpty) return 0;

    double totalDb = 0;
    results.forEach((freq, db) {
      totalDb += db;
    });

    double averageDb = totalDb / results.length;
    double score = ((70 - averageDb) / 50) * 10;

    score = score.clamp(0, 10);

    return score.round();
  }

  void _backToEvaluation() {
    Navigator.pop(context); // 🔥 SIMPLE ET PROPRE
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgMain,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: bgMain,
        title: const Text(
          "Résultats auditifs",
          style: TextStyle(color: textMain),
        ),
      ),
      body: Center(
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
                "Oreille gauche : $leftScore / 10",
                style: const TextStyle(
                  color: accent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Oreille droite : $rightScore / 10",
                style: const TextStyle(
                  color: accent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _backToEvaluation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Retour à l'évaluation"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
