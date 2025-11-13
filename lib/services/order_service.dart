import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../provider/cart_provider.dart';

class OrderService {
  /// Guarda el pedido en Firestore
  Future<bool> saveOrder(CartProvider cartProvider) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      print("⚠️ Usuario no autenticado");
      return false;
    }

    try {
      final orderData = {
        'userId': user.uid,
        'date': Timestamp.now(),
        'total': cartProvider.totalPrice,
        'status': 'pendiente',
        'items': cartProvider.cartItems.map((item) => {
              'id': item['id'],
              'name': item['name'],
              'price': item['price'],
              'quantity': item['quantity'],
              'imageUrl': item['imageUrl'],
            }).toList(),
      };

      await FirebaseFirestore.instance.collection('orders').add(orderData);

      print("✅ Pedido guardado correctamente para usuario: ${user.email}");
      return true;
    } catch (e) {
      print("❌ Error al guardar pedido: $e");
      return false;
    }
  }

  /// Obtiene los pedidos del usuario actual
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print("❌ Error al obtener pedidos: $e");
      return [];
    }
  }

  /// Actualiza el estado de un pedido
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus});
      print("🔄 Estado de pedido $orderId actualizado a '$newStatus'");
    } catch (e) {
      print("❌ Error al actualizar estado del pedido: $e");
    }
  }
}
