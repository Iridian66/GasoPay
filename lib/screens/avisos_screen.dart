
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AvisosScreen extends StatelessWidget {
  const AvisosScreen({super.key});

  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);

  String _formatMoney(num amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '\$$whole.${parts[1]}';
  }

  String _formatDate(dynamic value) {
    if (value is! Timestamp) return 'Fecha no disponible';

    final date = value.toDate().toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'p. m.' : 'a. m.';

    return '$day/$month/$year · $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          foregroundColor: Colors.white,
          title: const Text('Avisos'),
        ),
        body: const Center(
          child: Text(
            'Inicia sesión para consultar tus avisos.',
            style: TextStyle(color: muted),
          ),
        ),
      );
    }

    final movementsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('movements')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        title: const Text(
          'Avisos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: movementsRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'No pudimos cargar tus avisos.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mark_chat_unread_outlined,
                      color: green,
                      size: 65,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No tienes avisos todavía',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Aquí aparecerán los avisos de tus '
                      'recargas y pagos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Actividad de tu cuenta',
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ...docs.map((doc) {
                final data = doc.data();

                final type = (data['type'] ?? '').toString().toLowerCase();
                final isRecharge =
                    type == 'recharge' || type == 'recarga';

                final amount = (data['amount'] as num?) ?? 0;
                final description =
                    (data['description'] ?? '').toString();
                final paymentMethod =
                    (data['paymentMethod'] ?? '').toString();
                final date = _formatDate(data['createdAt']);

                final title = isRecharge
                    ? 'Aviso de recarga'
                    : 'Aviso de cargo';

                final signedAmount =
                    '${isRecharge ? '+' : '-'}${_formatMoney(amount)}';

                return Container(
                  margin: const EdgeInsets.only(bottom: 13),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: const Color(0xFF26343B),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.mark_chat_unread_outlined,
                          color: green,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              description.isNotEmpty
                                  ? description
                                  : (isRecharge
                                      ? 'Tu recarga fue registrada.'
                                      : 'Se registró un cargo en tu cuenta.'),
                              style: const TextStyle(
                                color: muted,
                                fontSize: 13,
                              ),
                            ),
                            if (paymentMethod.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                paymentMethod,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              date,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        signedAmount,
                        style: TextStyle(
                          color: isRecharge ? green : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
