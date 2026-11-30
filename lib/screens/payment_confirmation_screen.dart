import 'package:flutter/material.dart';
import '../services/payment_service.dart';
import 'payment_result_screen.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  const PaymentConfirmationScreen({super.key});

  @override
  State<PaymentConfirmationScreen> createState() =>
      _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState
    extends State<PaymentConfirmationScreen> {
  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);

  final _pinController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (_loading) return;
    final pin = _pinController.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pin))  {
      _message('Ingresa tu NIP de cuatro dígitos.');
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await PaymentService.makePayment(pin: pin);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => PaymentResultScreen(payment: result)));
    } catch (e) {
      if (!mounted) return;
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)));
  }

  Widget _detail(String label, String value, {bool strong = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(child: Text(label,
            style: const TextStyle(color: muted, fontSize: 13))),
          const SizedBox(width: 10),
          Flexible(child: Text(value, textAlign: TextAlign.right,
            style: TextStyle(color: strong ? green : Colors.white,
              fontSize: 13, fontWeight: FontWeight.w700))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    const amount = PaymentService.paymentAmount;
    const price = PaymentService.pricePerLiter;
    final liters = amount / price;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: bg, foregroundColor: Colors.white,
        title: const Text('Confirmar pago')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF26343B))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SOLICITUD DE COBRO',
                  style: TextStyle(color: muted, letterSpacing: 1.1,
                    fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                const Text(r'$100.00',
                  style: TextStyle(color: Colors.white, fontSize: 36,
                    fontWeight: FontWeight.w900)),
                const Text('GASOPAY DIGITAL · SIMULACIÓN',
                  style: TextStyle(color: green, fontSize: 12)),
                const Divider(height: 28, color: Color(0xFF34434A)),
                _detail('Gasolinera', 'SAC XIB CHAAC, S.A. DE C.V.'),
                _detail('Ubicación', 'Carretera estatal Homún–Cuzamá'),
                _detail('Bomba', '2'),
                _detail('Empleado', '2345 – Rodrigo Gaxiola'),
                _detail('Combustible', 'Magna'),
                _detail('Precio por litro', r'$23.59'),
                _detail('Litros aproximados', '${liters.toStringAsFixed(3)} L'),
                const Divider(height: 28, color: Color(0xFF34434A)),
                _detail('Total a pagar', r'$100.00', strong: true),
              ]),
          ),
          const SizedBox(height: 22),
          const Text('Autoriza tu pago',
            style: TextStyle(color: Colors.white, fontSize: 20,
              fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Ingresa tu NIP de cuatro dígitos para autorizar este '
            'cobro simulado.',
            style: TextStyle(color: muted, height: 1.4)),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: _obscure,
            maxLength: 4,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 24,
              letterSpacing: 12),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••',
              filled: true, fillColor: panel,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                  color: muted)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF34434A))),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: green, width: 1.5)),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(height: 54, child: ElevatedButton(
            onPressed: _loading ? null : _pay,
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: const Color(0xFF07110B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
            child: _loading
              ? const SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text(r'Autorizar pago de $100.00',
                  style: TextStyle(fontWeight: FontWeight.w800)),
          )),
          const SizedBox(height: 12),
          const Text('No se realiza ningún cobro bancario ni se utiliza '
            'una terminal real.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 11)),
        ],
      )),
    );
  }
}
