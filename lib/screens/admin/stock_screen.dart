// lib/screens/admin/stock_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StockAdminScreen extends StatelessWidget {
  const StockAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Inventario de Productos',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<Map<String, Map<String, dynamic>>>(
        future: _cargarInventarioCompleto(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar el inventario',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final inventario = snapshot.data ?? {};
          final productos = inventario.values.toList();

          if (productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay productos en el inventario',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los productos aparecerán aquí cuando se agreguen',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Ordenar por nombre
          productos.sort((a, b) =>
              (a['nombre'] as String).compareTo(b['nombre'] as String));

          // Calcular totales
          int totalProductos = productos.length;
          int totalStock = 0;
          for (var producto in productos) {
            totalStock += producto['stockTotal'] as int;
          }

          return Column(
            children: [
              // Resumen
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
                      Color(0xFFB88912)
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _SummaryItem(
                          icon: Icons.inventory_2,
                          label: 'Productos',
                          value: totalProductos.toString(),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.black.withOpacity(0.2),
                        ),
                        _SummaryItem(
                          icon: Icons.warehouse,
                          label: 'Stock Total',
                          value: totalStock.toString(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Lista de productos
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    final producto = productos[index];
                    final nombre = producto['nombre'] as String;
                    final stockTotal = producto['stockTotal'] as int;
                    final sectores = producto['sectores'] as List<String>;
                    final precio = producto['precio'] as num?;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37)
                                        .withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.fastfood,
                                    color: Color(0xFFB88912),
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nombre,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      if (precio != null)
                                        Text(
                                          'Precio: \$${precio.toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stockTotal > 0
                                        ? Colors.green.withOpacity(0.2)
                                        : Colors.red.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    stockTotal.toString(),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: stockTotal > 0
                                          ? Colors.green[700]
                                          : Colors.red[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (sectores.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Divider(color: Colors.grey[300]),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    'En sectores:',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  ...sectores.map((sector) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          sector,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      )),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<Map<String, Map<String, dynamic>>> _cargarInventarioCompleto() async {
    final Map<String, Map<String, dynamic>> inventario = {};

    try {
      // 1. Cargar todos los productos de la colección 'productos'
      final productosSnapshot =
          await FirebaseFirestore.instance.collection('productos').get();

      // 2. Cargar todos los eventos
      final eventosSnapshot =
          await FirebaseFirestore.instance.collection('eventos').get();

      // 3. Para cada evento, cargar todos los sectores y su stock
      for (var eventoDoc in eventosSnapshot.docs) {
        final sectoresSnapshot = await eventoDoc.reference
            .collection('sectores')
            .get();

        for (var sectorDoc in sectoresSnapshot.docs) {
          final sectorData = sectorDoc.data();
          final sectorNombre = sectorData['nombre'] as String? ?? 'Sin nombre';

          final stockSnapshot = await sectorDoc.reference
              .collection('stockInicial')
              .get();

          for (var stockDoc in stockSnapshot.docs) {
            final stockData = stockDoc.data();
            final nombreProducto = stockData['nombre'] as String? ?? 'Sin nombre';
            final stock = (stockData['stock'] ?? 0) as int;
            final productoId = stockData['productoId'] as String?;

            // Buscar precio del producto en la colección productos
            num? precio;
            if (productoId != null) {
              final productoDoc = productosSnapshot.docs.firstWhere(
                (doc) => doc.id == productoId,
                orElse: () => productosSnapshot.docs.first,
              );
              if (productoDoc.exists) {
                final productoData = productoDoc.data();
                precio = productoData['precio'] as num?;
              }
            }

            if (!inventario.containsKey(nombreProducto)) {
              inventario[nombreProducto] = {
                'nombre': nombreProducto,
                'stockTotal': 0,
                'sectores': <String>[],
                'precio': precio,
              };
            }

            inventario[nombreProducto]!['stockTotal'] =
                (inventario[nombreProducto]!['stockTotal'] as int) + stock;

            final sectores = inventario[nombreProducto]!['sectores'] as List<String>;
            if (!sectores.contains(sectorNombre)) {
              sectores.add(sectorNombre);
            }
          }
        }
      }
    } catch (e) {
      throw Exception('Error al cargar inventario: $e');
    }

    return inventario;
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.black87, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.black.withOpacity(0.7),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

