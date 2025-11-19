import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../provider/cart_provider.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Guarda el pedido en Firestore
  Future<bool> saveOrder(CartProvider cartProvider) async {
    final user = _auth.currentUser;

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

      await _firestore.collection('orders').add(orderData);

      print("✅ Pedido guardado correctamente para usuario: ${user.email}");
      return true;
    } catch (e) {
      print("❌ Error al guardar pedido: $e");
      return false;
    }
  }

  /// Obtiene los pedidos del usuario actual
  Future<List<OrderModel>> getUserOrders() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print("❌ Error al obtener pedidos: $e");
      return [];
    }
  }

  /// Obtiene todos los pedidos (solo para admin)
  Future<List<OrderModel>> getAllOrders() async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print("❌ Error al obtener todos los pedidos: $e");
      return [];
    }
  }

  /// Actualiza el estado de un pedido
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final validStatuses = ['pendiente', 'entregado', 'cancelado'];
      if (!validStatuses.contains(newStatus)) {
        print("⚠️ Estado inválido: $newStatus");
        return false;
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus,
      });
      print("✅ Estado de pedido $orderId actualizado a '$newStatus'");
      return true;
    } catch (e) {
      print("❌ Error al actualizar estado del pedido: $e");
      return false;
    }
  }

  /// Obtener pedidos por estado
  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: status)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print("❌ Error al obtener pedidos por estado: $e");
      return [];
    }
  }
}
