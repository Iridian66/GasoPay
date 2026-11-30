import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Flujo de recarga de PRUEBA. No procesa dinero real.
class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});
  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);
  static const amounts = [100, 200, 500, 1000, 2000];
  static const initialTestFunds = 1000.0;
  static const mexicanGreen = Color(0xFF006847);

  int amount = 200;
  bool amountSelected = false;
  String? method;
  int step = 0; // 0 selección, 1 resumen, 2 referencia OXXO
  String? reference;
  bool busy = false;

  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  final phone = TextEditingController();

  User? get user => FirebaseAuth.instance.currentUser;
  DocumentReference<Map<String, dynamic>> get userDoc =>
      FirebaseFirestore.instance.collection('users').doc(user!.uid);
  CollectionReference<Map<String, dynamic>> get rechargeDocs =>
      userDoc.collection('recharges');
  CollectionReference<Map<String, dynamic>> get movementDocs =>
      userDoc.collection('movements');

  @override
  void dispose() {
    number.dispose(); expiry.dispose(); cvv.dispose(); phone.dispose();
    super.dispose();
  }

  String money(num n) {
    final p = n.toStringAsFixed(2).split('.');
    final whole = p[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '\$$whole.${p[1]}';
  }

  String newReference() =>
      List.generate(14, (_) => Random().nextInt(10)).join();

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(child: Text('Inicia sesión para recargar.',
          style: TextStyle(color: Colors.white))),
      );
    }
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Recargar saldo',
          style: TextStyle(fontWeight: FontWeight.w700)),
        actions: step == 2
            ? [
                TextButton(
                  onPressed: busy ? null : () => simulateRecharge('establishment'),
                  child: const Text(
                    'SIMULAR COMPRA',
                    style: TextStyle(color: green, fontWeight: FontWeight.w800),
                  ),
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: step == 0 ? selection()
              : step == 1 ? summary() : oxxoReference(),
        ),
      ),
    );
  }

  Widget selection() => ListView(
    key: const ValueKey('select'),
    padding: const EdgeInsets.all(20),
    children: [
      const Text('¿Cuánto deseas recargar?',
        style: TextStyle(color: Colors.white, fontSize: 23,
          fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      const Text('Desliza para ver todas las cantidades.',
        style: TextStyle(color: muted)),
      const SizedBox(height: 18),
      SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: amounts.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final v = amounts[i];
            final selected = amountSelected && amount == v;
            return GestureDetector(
              onTap: () => setState(() { amount = v; amountSelected = true; }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 125,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF173C2D) : panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? green : const Color(0xFF29383E),
                    width: selected ? 2 : 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected ? green : muted),
                    Align(alignment: Alignment.centerLeft,
                      child: Text(money(v), style: const TextStyle(
                        color: Colors.white, fontSize: 21,
                        fontWeight: FontWeight.w800))),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 30),
      const Text('Método de pago', style: TextStyle(color: Colors.white,
        fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      methodTile('establishment', 'Establecimiento',
        'Referencia de pago para OXXO', Icons.storefront_outlined),
      const SizedBox(height: 10),
      methodTile('card', 'Crédito / Débito',
        'Tarjeta ficticia con saldo de prueba', Icons.credit_card_outlined),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(color: panel.withOpacity(.55),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFF29383E))),
        child: const Row(children: [
          Icon(Icons.qr_code_2, color: muted),
          SizedBox(width: 13),
          Expanded(child: Text('CoDi · Próximamente',
            style: TextStyle(color: muted, fontWeight: FontWeight.w600))),
          Text('PRÓXIMAMENTE', style: TextStyle(color: muted, fontSize: 9)),
        ]),
      ),
      const SizedBox(height: 25),
      primaryButton(
        'PROCEDER AL PAGO',
        (!amountSelected || method == null)
            ? null
            : () => setState(() => step = 1),
      ),
    ],
  );

  Widget methodTile(String id, String title, String subtitle, IconData icon) {
    final selected = method == id;
    return GestureDetector(
      onTap: () => setState(() => method = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF14291F) : panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: selected ? green :
            const Color(0xFF29383E), width: selected ? 1.6 : 1),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? green : Colors.white, size: 28),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
            ])),
          Icon(selected ? Icons.radio_button_checked :
            Icons.radio_button_off, color: selected ? green : muted),
        ]),
      ),
    );
  }

  Widget summary() => ListView(
    key: const ValueKey('summary'),
    padding: const EdgeInsets.all(20),
    children: [
      backButton(() => setState(() => step = 0)),
      const SizedBox(height: 16),
      const Text('Resumen de compra', style: TextStyle(color: Colors.white,
        fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: panel,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF29383E))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('MÉTODO DE PAGO', style: TextStyle(color: muted,
            fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            Icon(method == 'card' ? Icons.credit_card : Icons.storefront,
              color: green, size: 29),
            const SizedBox(width: 12),
            Text(method == 'card' ? 'Crédito / Débito' : 'Establecimiento · OXXO',
              style: const TextStyle(color: Colors.white,
                fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 22),
          const Divider(color: Color(0xFF344148)),
          const SizedBox(height: 14),
          const Text('COMPRA EN GASOPAY', style: TextStyle(color: muted,
            fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
          const SizedBox(height: 9),
          Text('Recarga de ${money(amount)}',
            style: const TextStyle(color: Colors.white, fontSize: 17)),
          const SizedBox(height: 8),
          Text('${money(amount)} MXN', style: const TextStyle(
            color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 22),
          const Divider(color: Color(0xFF344148)),
          summaryLine('Subtotal', money(amount)),
          const Divider(color: Color(0xFF344148)),
          summaryLine('Total', '${money(amount)} MXN', total: true),
        ]),
      ),
      const SizedBox(height: 24),
      primaryButton(method == 'card' ? 'CONTINUAR AL PAGO' :
        'GENERAR REFERENCIA', () async {
          if (method == 'card') {
            await cardDialog();
          } else {
            setState(() { reference ??= newReference(); step = 2; });
          }
        }),
      const SizedBox(height: 12),
      const Text('Simulación académica. No se realizará ningún cargo real.',
        textAlign: TextAlign.center,
        style: TextStyle(color: muted, fontSize: 11)),
    ],
  );

  Widget oxxoReference() => ListView(
    key: const ValueKey('oxxo'),
    padding: const EdgeInsets.all(20),
    children: [
      backButton(() => setState(() => step = 1)),
      const SizedBox(height: 15),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: panel,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF29383E))),
        child: Column(children: [
          Container(width: 72, height: 72,
            decoration: BoxDecoration(color: const Color(0xFFD9232E),
              borderRadius: BorderRadius.circular(17)),
            child: const Icon(Icons.store, color: Colors.white, size: 40)),
          const SizedBox(height: 12),
          const Text('Pago en establecimiento', style: TextStyle(
            color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('OXXO · SIMULACIÓN', style: TextStyle(
            color: muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 22),
          const Text('IMPORTE A PAGAR', style: TextStyle(
            color: muted, fontSize: 11, letterSpacing: 1)),
          const SizedBox(height: 5),
          Text('${money(amount)} MXN', style: const TextStyle(
            color: green, fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          const Text('REFERENCIA DE PRUEBA', style: TextStyle(
            color: muted, fontSize: 11, letterSpacing: 1)),
          const SizedBox(height: 7),
          SelectableText(reference ?? '', style: const TextStyle(
            color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800,
            letterSpacing: 2)),
          const SizedBox(height: 20),
          fakeBarcode(reference ?? ''),
          const SizedBox(height: 8),
          const Text('CÓDIGO NO VÁLIDO PARA PAGOS REALES',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 9)),
          const SizedBox(height: 20),
          Container(width: double.infinity, padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF332B18),
              borderRadius: BorderRadius.circular(12)),
            child: const Text('Estado: pendiente de pago de prueba. '
              'Pulsa «Simular compra» para acreditar el saldo.',
              style: TextStyle(color: Color(0xFFE9D59B), fontSize: 12))),
        ]),
      ),
      const SizedBox(height: 18),
      const SizedBox(height: 8),
      const Text('Usa «SIMULAR COMPRA» en la parte superior para acreditar '
        'el saldo de prueba. La referencia y las barras son ficticias.',
        textAlign: TextAlign.center,
        style: TextStyle(color: muted, fontSize: 11)),
    ],
  );

  Widget fakeBarcode(String value) {
    return Container(
      height: 76,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      color: Colors.white,
      child: CustomPaint(
        painter: _BarcodePainter(value),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget summaryLine(String label, String value, {bool total = false}) =>
    Padding(padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: total ? Colors.white : muted,
          fontSize: total ? 17 : 14, fontWeight: total
            ? FontWeight.w800 : FontWeight.normal)),
        Text(value, style: TextStyle(color: total ? green : Colors.white,
          fontSize: total ? 19 : 15, fontWeight: FontWeight.w800)),
      ]));

  Widget backButton(VoidCallback onTap) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(onPressed: onTap,
      icon: const Icon(Icons.arrow_back, color: green),
      label: const Text('Regresar', style: TextStyle(color: green))));

  Widget primaryButton(String label, VoidCallback? onTap) => SizedBox(
    width: double.infinity, height: 54,
    child: ElevatedButton(
      onPressed: busy ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: green, foregroundColor: const Color(0xFF07110B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0),
      child: Text(label, style: const TextStyle(
        fontWeight: FontWeight.w900, letterSpacing: .5))));

  Future<void> cardDialog() async {
    number.text = '4242 4242 4242 4242';
    expiry.text = '12/30';
    cvv.text = '123';
    phone.text = '9991234567';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFFF4F5F6),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 25),
        child: StatefulBuilder(builder: (context, setDialogState) =>
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Expanded(child: Text('GASOPAY · PAGO DE PRUEBA',
                    style: TextStyle(color: Color(0xFF173C55),
                      fontWeight: FontWeight.w900))),
                  IconButton(onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close, color: Color(0xFF173C55))),
                ]),
                const Text('Tarjeta ficticia', style: TextStyle(
                  color: Color(0xFF172D3D), fontSize: 20,
                  fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                const Text('No introduzcas datos bancarios reales.',
                  style: TextStyle(color: Color(0xFF637381), fontSize: 12)),
                const SizedBox(height: 15),
                demoField(number, 'Número de tarjeta', '4242 4242 4242 4242'),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: demoField(expiry, 'Vencimiento', '12/30')),
                  const SizedBox(width: 10),
                  Expanded(child: demoField(cvv, 'CVV', '123', obscure: true)),
                ]),
                const SizedBox(height: 12),
                demoField(phone, 'Teléfono', '10 dígitos'),
                const SizedBox(height: 14),
                Container(width: double.infinity, padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFE2F3E7),
                    borderRadius: BorderRadius.circular(12)),
                  child: const Text('Tarjeta de prueba con saldo inicial de '
                    '\$1,000.00 MXN. Las compras descontarán de ese saldo.',
                    style: TextStyle(color: Color(0xFF245B39), fontSize: 12))),
                const SizedBox(height: 18),
                SizedBox(width: double.infinity, height: 50,
                  child: ElevatedButton(
                    onPressed: busy ? null : () {
                      if (number.text.replaceAll(' ', '') != '4242424242424242' ||
                          expiry.text != '12/30' || cvv.text != '123' ||
                          phone.text.replaceAll(RegExp(r'\D'), '').length != 10) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(
                            'Usa los datos ficticios indicados.')));
                        return;
                      }
                      Navigator.pop(dialogContext);
                      simulateRecharge('card');
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: mexicanGreen,
                      foregroundColor: Colors.white),
                    child: const Text('SIMULAR COMPRA',
                      style: TextStyle(fontWeight: FontWeight.bold)))),
              ]))),
    ));
  }

  Widget demoField(TextEditingController controller, String label, String hint,
      {bool obscure = false}) => TextField(
    controller: controller, obscureText: obscure,
    keyboardType: TextInputType.number,
    style: const TextStyle(color: Color(0xFF172D3D)),
    decoration: InputDecoration(labelText: label, hintText: hint,
      filled: true, fillColor: const Color(0xFFE9ECEF),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none)));

  Future<void> simulateRecharge(String paymentMethod) async {
    if (user == null) return;
    setState(() => busy = true);
    final recharge = rechargeDocs.doc();
    final movement = movementDocs.doc();
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(userDoc);
        if (!snap.exists) throw Exception('No existe users/${user!.uid}.');
        final data = snap.data() ?? {};
        final wallet = data['wallet'] is Map
          ? Map<String, dynamic>.from(data['wallet']) : <String, dynamic>{};
        final currentBalance = (wallet['balance'] as num?) ?? 0;
        double testFunds = initialTestFunds;

        if (paymentMethod == 'card') {
          final testCard = data['testPaymentCard'] is Map
            ? Map<String, dynamic>.from(data['testPaymentCard'])
            : <String, dynamic>{};
          testFunds = (testCard['balance'] as num?)?.toDouble()
            ?? initialTestFunds;
          if (testFunds < amount) throw Exception(
            'INSUFFICIENT_TEST_FUNDS:${testFunds.toStringAsFixed(2)}');
        }

        tx.update(userDoc, {
          'wallet.balance': currentBalance + amount,
          if (paymentMethod == 'card') 'testPaymentCard.balance': testFunds - amount,
          if (paymentMethod == 'card') 'testPaymentCard.last4': '4242',
          if (paymentMethod == 'card')
            'testPaymentCard.updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(recharge, {
          'amount': amount,
          'method': paymentMethod,
          'status': 'completed',
          'reference': paymentMethod == 'establishment'
            ? (reference ?? newReference()) : 'CARD-DEMO-${recharge.id.substring(0, 8)}',
          'createdAt': FieldValue.serverTimestamp(),
          'simulation': true,
        });
        tx.set(movement, {
          'type': 'recharge',
          'amount': amount,
          'description': 'Recarga de saldo',
          'paymentMethod': paymentMethod == 'card'
            ? 'Crédito / Débito (prueba)' : 'OXXO (simulación)',
          'createdAt': FieldValue.serverTimestamp(),
          'rechargeId': recharge.id,
          'simulation': true,
        });
      });

      if (!mounted) return;
      setState(() { busy = false; step = 0; reference = null; });
      if (paymentMethod == 'card') {
        await showDialog<void>(context: context, builder: (ctx) =>
          AlertDialog(
            backgroundColor: const Color(0xFF172126),
            icon: const Icon(Icons.check_circle, color: green, size: 50),
            title: const Text('¡Recarga exitosa!',
              style: TextStyle(color: Colors.white)),
            content: Text('Se agregaron ${money(amount)} a tu saldo.',
              style: const TextStyle(color: muted)),
            actions: [TextButton(onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(this.context);
            }, child: const Text('ACEPTAR', style: TextStyle(color: green)))],
          ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Compra simulada. Saldo acreditado.'),
          backgroundColor: Color(0xFF006847)));
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      final message = e.toString().contains('INSUFFICIENT_TEST_FUNDS')
        ? 'Fondos insuficientes en la tarjeta de prueba. No se pudo ejecutar el cobro.'
        : 'No se pudo completar la simulación: $e';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message), backgroundColor: const Color(0xFF8E2929),
        duration: const Duration(seconds: 5)));
    }
  }
}


class _BarcodePainter extends CustomPainter {
  _BarcodePainter(this.value);

  final String value;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF111111);
    final digits = value.isEmpty ? '00000000000000' : value;
    final widths = <double>[];

    // Three guard bars at each end, plus deterministic bars from the reference.
    widths.addAll([2.2, 1.2, 2.2, 1.2]);
    for (final digit in digits.split('')) {
      final n = int.tryParse(digit) ?? 0;
      widths.addAll([
        1.2 + (n % 3) * 0.55,
        1.1,
        1.5 + ((n + 1) % 4) * 0.45,
        1.1,
      ]);
    }
    widths.addAll([2.2, 1.2, 2.2, 1.2]);

    final total = widths.fold<double>(0, (sum, width) => sum + width);
    final scale = size.width / total;
    var x = 0.0;
    for (var i = 0; i < widths.length; i++) {
      final barWidth = widths[i] * scale;
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(x, 0, barWidth, size.height),
          paint,
        );
      }
      x += barWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.value != value;
}
