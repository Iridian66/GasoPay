import 'dart:ui' show FontFeature;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Historial completo de movimientos de GASOPAY.
/// Lee users/{uid}/movements y abre el detalle de cada operación.
class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  static const Color _background = Color(0xFF050D0D);
  static const Color _panel = Color(0xFF111B20);
  static const Color _muted = Color(0xFFA8B5BD);
  static const Color _green = Color(0xFF70F34B);
  static const Color _negative = Color(0xFFFF7777);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: _background,
        body: Center(
          child: Text(
            'Inicia sesión para consultar tus movimientos.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final movementsQuery = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('movements')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Últimos movimientos',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: movementsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se pudieron cargar tus movimientos. Inténtalo nuevamente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _green),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              _UnknownOperationNotice(),
              const SizedBox(height: 22),
              if (docs.isEmpty)
                _emptyState()
              else
                ..._buildGroupedMovements(context, docs),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildGroupedMovements(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final groups = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};

    for (final doc in docs) {
      final data = doc.data();
      final timestamp = data['createdAt'];
      final date = timestamp is Timestamp ? timestamp.toDate() : null;
      final key = date == null ? 'Fecha no disponible' : _dateLabel(date);
      groups.putIfAbsent(key, () => []).add(doc);
    }

    final widgets = <Widget>[];
    for (final entry in groups.entries) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 5),
          child: Text(
            entry.key,
            style: const TextStyle(
              color: _muted,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );

      for (final doc in entry.value) {
        widgets.add(_movementTile(context, doc));
        widgets.add(const Divider(color: Color(0xFF26363B), height: 22));
      }
    }
    return widgets;
  }

  Widget _movementTile(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final type = (data['type'] ?? '').toString().toLowerCase();
    final rawAmount = data['amount'];
    final amount = rawAmount is num ? rawAmount.toDouble() : 0.0;
    final isPayment = type == 'payment' || amount < 0;
    final displayAmount = amount.abs();
    final description = (data['description'] ??
            (isPayment ? 'Pago en gasolinera' : 'Recarga de saldo'))
        .toString();
    final timestamp = data['createdAt'];
    final date = timestamp is Timestamp ? timestamp.toDate() : null;
    final time = date == null ? '' : _timeLabel(date);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovementDetailScreen(
              movementId: doc.id,
              movement: data,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isPayment ? Icons.local_gas_station : Icons.account_balance_wallet_outlined,
                color: _muted,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  if (time.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '${isPayment ? '-' : '+'}${_money(displayAmount)}',
              style: TextStyle(
                color: isPayment ? _negative : _green,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.chevron_right, color: _muted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 65),
      child: Column(
        children: const [
          Icon(Icons.receipt_long_outlined, color: _muted, size: 45),
          SizedBox(height: 14),
          Text(
            'Sin movimientos todavía',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Cuando realices una recarga o un pago, aparecerá aquí.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  static String _dateLabel(DateTime date) {
    const months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _timeLabel(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String _money(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '\$$whole.${parts[1]}';
  }
}

class _UnknownOperationNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151D21),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF303A3F)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(
            Icons.help_outline,
            color: Color(0xFFA8B5BD),
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              '¿Desconoces alguna operación? Puedes seleccionarla y reportarla '
              'desde el detalle del movimiento. Tienes hasta 90 días desde '
              'la fecha de compra para hacerlo.',
              style: TextStyle(
                color: Color(0xFFA8B5BD),
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Detalle inicial de un movimiento. Por ahora muestra fecha, hora,
/// importe y descripción. El aviso de reporte permanece solo en el historial.
class MovementDetailScreen extends StatelessWidget {
  const MovementDetailScreen({
    super.key,
    required this.movementId,
    required this.movement,
  });

  final String movementId;
  final Map<String, dynamic> movement;

  static const Color _background = Color(0xFF050D0D);
  static const Color _muted = Color(0xFFA8B5BD);
  static const Color _green = Color(0xFF70F34B);
  static const Color _negative = Color(0xFFFF7777);

  @override
  Widget build(BuildContext context) {
    final type = (movement['type'] ?? '').toString().toLowerCase();
    final rawAmount = movement['amount'];
    final amount = rawAmount is num ? rawAmount.toDouble() : 0.0;
    final isPayment = type == 'payment' || amount < 0;
    final timestamp = movement['createdAt'];
    final date = timestamp is Timestamp ? timestamp.toDate() : null;
    final description = (movement['description'] ??
            (isPayment ? 'Pago en gasolinera' : 'Recarga de saldo'))
        .toString();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detalle del movimiento',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 28),
            Text(
              date == null ? 'Fecha no disponible' : _fullDateLabel(date),
              style: const TextStyle(
                color: _muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (date != null) ...[
              const SizedBox(height: 6),
              Text(
                '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
            const SizedBox(height: 28),
            Text(
              '${isPayment ? '-' : '+'}${_money(amount.abs())}',
              style: TextStyle(
                color: isPayment ? _negative : _green,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fullDateLabel(DateTime date) {
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${date.day} de ${months[date.month - 1]} ${date.year}';
  }

  static String _money(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '\$$whole.${parts[1]}';
  }
}
