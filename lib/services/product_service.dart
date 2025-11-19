import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Obtener todos los productos
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('❌ Error al obtener productos: $e');
      return [];
    }
  }

  /// Obtener productos por categoría
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('category', isEqualTo: category)
          .get();
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('❌ Error al obtener productos por categoría: $e');
      return [];
    }
  }

  /// Obtener productos recomendados según preferencias
  Future<List<ProductModel>> getRecommendedProducts(List<String> preferences) async {
    try {
      final allProducts = await getAllProducts();
      
      // Filtrar productos que coincidan con las preferencias
      final recommended = allProducts.where((product) {
        return preferences.contains(product.category);
      }).toList();

      return recommended;
    } catch (e) {
      print('❌ Error al obtener recomendaciones: $e');
      return [];
    }
  }

  /// Agregar nuevo producto (solo admin)
  Future<bool> addProduct(ProductModel product) async {
    try {
      final docRef = _firestore.collection('products').doc();
      final productWithId = ProductModel(
        id: docRef.id,
        name: product.name,
        category: product.category,
        price: product.price,
        description: product.description,
        imageUrl: product.imageUrl,
        stock: product.stock,
        createdAt: product.createdAt,
      );

      await docRef.set(productWithId.toMap());
      print('✅ Producto agregado: ${product.name}');
      return true;
    } catch (e) {
      print('❌ Error al agregar producto: $e');
      return false;
    }
  }

  /// Actualizar producto (solo admin)
  Future<bool> updateProduct(String productId, ProductModel product) async {
    try {
      await _firestore.collection('products').doc(productId).update(product.toMap());
      print('✅ Producto actualizado: ${product.name}');
      return true;
    } catch (e) {
      print('❌ Error al actualizar producto: $e');
      return false;
    }
  }

  /// Eliminar producto (solo admin)
  Future<bool> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
      print('✅ Producto eliminado: $productId');
      return true;
    } catch (e) {
      print('❌ Error al eliminar producto: $e');
      return false;
    }
  }

  /// Actualizar stock
  Future<bool> updateStock(String productId, int newStock) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'stock': newStock,
      });
      return true;
    } catch (e) {
      print('❌ Error al actualizar stock: $e');
      return false;
    }
  }

  /// Inicializar productos demo con stock si no existen
  Future<void> initializeDemoProducts() async {
    try {
      final existing = await _firestore.collection('products').get();
      if (existing.docs.isNotEmpty) {
        print('✅ Productos ya existen en Firestore');
        return;
      }

      final demoProducts = [
        ProductModel(
          id: 'prod_001',
          name: 'Camiseta Casual Premium',
          category: 'Casual',
          price: 29.99,
          description: 'Camiseta cómoda de algodón 100%',
          imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
          stock: 25,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_002',
          name: 'Jeans Azul Oscuro',
          category: 'Casual',
          price: 59.99,
          description: 'Jeans cómodos y duraderos',
          imageUrl: 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=400',
          stock: 30,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_003',
          name: 'Sudadera Deportiva',
          category: 'Deportiva',
          price: 49.99,
          description: 'Sudadera transpirable para entrenamientos',
          imageUrl: 'https://images.unsplash.com/photo-1556821552-5d9e7f9d5d0f?w=400',
          stock: 20,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_004',
          name: 'Zapatillas Running',
          category: 'Deportiva',
          price: 89.99,
          description: 'Zapatillas cómodas para correr',
          imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
          stock: 15,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_005',
          name: 'Traje Formal Negro',
          category: 'Formal',
          price: 199.99,
          description: 'Traje elegante para ocasiones especiales',
          imageUrl: 'https://images.unsplash.com/photo-1559572617-c4eb7ced29f7?w=400',
          stock: 10,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_006',
          name: 'Camisa Blanca Formal',
          category: 'Formal',
          price: 45.99,
          description: 'Camisa formal de algodón',
          imageUrl: 'https://images.unsplash.com/photo-1596727202101-7dd0b9a7c905?w=400',
          stock: 35,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_007',
          name: 'Chaqueta Premium',
          category: 'Premium',
          price: 249.99,
          description: 'Chaqueta de diseño premium',
          imageUrl: 'https://images.unsplash.com/photo-1539533057440-7a60c8276abb?w=400',
          stock: 8,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_008',
          name: 'Bolsa Diseño Italiano',
          category: 'Premium',
          price: 179.99,
          description: 'Bolsa de cuero auténtico',
          imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=400',
          stock: 5,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_009',
          name: 'Pantalones Casual 50% OFF',
          category: 'Ofertas',
          price: 24.99,
          description: 'Pantalones casuales con descuento',
          imageUrl: 'https://images.unsplash.com/photo-1542191881-017fc108e18f?w=400',
          stock: 40,
          createdAt: DateTime.now(),
        ),
        ProductModel(
          id: 'prod_010',
          name: 'Pack 3 Camisetas 40% OFF',
          category: 'Ofertas',
          price: 39.99,
          description: 'Pack de 3 camisetas básicas',
          imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
          stock: 50,
          createdAt: DateTime.now(),
        ),
      ];

      for (var product in demoProducts) {
        await _firestore.collection('products').doc(product.id).set(product.toMap());
      }
      print('✅ ${demoProducts.length} productos demo agregados con éxito');
    } catch (e) {
      print('❌ Error al inicializar productos: $e');
    }
  }
}
