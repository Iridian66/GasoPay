
import 'dart:math' as math;
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  // Colores de GasoPay
  static const Color background = Color(0xFF101820);
  static const Color panel = Color(0xFF1D2933);
  static const Color mexicanGreen = Color(0xFF006847);
  static const Color brightGreen = Color(0xFF23A879);
  static const Color gold = Color(0xFFD6B36A);
  static const Color lightText = Color(0xFFE7EDF1);
  static const Color secondaryText = Color(0xFF9EADB7);

  // Control de la animación de la tarjeta
  late AnimationController _cardController;
  late Animation<double> _cardAnimation;
  late Animation<double> _holderAnimation;

  // Pestaña seleccionada
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _cardAnimation = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeInOut,
    );

    _holderAnimation = CurvedAnimation(
      parent: _cardController,
      curve: const Interval(
        0.65,
        1.0,
        curve: Curves.easeOutBack,
      ),
    );

    // Reproduce la presentación de la tarjeta al abrir esta pantalla.
    _cardController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  // Mensaje temporal para las pantallas que conectaremos después.
  void _showComingSoon(String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section estará disponible próximamente.'),
        backgroundColor: panel,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Abre la sección correspondiente de la navegación.
  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        // Inicio: permanece en Home.
        break;
      case 1:
        _showComingSoon('Pagar');
        break;
      case 2:
        _showComingSoon('Historial de saldo');
        break;
      case 3:
        _showComingSoon('Avisos');
        break;
      case 4:
        _showComingSoon('Ayuda');
        break;
    }
  }

  // Tarjeta digital animada.
  Widget _buildDigitalCard() {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        final angle = _cardAnimation.value * math.pi * 2;

        final showBack = angle > math.pi / 2 &&
            angle < math.pi * 1.5;

        return SizedBox(
          height: 220,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Tarjetero que aparece debajo de la tarjeta.
              Positioned(
                bottom: 0,
                left: 10,
                right: 10,
                child: Transform.translate(
                  offset: Offset(
                    0,
                    45 * (1 - _holderAnimation.value),
                  ),
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFF174C3A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF267254),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Container(
                          width: 55,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D3E2C),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Tarjeta que gira.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: showBack
                      ? _buildCardBack()
                      : _buildCardFront(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Frente de la tarjeta.
  Widget _buildCardFront() {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: mexicanGreen,
        borderRadius: BorderRadius.circular(17),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF08764F),
            Color(0xFF006847),
            Color(0xFF004C37),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                Icons.contactless,
                color: Colors.white,
                size: 28,
              ),
            ],
          ),

          const SizedBox(height: 15),

          // Chip de la tarjeta.
          Container(
            width: 49,
            height: 37,
            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: const Color(0xFFB99A56),
              ),
            ),
            child: const Icon(
              Icons.memory,
              color: Color(0xFF69552B),
              size: 28,
            ),
          ),

          const Spacer(),

          const Text(
            '••••  ••••  ••••  4821',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'VÁLIDA HASTA 12/30',
            style: TextStyle(
              color: Color(0xFFDCEBE2),
              fontSize: 10,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // Reverso de la tarjeta.
  Widget _buildCardBack() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationY(math.pi),
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          color: const Color(0xFF07563D),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          children: [
            const SizedBox(height: 25),
            Container(
              height: 40,
              color: const Color(0xFF172D25),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 85,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Tarjeta de saldo disponible.
  Widget _buildBalance() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SALDO DISPONIBLE',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            '\$0.00',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'MXN',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Últimos movimientos.
  Widget _buildRecentMovements() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: secondaryText,
            size: 28,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sin movimientos todavía',
                  style: TextStyle(
                    color: lightText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tus recargas y pagos aparecerán aquí.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menú lateral.
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: panel,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: mexicanGreen,
                    child: const Text(
                      'IM',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mi cuenta',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Cuenta GasoPay',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(color: Color(0xFF394752)),

            _drawerItem(
              Icons.person_outline,
              'Mi perfil',
            ),

            _drawerItem(
              Icons.security,
              'Seguridad',
            ),

            _drawerItem(
              Icons.help_outline,
              'Ayuda',
            ),

            const Spacer(),

            _drawerItem(
              Icons.logout,
              'Cerrar sesión',
              isLogout: true,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
    IconData icon,
    String title, {
    bool isLogout = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isLogout ? Colors.redAccent : lightText,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? Colors.redAccent : lightText,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        _showComingSoon(title);
      },
    );
  }

  // Barra de navegación inferior.
  Widget _buildBottomNavigation() {
    const icons = [
      Icons.home_outlined,
      Icons.contactless,
      Icons.account_balance_wallet_outlined,
      Icons.notifications_none,
      Icons.help_outline,
    ];

    const labels = [
      'Inicio',
      'Pagar',
      'Saldo',
      'Avisos',
      'Ayuda',
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1D2933),
        border: Border(
          top: BorderSide(
            color: Color(0xFF33414B),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              icons.length,
              (index) {
                final selected = _selectedIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () => _onNavigationTap(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icons[index],
                            color: selected
                                ? brightGreen
                                : lightText,
                            size: 25,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            labels[index],
                            style: TextStyle(
                              color: selected
                                  ? brightGreen
                                  : lightText,
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      drawer: _buildDrawer(),

      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: lightText,
        ),
        title: const Text(
          'GASOPAY',
          style: TextStyle(
            color: lightText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 1,
          ),
        ),
      ),

      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tu tarjeta digital',
              style: TextStyle(
                color: lightText,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            _buildDigitalCard(),

            const SizedBox(height: 30),

            _buildBalance(),

            const SizedBox(height: 20),

            // Botón de recarga.
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showComingSoon('Recargar saldo');
                },
                icon: const Icon(Icons.add_circle_outline),
                label: const Text(
                  'RECARGAR SALDO',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mexicanGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Últimos movimientos',
              style: TextStyle(
                color: lightText,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            _buildRecentMovements(),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}
