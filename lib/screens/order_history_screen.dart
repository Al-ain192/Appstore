import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🕓 Formateador de fecha local sin usar librerías externas
String formatDateTime(DateTime dt) {
  final day = dt.day.toString().padLeft(2, '0');
  final month = dt.month.toString().padLeft(2, '0');
  final year = dt.year.toString();
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final hour = hour12.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$day/$month/$year, $hour:$minute $period';
}

// 🎨 Función para definir color según estado
Color getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'entregado':
      return Colors.green;
    case 'cancelado':
      return Colors.red;
    default:
      return Colors.orange; // pendiente u otros
  }
}

// 📄 Pantalla principal
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Debes iniciar sesión para ver tus pedidos',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de pedidos 🧾'),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        elevation: 2,
      ),
      backgroundColor: Colors.grey.shade100,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 🕓 Estado de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 32, 32, 32)));
          }

          // 📭 Sin pedidos
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.receipt_long, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    'Aún no tienes pedidos realizados 🥺',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data!.docs;

          // 📦 Lista de pedidos
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final data = order.data() as Map<String, dynamic>;
              final items = List<Map<String, dynamic>>.from(data['items']);
              final formattedDate =
                  formatDateTime((data['date'] as Timestamp).toDate());
              final total = (data['total'] as num).toStringAsFixed(2);
              final status = data['status'] ?? 'pendiente';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 15),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  leading: Icon(
                    Icons.receipt_long,
                    color: getStatusColor(status),
                    size: 30,
                  ),
                  title: Text(
                    'Pedido #${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            status == 'entregado'
                                ? Icons.check_circle
                                : Icons.hourglass_bottom,
                            color: getStatusColor(status),
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: getStatusColor(status),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Total: S/. $total',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.grey.shade50,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📅 Fecha: $formattedDate',
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const Divider(),
                          // 🧁 Lista de productos dentro del pedido
                          ...items.map((item) {
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item['imageUrl'],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.image_not_supported),
                                ),
                              ),
                              title: Text(
                                item['name'] ?? 'Producto sin nombre',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              subtitle: Text('Cantidad: ${item['quantity']}'),
                              trailing: Text(
                                'S/. ${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
