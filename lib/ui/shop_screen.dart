import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Stack(
        children: [
          /// 🌌 BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.4,
                colors: [
                  Color(0xFF1A1A2E),
                  Color(0xFF0F2027),
                  Color(0xFF000000),
                ],
              ),
            ),
          ),

          /// 🚨 GLOWS
          Positioned(
            top: -160,
            left: -140,
            child: _glow(Colors.redAccent.withOpacity(0.25)),
          ),
          Positioned(
            bottom: -160,
            right: -140,
            child: _glow(Colors.blueAccent.withOpacity(0.25)),
          ),

          /// 🔙 BACK
          SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          /// 🛒 SHOP
          if (user != null)
            Column(
              children: [
                const SizedBox(height: 70),

                /// 💎 DIAMOND BAR (SAFE)
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    int diamonds = 0;

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>?;

                      diamonds = data?['diamonds'] ?? 0;

                      /// 🔐 AUTO-INIT diamonds if missing
                      if (data != null && !data.containsKey('diamonds')) {
                        FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .set(
                          {'diamonds': 0},
                          SetOptions(merge: true),
                        );
                      }
                    }

                    return _diamondBar(diamonds);
                  },
                ),

                const SizedBox(height: 30),

                /// 🛍️ ITEMS
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: const [
                      ShopItemCard(
                        id: 'shadow_mask',
                        title: 'Shadow Mask',
                        description: 'Harder to detect by guards',
                        price: 50,
                        icon: Icons.visibility_off,
                      ),
                      ShopItemCard(
                        id: 'silent_boots',
                        title: 'Silent Boots',
                        description: 'Move without sound',
                        price: 75,
                        icon: Icons.directions_walk,
                      ),
                      ShopItemCard(
                        id: 'emp_charge',
                        title: 'EMP Charge',
                        description: 'Disable electronics briefly',
                        price: 120,
                        icon: Icons.flash_off,
                      ),
                      ShopItemCard(
                        id: 'golden_skin',
                        title: 'Golden Heist Skin',
                        description: 'Pure flex.',
                        price: 200,
                        icon: Icons.star,
                        highlight: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// 💎 DIAMOND BAR
  Widget _diamondBar(int diamonds) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.5),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.diamond, color: Colors.cyanAccent, size: 24),
          const SizedBox(width: 10),
          Text(
            diamonds.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color color) {
    return Container(
      width: 320,
      height: 320,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 140),
        ],
      ),
    );
  }
}

/// 🧩 SHOP ITEM CARD (SAFE TRANSACTION)
class ShopItemCard extends StatelessWidget {
  final String id;
  final String title;
  final String description;
  final int price;
  final IconData icon;
  final bool highlight;

  const ShopItemCard({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.icon,
    this.highlight = false,
  });

  Future<void> _buyItem(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final data = snap.data() ?? {};

        final currentDiamonds = data['diamonds'] ?? 0;

        if (currentDiamonds < price) {
          throw Exception('NOT_ENOUGH_DIAMONDS');
        }

        tx.set(
          ref,
          {
            'diamonds': currentDiamonds - price,
            'inventory': {
              id: true,
            },
          },
          SetOptions(merge: true),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title purchased!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough diamonds'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? Colors.amberAccent : Colors.white24,
          width: highlight ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: highlight
                ? Colors.amberAccent.withOpacity(0.4)
                : Colors.black54,
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 34),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.diamond,
                      color: Colors.cyanAccent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    price.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _buyItem(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('BUY'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
