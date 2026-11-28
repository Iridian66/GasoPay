import 'package:flutter/material.dart';

/// Historial completo independiente de la pestaña Saldo.
class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF050D0D),
    appBar: AppBar(backgroundColor: const Color(0xFF050D0D),
      foregroundColor: Colors.white, title: const Text('Todos los movimientos')),
    body: const Center(child: Text(
      'Aquí mostraremos el historial completo de recargas y pagos.',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFFA8B5BD), fontSize: 16))),
  );
}
