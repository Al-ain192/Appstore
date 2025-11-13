import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../provider/cart_provider.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'todas';
  String searchQuery = '';
  final List<String> categories = ['todas', 'Pantalones', 'Polos', 'Camisas', 'Zapatos'];

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    Query productsQuery = FirebaseFirestore.instance.collection('products');
    if (selectedCategory != 'todas') {
      productsQuery = productsQuery.where('category', isEqualTo: selectedCategory);
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Ropa y Más 🛍️',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long, color: Colors.black87),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
              );
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.black87),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              ),
              if (cartProvider.cartItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cartProvider.cartItems.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            children: [
              // 🔍 Barra de búsqueda
              TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar productos...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              ),
              const SizedBox(height: 10),

              // 🧭 Categorías
              DropdownButton<String>(
                value: selectedCategory,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
                items: categories
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(
                            cat.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => selectedCategory = value!),
              ),
              const SizedBox(height: 10),

              // 🧩 Productos
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: productsQuery.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No hay productos disponibles 😢',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }

                    final products = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = data['name']?.toString().toLowerCase() ?? '';
                      return name.contains(searchQuery);
                    }).toList();

                    return GridView.builder(
                      padding: const EdgeInsets.all(10),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.60, // 🔽 Reducido para más espacio
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        final data = product.data() as Map<String, dynamic>;
                        final imageUrl = data['imageUrl']?.toString() ?? '';

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(
                                  id: product.id,
                                  product: data,
                                ),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 📸 Imagen - 62% del espacio
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: _buildProductImage(imageUrl),
                                  ),
                                ),

                                // 🧾 Info del producto - 38% del espacio
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(6), // 🔽 Padding reducido
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Información del producto
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Marca (opcional) - MÁS COMPACTO
                                            if (data['brand'] != null && data['brand'].toString().isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(bottom: 1), // 🔽 Reducido
                                                child: Text(
                                                  data['brand'].toString().toUpperCase(),
                                                  style: TextStyle(
                                                    color: Colors.pink.shade400,
                                                    fontSize: 9, // 🔽 Más pequeño
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.0, // 🔽 Altura de línea fija
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            
                                            // Nombre - MÁS COMPACTO
                                            Text(
                                              data['name'] ?? 'Producto sin nombre',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 11, // 🔽 Más pequeño
                                                height: 1.1, // 🔽 Altura compacta
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            
                                            // Precio - MÁS COMPACTO
                                            Padding(
                                              padding: const EdgeInsets.only(top: 2), // 🔽 Reducido
                                              child: Text(
                                                'S/. ${data['price']?.toStringAsFixed(2) ?? "0.00"}',
                                                style: const TextStyle(
                                                  color: Colors.pink,
                                                  fontSize: 12, // 🔽 Más pequeño
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.0, // 🔽 Altura fija
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        // 🛒 Botón agregar - MÁS COMPACTO
                                        SizedBox(
                                          width: double.infinity,
                                          height: 28, // 🔽 Altura reducida
                                          child: ElevatedButton(
                                            onPressed: () {
                                              cartProvider.addToCart({
                                                'id': product.id,
                                                'name': data['name'],
                                                'price': data['price'],
                                                'imageUrl': data['imageUrl'],
                                              });

                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('${data['name']} agregado al carrito 🛒'),
                                                  duration: const Duration(seconds: 2),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(vertical: 0), // 🔽 Sin padding vertical
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                            child: const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.add_shopping_cart, size: 12), // 🔽 Icono más pequeño
                                                SizedBox(width: 3), // 🔽 Espacio reducido
                                                Text(
                                                  'Agregar',
                                                  style: TextStyle(
                                                    fontSize: 10, // 🔽 Texto más pequeño
                                                    height: 1.0, // 🔽 Altura fija
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🖼️ Widget para manejar imágenes de forma segura
  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return Container(
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.image_not_supported,
          size: 35, // 🔽 Icono más pequeño
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey.shade200,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey.shade200,
          child: const Icon(
            Icons.image_not_supported,
            size: 35, // 🔽 Icono más pequeño
            color: Colors.grey,
          ),
        );
      },
    );
  }
}