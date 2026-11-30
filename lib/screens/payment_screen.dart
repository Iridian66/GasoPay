import 'package:flutter/material.dart';
import 'payment_confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: .92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentScreen.bg,
      appBar: AppBar(
        backgroundColor: PaymentScreen.bg,
        foregroundColor: Colors.white,
        title: const Text('Pagar'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text('Acerca tu celular a la terminal',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 23,
                  fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text(
                'Coloca la parte posterior de tu teléfono cerca del lector '
                'contactless y espera la confirmación.',
                textAlign: TextAlign.center,
                style: TextStyle(color: PaymentScreen.muted, height: 1.5),
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Transform.scale(
                  scale: _pulse.value, child: child),
                child: Container(
                  width: 230, height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PaymentScreen.panel,
                    border: Border.all(color: PaymentScreen.green, width: 2),
                    boxShadow: [BoxShadow(
                      color: PaymentScreen.green.withOpacity(.15),
                      blurRadius: 35, spreadRadius: 8)],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.contactless, color: PaymentScreen.green,
                        size: 76),
                      SizedBox(height: 12),
                      Icon(Icons.smartphone, color: Colors.white, size: 58),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PaymentScreen.panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF26343B)),
                ),
                child: const Text(
                  'Simulación académica: no se realiza una lectura NFC real.',
                  style: TextStyle(color: PaymentScreen.muted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) =>
                      const PaymentConfirmationScreen())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PaymentScreen.green,
                    foregroundColor: const Color(0xFF07110B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Simular que acerqué mi celular',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
