// lib/screens/vendedores/mis_estadisticas_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class MisEstadisticasScreen extends StatelessWidget {
  final String eventoId;
  final String sectorId;

  const MisEstadisticasScreen({
    super.key,
    required this.eventoId,
    required this.sectorId,
  });

  String _fmtMiles(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      buf.write(s[i]);
      final posFromEnd = s.length - i - 1;
      if (posFromEnd > 0 && posFromEnd % 3 == 0) buf.write('.');
    }
    return buf.toString();
  }

  String _formatearFecha(dynamic timestamp) {
    if (timestamp == null) return 'Fecha no disponible';

    try {
      DateTime fecha;
      if (timestamp is Timestamp) {
        fecha = timestamp.toDate();
      } else if (timestamp is DateTime) {
        fecha = timestamp;
      } else {
        return 'Fecha inválida';
      }

      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(fecha.day)}/${two(fecha.month)}/${fecha.year} ${two(fecha.hour)}:${two(fecha.minute)}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF2B2B2B);
    final Color accentColor = const Color(0xFFDABF41);
    final Color secondaryColor = const Color(0xFF6B4D2F);
    final Color backgroundColor = const Color(0xFFFDFBF7);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Mis Estadísticas',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: accentColor,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: accentColor,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _obtenerDatosUsuario(),
        builder: (context, usuarioSnapshot) {
          if (usuarioSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (usuarioSnapshot.hasError || !usuarioSnapshot.hasData) {
            return Center(
              child: Text(
                'Error al cargar datos del usuario',
                style: GoogleFonts.poppins(color: Colors.red),
              ),
            );
          }

          final usuarioData = usuarioSnapshot.data!.data() as Map<String, dynamic>;
          final username = usuarioData['username'] as String? ?? 'Sin nombre';

          return FutureBuilder<Map<String, dynamic>>(
            future: _calcularEstadisticasVendedor(username),
            builder: (context, statsSnapshot) {
              if (statsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final stats = statsSnapshot.data ?? {
                'ventasTotales': 0,
                'cantidadVentas': 0,
                'itemsVendidos': 0,
                'ventasRecientes': <Map<String, dynamic>>[],
              };

              final ventasTotales = stats['ventasTotales'] as int;
              final cantidadVentas = stats['cantidadVentas'] as int;
              final itemsVendidos = stats['itemsVendidos'] as int;
              final ventasRecientes = stats['ventasRecientes'] as List<Map<String, dynamic>>;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header con nombre de usuario
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accentColor, secondaryColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            child: Text(
                              username.isNotEmpty
                                  ? username[0].toUpperCase()
                                  : 'V',
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            username,
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Resumen principal - Total vendido
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Total Vendido',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: secondaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Icon(
                            Icons.emoji_events,
                            color: accentColor,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '\$${_fmtMiles(ventasTotales)}',
                            style: GoogleFonts.poppins(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Estadísticas secundarias
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.receipt_long,
                            title: 'Ventas',
                            value: cantidadVentas.toString(),
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.shopping_cart,
                            title: 'Items',
                            value: itemsVendidos.toString(),
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Ventas Recientes',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Lista de ventas recientes
                    if (ventasRecientes.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay ventas registradas',
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...ventasRecientes.map((venta) => _buildVentaCard(
                            venta: venta,
                            accentColor: accentColor,
                            secondaryColor: secondaryColor,
                            primaryColor: primaryColor,
                            fmtMiles: _fmtMiles,
                            formatearFecha: _formatearFecha,
                          )),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<DocumentSnapshot> _obtenerDatosUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Usuario no autenticado');
    }

    final doc = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .get();

    if (!doc.exists) {
      throw Exception('Usuario no encontrado');
    }

    return doc;
  }

  Future<Map<String, dynamic>> _calcularEstadisticasVendedor(
      String username) async {
    int ventasTotales = 0;
    int cantidadVentas = 0;
    int itemsVendidos = 0;
    List<Map<String, dynamic>> ventasRecientes = [];

    // Obtener ventas del vendedor
    final ventasSnapshot = await FirebaseFirestore.instance
        .collection('ventas')
        .where('vendedorNombre', isEqualTo: username)
        .orderBy('fecha', descending: true)
        .limit(10)
        .get();

    for (var ventaDoc in ventasSnapshot.docs) {
      final data = ventaDoc.data();
      final monto = (data['montoTotal'] ?? 0) as num;
      final items = data['items'] as List<dynamic>? ?? [];
      int totalItems = 0;
      for (var item in items) {
        if (item is Map<String, dynamic>) {
          totalItems += (item['cantidad'] ?? 0) as int;
        }
      }

      ventasTotales += monto.toInt();
      cantidadVentas++;
      itemsVendidos += totalItems;

      ventasRecientes.add({
        'id': ventaDoc.id,
        'fecha': data['fecha'],
        'monto': monto.toInt(),
        'metodoPago': data['metodoPago'] ?? 'No especificado',
        'items': totalItems,
      });
    }

    // También buscar en transacciones
    final transaccionesSnapshot = await FirebaseFirestore.instance
        .collection('transacciones')
        .where('vendedorNombre', isEqualTo: username)
        .get();

    for (var transDoc in transaccionesSnapshot.docs) {
      final data = transDoc.data();
      final monto = (data['monto'] ?? 0) as num;
      ventasTotales += monto.toInt();
      cantidadVentas++;
    }

    return {
      'ventasTotales': ventasTotales,
      'cantidadVentas': cantidadVentas,
      'itemsVendidos': itemsVendidos,
      'ventasRecientes': ventasRecientes,
    };
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVentaCard({
    required Map<String, dynamic> venta,
    required Color accentColor,
    required Color secondaryColor,
    required Color primaryColor,
    required String Function(int) fmtMiles,
    required String Function(dynamic) formatearFecha,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.receipt,
                color: accentColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatearFecha(venta['fecha']),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${venta['items']} items • ${venta['metodoPago']}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '\$${fmtMiles(venta['monto'] as int)}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

