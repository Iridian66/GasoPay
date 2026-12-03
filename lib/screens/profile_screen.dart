
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color bg = Color(0xFF050D0D);
  static const Color panel = Color(0xFF111B20);
  static const Color green = Color(0xFF70F34B);
  static const Color muted = Color(0xFFA8B5BD);
  static const Color border = Color(0xFF26343B);

  String _maskCurp(String curp) {
    if (curp.isEmpty) return 'No disponible';

    final lastFour = curp.length >= 4
        ? curp.substring(curp.length - 4).toUpperCase()
        : curp.toUpperCase();

    return '${'•' * (curp.length - lastFour.length)}$lastFour';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(
          child: Text(
            'Inicia sesión para consultar tu perfil.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: bg,
            body: Center(
              child: CircularProgressIndicator(color: green),
            ),
          );
        }

        final data = snapshot.data?.data() ?? {};

        final firstName = (data['firstName'] ?? '').toString();
        final paternalSurname =
            (data['paternalSurname'] ?? '').toString();
        final maternalSurname =
            (data['maternalSurname'] ?? '').toString();

        final fullName = (data['fullName'] ??
                '$firstName $paternalSurname $maternalSurname')
            .toString()
            .trim();

        final email = (data['email'] ?? user.email ?? 'No disponible')
            .toString();

        final curp = (data['curp'] ?? '').toString();

        final displayedName =
            fullName.isEmpty ? 'No disponible' : fullName;

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Mi perfil',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: panel,
                        border: Border.all(color: green, width: 2),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: muted,
                        size: 62,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      displayedName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Consulta tus datos de cuenta GASOPAY',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _sectionTitle('DATOS PERSONALES'),
              const SizedBox(height: 12),
              _infoCard([
                _InfoItem(
                  label: 'Nombre completo',
                  value: displayedName,
                ),
                const _InfoItem(
                  label: 'Número de cliente',
                  value: 'GP-000001',
                ),
                _InfoItem(
                  label: 'CURP',
                  value: _maskCurp(curp),
                ),
                _InfoItem(
                  label: 'Correo electrónico',
                  value: email,
                ),
              ]),
              const SizedBox(height: 26),
              _sectionTitle('DATOS FISCALES'),
              const SizedBox(height: 12),
              _infoCard([
                _InfoItem(
                  label: 'Nombre completo',
                  value: displayedName,
                ),
                const _InfoItem(
                  label: 'Régimen fiscal',
                  value: '••••••••••••',
                ),
                const _InfoItem(
                  label: 'Uso de comprobante',
                  value: '••••••••',
                ),
                const _InfoItem(
                  label: 'Domicilio fiscal',
                  value: '••••••••••••••',
                ),
              ]),
              const SizedBox(height: 16),
              const Text(
                'Información fiscal de demostración.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: green,
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
      ),
    );
  }

  Widget _infoCard(List<_InfoItem> items) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 4),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].label,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          items[i].value,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.lock_outline,
                    color: muted,
                    size: 16,
                  ),
                ],
              ),
            ),
            if (i != items.length - 1)
              const Divider(height: 1, color: border),
          ],
        ],
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;
}
