import 'package:flutter/material.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const _bg = Color(0xFF050D0D);
  static const _panel = Color(0xFF111B20);
  static const _green = Color(0xFF70F34B);
  static const _muted = Color(0xFFA8B5BD);

  final List<int> _amounts = [100, 200, 500, 1000, 2000];
  int _amount = 200;
  String _method = 'establishment';

  String _money(int amount) {
    final value = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '\$$value.00';
  }

  void _proceed() {
    final method = _method == 'establishment'
        ? 'Establecimiento · OXXO'
        : 'Crédito / Débito';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 42, height: 4,
                decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 22),
              const Text('Resumen de recarga', style: TextStyle(
                color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 22),
              _summaryRow('Método de pago', method),
              const Divider(color: Color(0xFF344148), height: 26),
              const Text('Compra en GASOPAY',
                style: TextStyle(color: _muted, fontSize: 14)),
              const SizedBox(height: 7),
              Text('Recarga de \$$_amount', style: const TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              _summaryRow('Subtotal', _money(_amount)),
              const Divider(color: Color(0xFF344148), height: 26),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: TextStyle(color: Colors.white,
                  fontSize: 17, fontWeight: FontWeight.w700)),
                Text('${_money(_amount)} MXN', style: const TextStyle(
                  color: _green, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: const Color(0xFF1A2928),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF315448))),
                child: const Text(
                  'Vista previa: todavía no se realizará ningún cobro ni se '
                  'modificará tu saldo. Después conectaremos la referencia '
                  'de establecimiento y la ventana de pago con tarjeta.',
                  style: TextStyle(color: Color(0xFFC2D0CA),
                    fontSize: 12, height: 1.45)),
              ),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _green),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13))),
                  child: const Text('VOLVER A RECARGAS'))),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _summaryRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: _muted, fontSize: 14)),
      Flexible(child: Text(value, textAlign: TextAlign.right,
        style: const TextStyle(color: Colors.white,
          fontSize: 14, fontWeight: FontWeight.w600))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, foregroundColor: Colors.white, elevation: 0,
        title: const Text('Recargar saldo',
          style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(child: Column(children: [
        Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text('¿Cuánto deseas recargar?', style: TextStyle(
              color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            const Text('Desliza las opciones y selecciona un monto.',
              style: TextStyle(color: _muted, fontSize: 14)),
            const SizedBox(height: 20),
            SizedBox(height: 132, child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _amounts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final amount = _amounts[index];
                final selected = amount == _amount;
                return _AmountOption(
                  label: _money(amount), selected: selected,
                  onTap: () => setState(() => _amount = amount));
              },
            )),
            const SizedBox(height: 32),
            const Text('Método de pago', style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            const Text('Selecciona cómo deseas agregar saldo.',
              style: TextStyle(color: _muted, fontSize: 14)),
            const SizedBox(height: 17),
            _MethodTile(
              icon: Icons.storefront_outlined,
              title: 'Establecimiento',
              subtitle: 'Generar referencia para pagar en OXXO',
              color: const Color(0xFFE64B4B),
              selected: _method == 'establishment',
              onTap: () => setState(() => _method = 'establishment')),
            const SizedBox(height: 12),
            _MethodTile(
              icon: Icons.credit_card_outlined,
              title: 'Crédito / Débito',
              subtitle: 'Pagar con una tarjeta bancaria',
              color: _green, selected: _method == 'card',
              onTap: () => setState(() => _method = 'card')),
            const SizedBox(height: 12),
            const _MethodTile(
              icon: Icons.qr_code_2_rounded, title: 'CoDi',
              subtitle: 'Próximamente', color: _muted,
              selected: false, enabled: false),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: _panel,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFF26343B))),
              child: Row(children: [
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Total de recarga',
                      style: TextStyle(color: _muted, fontSize: 13)),
                    SizedBox(height: 5),
                    Text('MXN', style: TextStyle(color: _muted, fontSize: 12)),
                  ])),
                Text(_money(_amount), style: const TextStyle(
                  color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800)),
              ]),
            ),
          ],
        )),
        Padding(padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: SizedBox(width: double.infinity, height: 56,
            child: ElevatedButton(
              onPressed: _proceed,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: const Color(0xFF07110B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15))),
              child: const Text('PROCEDER AL PAGO', style: TextStyle(
                fontWeight: FontWeight.w800, letterSpacing: .4, fontSize: 15)),
            ),
          ),
        ),
      ])),
    );
  }
}

class _AmountOption extends StatelessWidget {
  const _AmountOption({required this.label, required this.selected,
    required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? const Color(0xFF173C2D) : const Color(0xFF111B20),
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(17),
      child: Container(width: 124, padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? const Color(0xFF70F34B) : const Color(0xFF26343B),
            width: selected ? 2 : 1)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Align(alignment: Alignment.topRight, child: Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? const Color(0xFF70F34B) : const Color(0xFFA8B5BD),
            size: 21)),
          const Spacer(),
          Text(label, style: TextStyle(color: Colors.white,
            fontSize: label.length > 7 ? 19 : 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          const Text('MXN', style: TextStyle(color: Color(0xFFA8B5BD),
            fontSize: 11, letterSpacing: .8)),
        ]),
      ),
    ),
  );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({required this.icon, required this.title,
    required this.subtitle, required this.color, required this.selected,
    this.enabled = true, this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : .48,
    child: Material(
      color: const Color(0xFF111B20),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF70F34B) : const Color(0xFF26343B),
              width: selected ? 1.7 : 1)),
          child: Row(children: [
            Container(width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(.13),
                borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 25)),
            const SizedBox(width: 13),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(color: Colors.white,
                  fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(
                  color: Color(0xFFA8B5BD), fontSize: 12)),
              ])),
            const SizedBox(width: 8),
            Icon(enabled
              ? (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked)
              : Icons.lock_outline,
              color: selected ? const Color(0xFF70F34B) : const Color(0xFFA8B5BD),
              size: 23),
          ]),
        ),
      ),
    ),
  );
}
