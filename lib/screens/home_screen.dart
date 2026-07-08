import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tinnitus_frequency_test_screen.dart';
import 'recommended_sounds_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color bgMain = Color(0xFF121826);
  static const Color bgCard = Color(0xFF1F2937);
  static const Color textMain = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF60A5FA);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Utilisateur non connecté',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgMain,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /* -------------------- Nouveau test -------------------- */

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TinnitusFrequencyTestScreen(
                      previousAnswers: {},
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('Nouveau profil acouphène'),
            ),

            const SizedBox(height: 32),

            /* -------------------- Historique -------------------- */

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Dernier profil enregistré',
                style: TextStyle(
                  color: textMain,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('tests')
                    .where('type', isEqualTo: 'tinnitus') // 🔥 filtre propre
                    .orderBy('createdAt', descending: true)
                    .limit(1)
                    .snapshots(),
                builder: (context, snapshot) {

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun profil enregistré',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  final doc = snapshot.data!.docs.first;
                  final data = doc.data() as Map<String, dynamic>;

                  final result = data['result'] as Map<String, dynamic>?;
                  final frequency = result?['frequency'];

                  if (frequency == null) {
                    return const Center(
                      child: Text(
                        'Profil incomplet',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  final createdAt = data['createdAt'] as Timestamp?;
                  final date = createdAt?.toDate();

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecommendedSoundsScreen(
                            tinnitusFrequency: frequency,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: bgCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profil acouphène personnalisé',
                            style: TextStyle(
                              color: textMain,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Consultez le profil déjà enregistré',
                            style: const TextStyle(
                              color: accent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (date != null)
                            Text(
                              'Créé le ${date.day}/${date.month}/${date.year}',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
