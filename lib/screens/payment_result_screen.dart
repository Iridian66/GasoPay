import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PaymentResultScreen extends StatelessWidget {
  const PaymentResultScreen({super.key, required this.payment});

  final Map<String, dynamic> payment;

  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label,
        style: const TextStyle(color: muted, fontSize: 12))),
      const SizedBox(width: 10),
      Flexible(child: Text(value, textAlign: TextAlign.right,
        style: const TextStyle(color: Colors.white, fontSize: 12,
          fontWeight: FontWeight.w600))),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final id = payment['movementId']?.toString() ?? 'SIMULACION';
    final amount = (payment['amount'] as num? ?? 100).toDouble();
    final liters = (payment['liters'] as num? ?? 0).toDouble();
    final now = DateTime.now();
    final date = '${now.day.toString().padLeft(2, '0')}/'
      '${now.month.toString().padLeft(2, '0')}/${now.year}';
    final time = '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: bg, foregroundColor: Colors.white,
        automaticallyImplyLeading: false, title: const Text('Comprobante')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF26343B))),
            child: Column(children: [
              const Text('GASOPAY',
                style: TextStyle(color: green, fontSize: 27,
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              const Text('COMPROBANTE DE PAGO',
                style: TextStyle(color: Colors.white,
                  fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 18),
              const Icon(Icons.check_circle, color: green, size: 54),
              const SizedBox(height: 8),
              const Text('PAGO SIMULADO ACEPTADO',
                style: TextStyle(color: green, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              Text(r'$' + amount.toStringAsFixed(2),
                style: const TextStyle(color: Colors.white, fontSize: 36,
                  fontWeight: FontWeight.w900)),
              const Text('GASOPAY DIGITAL',
                style: TextStyle(color: muted, fontSize: 12)),
              const Divider(height: 30, color: Color(0xFF34434A)),
              _row('Gasolinera', 'SAC XIB CHAAC, S.A. DE C.V.'),
              _row('Ubicación', 'Carretera estatal Homún–Cuzamá'),
              _row('Fecha', date),
              _row('Hora', time),
              _row('Bomba', '2'),
              _row('Empleado', '2345 – Rodrigo Gaxiola'),
              _row('Combustible', 'Magna'),
              _row('Litros aproximados', '${liters.toStringAsFixed(3)} L'),
              _row('Precio por litro', r'$23.59'),
              _row('Folio de operación', id),
              const Divider(height: 30, color: Color(0xFF34434A)),
              const Text('Código QR de la simulación',
                style: TextStyle(color: Colors.white,
                  fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: QrImageView(
                  data: 'GASOPAY-SIMULACION-$id',
                  version: QrVersions.auto,
                  size: 150,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              const Text('Comprobante de simulación académica. '
                'No tiene validez fiscal ni bancaria.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
              const SizedBox(height: 12),
              const Text('¡GRACIAS POR TU PREFERENCIA!',
                style: TextStyle(color: green, fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(height: 18),
          SizedBox(height: 52, child: ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil(
              (route) => route.isFirst),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: const Color(0xFF07110B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15))),
            child: const Text('Volver al inicio',
              style: TextStyle(fontWeight: FontWeight.w800)),
          )),
        ],
      )),
    );
  }
}
