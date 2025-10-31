// lib/screens/admin/vendedores_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendedoresScreen extends StatelessWidget {
  const VendedoresScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Vendedores', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .where('rol', isEqualTo: 'vendedor')
            .snapshots(),
        builder: (context, vendedoresSnapshot) {
          if (vendedoresSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vendedoresSnapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar los vendedores',
                    style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vendedoresSnapshot.error.toString(),
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (!vendedoresSnapshot.hasData ||
              vendedoresSnapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay vendedores registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los vendedores aparecerán aquí cuando se registren',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final vendedores = vendedoresSnapshot.data!.docs;

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _calcularVentasPorVendedor(vendedores),
            builder: (context, ventasSnapshot) {
              if (ventasSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final vendedoresConVentas = ventasSnapshot.data ?? [];

              // Ordenar por ventas totales (mayor a menor)
              vendedoresConVentas.sort(
                (a, b) => (b['ventasTotales'] as int).compareTo(
                  a['ventasTotales'] as int,
                ),
              );

              int totalGeneral = 0;
              for (var v in vendedoresConVentas) {
                totalGeneral += v['ventasTotales'] as int;
              }

              return Column(
                children: [
                  // Resumen total
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFF5D27B),
                          Color(0xFFD4AF37),
                          Color(0xFFB88912),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Total de Ventas',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${_fmtMiles(totalGeneral)}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${vendedores.length} ${vendedores.length == 1 ? 'vendedor' : 'vendedores'}',
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.7),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Lista de vendedores
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: vendedoresConVentas.length,
                      itemBuilder: (context, index) {
                        final vendedorData = vendedoresConVentas[index];
                        final username = vendedorData['username'] as String;
                        final email = vendedorData['email'] as String? ?? '';
                        final ventasTotales =
                            vendedorData['ventasTotales'] as int;
                        final cantidadVentas =
                            vendedorData['cantidadVentas'] as int;
                        final itemsVendidos =
                            vendedorData['itemsVendidos'] as int;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey[300]!,
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Encabezado con nombre de usuario prominente
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor: const Color(
                                          0xFFD4AF37,
                                        ),
                                        child: Text(
                                          username.isNotEmpty
                                              ? username[0].toUpperCase()
                                              : 'V',
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 24,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Vendedor',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              username,
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.black87,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            if (email.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 4,
                                                ),
                                                child: Text(
                                                  email,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 20),

                                  // Detalle del monto destacado
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFFF5D27B),
                                          Color(0xFFD4AF37),
                                          Color(0xFFB88912),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Vendido',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black.withOpacity(
                                              0.7,
                                            ),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '\$${_fmtMiles(ventasTotales)}',
                                          style: const TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.black87,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // Estadísticas adicionales
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _StatItem(
                                          icon: Icons.receipt_long,
                                          label: 'Ventas realizadas',
                                          value: cantidadVentas.toString(),
                                        ),
                                      ),
                                      Expanded(
                                        child: _StatItem(
                                          icon: Icons.shopping_cart,
                                          label: 'Items vendidos',
                                          value: itemsVendidos.toString(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _calcularVentasPorVendedor(
    List<QueryDocumentSnapshot> vendedores,
  ) async {
    final List<Map<String, dynamic>> resultados = [];

    // Obtener todas las ventas
    final ventasSnapshot = await FirebaseFirestore.instance
        .collection('ventas')
        .get();

    // Obtener todas las transacciones (por si las ventas también están aquí)
    final transaccionesSnapshot = await FirebaseFirestore.instance
        .collection('transacciones')
        .get();

    // Mapear ventas por vendedor
    final Map<String, Map<String, dynamic>> ventasPorVendedor = {};

    // Procesar ventas de la colección 'ventas'
    for (var ventaDoc in ventasSnapshot.docs) {
      final data = ventaDoc.data();
      final vendedorNombre = data['vendedorNombre'] as String?;
      if (vendedorNombre != null) {
        if (!ventasPorVendedor.containsKey(vendedorNombre)) {
          ventasPorVendedor[vendedorNombre] = {
            'ventasTotales': 0,
            'cantidadVentas': 0,
            'itemsVendidos': 0,
          };
        }
        final monto = (data['montoTotal'] ?? 0) as num;
        final items = data['items'] as List<dynamic>? ?? [];
        int totalItems = 0;
        for (var item in items) {
          if (item is Map<String, dynamic>) {
            totalItems += (item['cantidad'] ?? 0) as int;
          }
        }
        ventasPorVendedor[vendedorNombre]!['ventasTotales'] =
            (ventasPorVendedor[vendedorNombre]!['ventasTotales'] as int) +
            monto.toInt();
        ventasPorVendedor[vendedorNombre]!['cantidadVentas'] =
            (ventasPorVendedor[vendedorNombre]!['cantidadVentas'] as int) + 1;
        ventasPorVendedor[vendedorNombre]!['itemsVendidos'] =
            (ventasPorVendedor[vendedorNombre]!['itemsVendidos'] as int) +
            totalItems;
      }
    }

    // Procesar transacciones (si tienen información de vendedor)
    for (var transDoc in transaccionesSnapshot.docs) {
      final data = transDoc.data();
      final vendedorNombre = data['vendedorNombre'] as String?;
      if (vendedorNombre != null) {
        if (!ventasPorVendedor.containsKey(vendedorNombre)) {
          ventasPorVendedor[vendedorNombre] = {
            'ventasTotales': 0,
            'cantidadVentas': 0,
            'itemsVendidos': 0,
          };
        }
        final monto = (data['monto'] ?? 0) as num;
        ventasPorVendedor[vendedorNombre]!['ventasTotales'] =
            (ventasPorVendedor[vendedorNombre]!['ventasTotales'] as int) +
            monto.toInt();
        ventasPorVendedor[vendedorNombre]!['cantidadVentas'] =
            (ventasPorVendedor[vendedorNombre]!['cantidadVentas'] as int) + 1;
      }
    }

    // Combinar datos de vendedores con sus ventas
    for (var vendedorDoc in vendedores) {
      final vendedorData = vendedorDoc.data() as Map<String, dynamic>;
      final username = vendedorData['username'] as String? ?? 'Sin nombre';
      final email = vendedorData['email'] as String? ?? '';

      final ventasInfo =
          ventasPorVendedor[username] ??
          {'ventasTotales': 0, 'cantidadVentas': 0, 'itemsVendidos': 0};

      resultados.add({
        'username': username,
        'email': email,
        'ventasTotales': ventasInfo['ventasTotales'],
        'cantidadVentas': ventasInfo['cantidadVentas'],
        'itemsVendidos': ventasInfo['itemsVendidos'],
      });
    }

    return resultados;
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFFB88912)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
