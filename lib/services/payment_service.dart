import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentService {
  PaymentService._();

  static const double paymentAmount = 100.00;
  static const double pricePerLiter = 23.59;

  static Future<Map<String, dynamic>> makePayment({
    required String pin,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Debes iniciar sesión.');

    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw Exception('El NIP debe contener exactamente 4 dígitos.');
    }

    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(user.uid);
    final movementRef = userRef.collection('movements').doc();

    return db.runTransaction<Map<String, dynamic>>((tx) async {
      final snap = await tx.get(userRef);
      if (!snap.exists) throw Exception('No se encontró tu cuenta.');

      final data = snap.data() ?? <String, dynamic>{};
      final securityValue = data['security'];
      final security = securityValue is Map
          ? Map<String, dynamic>.from(securityValue)
          : <String, dynamic>{};

      if (security['pinConfigured'] != true ||
          security['pin']?.toString() != pin) {
        throw Exception('NIP incorrecto o no configurado.');
      }

      final walletValue = data['wallet'];
      final wallet = walletValue is Map
          ? Map<String, dynamic>.from(walletValue)
          : <String, dynamic>{};
      final balance = (wallet['balance'] as num?) ??
          (data['balance'] as num?) ?? 0;

      if (balance < paymentAmount) {
        throw Exception('Saldo insuficiente para realizar el pago.');
      }

      final newBalance = balance - paymentAmount;
      tx.update(userRef, {'wallet.balance': newBalance});
      tx.set(movementRef, {
        'type': 'payment',
        'amount': paymentAmount,
        'description': 'Pago en gasolinera',
        'paymentMethod': 'GASOPAY Digital',
        'createdAt': FieldValue.serverTimestamp(),
        'simulation': true,
      });

      return {
        'success': true,
        'movementId': movementRef.id,
        'amount': paymentAmount,
        'newBalance': newBalance,
        'pricePerLiter': pricePerLiter,
        'liters': paymentAmount / pricePerLiter,
      };
    });
  }
}
