// lib/screens/admin/indicadores_sistema.dart
import 'package:flutter/material.dart';
import 'detalle_ventas.dart';
import 'vendedores_screen.dart';
import 'stock_screen.dart';

class IndicadoresSistema extends StatelessWidget {
  const IndicadoresSistema({super.key});

  @override
  Widget build(BuildContext context) {
    final goldGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF5D27B), Color(0xFFD4AF37), Color(0xFFB88912)],
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Indicadores del Sistema',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            _IndicadorButton(
              gradient: goldGradient,
              icon: Icons.receipt_long,
              title: 'Detalle de Ventas',
              subtitle: 'Ver todas las ventas realizadas',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DetalleVentas(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _IndicadorButton(
              gradient: goldGradient,
              icon: Icons.people_outline,
              title: 'Usuarios',
              subtitle: 'Ver vendedores y sus ventas',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VendedoresScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _IndicadorButton(
              gradient: goldGradient,
              icon: Icons.inventory_2_outlined,
              title: 'Stock',
              subtitle: 'Ver inventario de productos',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StockAdminScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicadorButton extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _IndicadorButton({
    required this.gradient,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 42, color: Colors.black.withOpacity(0.85)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.7),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black87, size: 28),
          ],
        ),
      ),
    );
  }
}

