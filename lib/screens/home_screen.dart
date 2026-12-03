import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'recharge_screen.dart';
import 'movements_screen.dart';
import 'payment_screen.dart';
import 'avisos_screen.dart';
import 'ayuda_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const bg = Color(0xFF050D0D);
  static const panel = Color(0xFF111B20);
  static const green = Color(0xFF70F34B);
  static const muted = Color(0xFFA8B5BD);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const _HomeBody(balance: 0, movements: [], loading: false,
          error: 'Inicia sesión para consultar tu cuenta.');
    }

    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final movementsRef = userRef.collection('movements')
        .orderBy('createdAt', descending: true).limit(5);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userRef.snapshots(),
      builder: (context, userSnap) {
        final data = userSnap.data?.data() ?? {};
        final wallet = data['wallet'] is Map
            ? Map<String, dynamic>.from(data['wallet'])
            : <String, dynamic>{};
        final balance = (wallet['balance'] as num?) ?? (data['balance'] as num?) ?? 0;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: movementsRef.snapshots(),
          builder: (context, moveSnap) {
            final movements = (moveSnap.data?.docs ?? [])
                .map((d) => _Movement.fromMap(d.id, d.data())).toList();
            return _HomeBody(
              balance: balance,
              movements: movements,
              loading: userSnap.connectionState == ConnectionState.waiting ||
                  moveSnap.connectionState == ConnectionState.waiting,
              error: userSnap.hasError || moveSnap.hasError
                  ? 'No pudimos cargar tus datos. Intenta nuevamente.' : null,
            );
          },
        );
      },
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.balance, required this.movements,
    required this.loading, this.error});
  final num balance;
  final List<_Movement> movements;
  final bool loading;
  final String? error;

  String _format(num n) {
    final p = n.toStringAsFixed(2).split('.');
    final whole = p[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',');
    return '\$$whole.${p[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(children: [
                  IconButton(
                    onPressed: () => _showSideMenu(context),
                    icon: const Icon(Icons.menu, color: Colors.white, size: 30)),
                  const SizedBox(width: 10),
                  RichText(text: const TextSpan(
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
                    children: [
                      TextSpan(text: 'GASO', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'PAY', style: TextStyle(color: HomeScreen.green)),
                    ],
                  )),
                ]),
                const SizedBox(height: 28),
                const Text('Tu tarjeta digital', style: TextStyle(
                  color: Colors.white, fontSize: 25, fontWeight: FontWeight.w700)),
                const SizedBox(height: 20),
                _wallet(context, _format(balance)),
                const SizedBox(height: 34),
                const Text('Últimos movimientos', style: TextStyle(
                  color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
                const SizedBox(height: 15),
                if (error != null)
                  _empty(Icons.cloud_off_outlined, 'No se pudieron cargar los datos', error!)
                else if (loading && movements.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: HomeScreen.green)))
                else if (movements.isEmpty)
                  _empty(Icons.local_gas_station_outlined,
                    'Sin movimientos todavía',
                    'Tus recargas y pagos aparecerán aquí.')
                else ...[
                  ...movements.take(5).map(_movementTile),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MovementsScreen())),
                      child: const Text('Ver todos',
                        style: TextStyle(color: HomeScreen.green,
                          fontWeight: FontWeight.w700)),
                    )),
                ],
              ],
            ),
          ),
          _bottomNav(context),
        ]),
      ),
    );
  }

  

  void _showSideMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar menú',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final width = MediaQuery.of(dialogContext).size.width * 0.82;

        return Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: HomeScreen.panel,
            child: SizedBox(
              width: width,
              height: double.infinity,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 25, 15, 22),
                      child: Row(
                        children: [
                          const Icon(Icons.local_gas_station,
                              color: HomeScreen.green, size: 32),
                          const SizedBox(width: 10),
                          const Text('GASOPAY',
                              style: TextStyle(color: Colors.white,
                                  fontSize: 23, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close,
                                color: HomeScreen.muted),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFF26343B)),
                    ListTile(
                      leading: const Icon(Icons.person_outline,
                          color: HomeScreen.green),
                      title: const Text('Mi perfil',
                          style: TextStyle(color: Colors.white)),
                      trailing: const Icon(Icons.chevron_right,
                          color: HomeScreen.muted),
                          onTap: () {
  Navigator.pop(dialogContext);

  Future.delayed(const Duration(milliseconds: 300), () {
    if (!context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  });
},
                      
                    ),
                    const Spacer(),
                    const Divider(color: Color(0xFF26343B)),
                    ListTile(
                      leading: const Icon(Icons.logout,
                          color: Color(0xFFFF6B6B)),
                      title: const Text('Cerrar sesión',
                          style: TextStyle(color: Color(0xFFFF6B6B),
                              fontWeight: FontWeight.w600)),
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: dialogContext,
                          builder: (confirmContext) => AlertDialog(
                            backgroundColor: HomeScreen.panel,
                            title: const Text('Cerrar sesión',
                                style: TextStyle(color: Colors.white)),
                            content: const Text(
                                '¿Estás seguro de que deseas cerrar sesión?',
                                style: TextStyle(color: HomeScreen.muted)),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(confirmContext, false),
                                child: const Text('Cancelar',
                                    style: TextStyle(
                                        color: HomeScreen.muted)),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(confirmContext, true),
                                child: const Text('Cerrar sesión',
                                    style: TextStyle(
                                        color: Color(0xFFFF6B6B))),
                              ),
                            ],
                          ),
                        );

                        if (confirm != true) return;

                        await FirebaseAuth.instance.signOut();
                        if (!context.mounted) return;

                        Navigator.of(dialogContext).pop();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }

  Widget _wallet(BuildContext context, String balance) {
    return SizedBox(height: 315, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 18, right: 18, top: 0, height: 178,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF00A85A), Color(0xFF006847), Color(0xFF004B39)]),
            border: Border.all(color: const Color(0xFF13D98A), width: 1.3),
            boxShadow: [BoxShadow(color: Color(0x3300C878),
              blurRadius: 20, spreadRadius: 1)],
          ),
          child: Stack(children: [
            Positioned(left: 24, top: 55, child: Container(
              width: 43, height: 34,
              decoration: BoxDecoration(color: const Color(0xFFE5BD58),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFFFFD978))),
              child: const Icon(Icons.memory, color: Color(0xFF80621F), size: 24))),
            const Positioned(right: 23, top: 27,
              child: Icon(Icons.contactless, color: Colors.white, size: 37)),
          ]),
        )),
      Positioned(left: 0, right: 0, top: 137, bottom: 0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(25, 30, 24, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF172126), Color(0xFF080F12)]),
            border: Border.all(color: const Color(0xFF26343B), width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black45,
              blurRadius: 22, offset: Offset(0, 12)),
              BoxShadow(color: Color(0x2200D477), blurRadius: 20)],
          ),
          child: Row(children: [
            Expanded(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo disponible', style: TextStyle(
                  color: HomeScreen.muted, fontSize: 17)),
                const SizedBox(height: 5),
                Text(balance, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 39,
                    fontWeight: FontWeight.w800, letterSpacing: -1.2)),
                const SizedBox(height: 2),
                const Text('MXN', style: TextStyle(
                  color: HomeScreen.muted, fontSize: 17)),
              ],
            )),
            const SizedBox(width: 8),
            Material(color: HomeScreen.green, shape: const CircleBorder(),
              child: InkWell(customBorder: const CircleBorder(),
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RechargeScreen())),
                child: const SizedBox(width: 76, height: 76,
                  child: Icon(Icons.add, color: Color(0xFF07110B), size: 43)))),
          ]),
        )),
    ]));
  }

  Widget _empty(IconData icon, String title, String subtitle) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
    decoration: BoxDecoration(color: HomeScreen.panel,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFF26343B))),
    child: Row(children: [
      Icon(icon, color: HomeScreen.muted, size: 43),
      const SizedBox(width: 22),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(
            color: HomeScreen.muted, fontSize: 13)),
        ])),
    ]),
  );

  Widget _movementTile(_Movement m) {
    final recharge = m.type.toLowerCase() == 'recharge' ||
        m.type.toLowerCase() == 'recarga';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(color: HomeScreen.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF26343B))),
      child: Row(children: [
        Icon(recharge ? Icons.add_circle_outline :
          Icons.local_gas_station_outlined,
          color: recharge ? HomeScreen.green : HomeScreen.muted, size: 27),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.description, style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(m.paymentMethod, style: const TextStyle(
              color: HomeScreen.muted, fontSize: 12)),
          ])),
        Text('${recharge ? '+' : '-'}${_format(m.amount)}',
          style: TextStyle(color: recharge ? HomeScreen.green : Colors.white,
            fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _bottomNav(BuildContext context) {
    const items = [
      [Icons.home_rounded, 'Inicio'],
      [Icons.contactless, 'Pagar'],
      [Icons.account_balance_wallet_outlined, 'Saldo'],
      [Icons.notifications_none_rounded, 'Avisos'],
      [Icons.help_outline_rounded, 'Ayuda'],
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFF10191E),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: const Color(0xFF26343B), width: 1.2)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = i == 0;
          return InkWell(
            
onTap: () {
  if (i == 0) return;

  if (i == 1) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PaymentScreen(),
      ),
    );
    return;
  }

  if (i == 2) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MovementsScreen(),
      ),
    );
    return;
  }

  if (i == 3) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AvisosScreen(),
      ),
    );
    return;
  }
  if (i == 4) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AyudaScreen(),
    ),
  );
  return;
}

  final label = items[i][1] as String;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _SectionPlaceholder(title: label),
    ),
  );
},

            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(items[i][0] as IconData,
                  color: selected ? HomeScreen.green : Colors.white, size: 27),
                const SizedBox(height: 5),
                Text(items[i][1] as String, style: TextStyle(
                  color: selected ? HomeScreen.green : Colors.white,
                  fontSize: 11, fontWeight: selected
                    ? FontWeight.w700 : FontWeight.w500)),
              ]),
            ),
          );
        })),
    );
  }
}

class _Movement {
  const _Movement({required this.id, required this.type, required this.amount,
    required this.description, required this.paymentMethod});
  final String id;
  final String type;
  final num amount;
  final String description;
  final String paymentMethod;

  factory _Movement.fromMap(String id, Map<String, dynamic> map) => _Movement(
    id: id,
    type: (map['type'] ?? 'payment').toString(),
    amount: (map['amount'] as num?) ?? 0,
    description: (map['description'] ?? 'Movimiento').toString(),
    paymentMethod: (map['paymentMethod'] ?? '').toString(),
  );
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: HomeScreen.bg,
    appBar: AppBar(backgroundColor: HomeScreen.bg,
      foregroundColor: Colors.white, title: Text(title)),
    body: Center(child: Text('$title\\nEsta sección la construiremos después.',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 18))),
  );
}


// Pantalla provisional: más adelante se personalizará con los datos del usuario.
// Pantalla provisional: más adelante se personalizará con los datos del usuario.

