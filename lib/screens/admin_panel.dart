import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/user_provider.dart';
import '../services/order_service.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int _selectedTab = 0;
  final orderService = OrderService();
  final productService = ProductService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🛠️ Panel de Administrador'),
        backgroundColor: Colors.red[700],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildProductsTab(),
          _buildOrdersTab(),
          _buildUsersTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Productos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt),
            label: 'Pedidos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Usuarios',
          ),
        ],
      ),
    );
  }

  // ========== TAB DE PRODUCTOS ==========
  Widget _buildProductsTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add),
              label: const Text('Agregar Producto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<ProductModel>>(
              future: productService.getAllProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No hay productos'));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final product = snapshot.data![index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                          '${product.category} - \$${product.price.toStringAsFixed(2)} - Stock: ${product.stock}',
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              child: const Text('Editar'),
                              onTap: () => _showEditProductDialog(product),
                            ),
                            PopupMenuItem(
                              child: const Text('Eliminar'),
                              onTap: () => _deleteProduct(product.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ========== TAB DE PEDIDOS ==========
  Widget _buildOrdersTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            FutureBuilder<List<OrderModel>>(
              future: orderService.getAllOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No hay pedidos'));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final order = snapshot.data![index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text('Pedido #${order.id.substring(0, 8)}'),
                        subtitle: Text(
                          'Total: \$${order.total.toStringAsFixed(2)} - Estado: ${order.status}',
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Items: ${order.items.length}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                ...order.items.map((item) => Text(
                                      '• ${item['name']} x${item['quantity']} - \$${item['price']}',
                                    )),
                                const SizedBox(height: 15),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildStatusButton(
                                      'Pendiente',
                                      order.id,
                                      Colors.orange,
                                    ),
                                    _buildStatusButton(
                                      'Entregado',
                                      order.id,
                                      Colors.green,
                                    ),
                                    _buildStatusButton(
                                      'Cancelado',
                                      order.id,
                                      Colors.red,
                                    ),
                                  ],
                                ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(String status, String orderId, Color color) {
    return ElevatedButton(
      onPressed: () async {
        final statusMap = {
          'Pendiente': 'pendiente',
          'Entregado': 'entregado',
          'Cancelado': 'cancelado',
        };
        await orderService.updateOrderStatus(orderId, statusMap[status]!);
        setState(() {});
      },
      style: ElevatedButton.styleFrom(backgroundColor: color),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  // ========== TAB DE USUARIOS ==========
  Widget _buildUsersTab() {
    final userProvider = Provider.of<UserProvider>(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: () => userProvider.loadAllUsers(),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
            const SizedBox(height: 20),
            if (userProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (userProvider.allUsers.isEmpty)
              const Center(child: Text('No hay usuarios'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: userProvider.allUsers.length,
                itemBuilder: (context, index) {
                  final user = userProvider.allUsers[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(user.fullName),
                      subtitle: Text('${user.email} - Rol: ${user.role}'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Edad: ${user.age}'),
                              Text('DNI: ${user.dni}'),
                              Text('Preferencias: ${user.preferences.join(', ')}'),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  if (user.role != 'admin')
                                    ElevatedButton(
                                      onPressed: () {
                                        userProvider.changeUserRole(
                                          user.uid,
                                          'admin',
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                      ),
                                      child: const Text(
                                        'Hacer Admin',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ElevatedButton(
                                    onPressed: () {
                                      userProvider.deleteUser(user.uid);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text(
                                      'Eliminar',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // ========== DIALOGS ==========
  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final imageCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    String selectedCategory = 'Casual';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Producto'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              DropdownButton<String>(
                value: selectedCategory,
                onChanged: (value) => selectedCategory = value ?? 'Casual',
                items: ['Casual', 'Deportiva', 'Formal', 'Premium', 'Ofertas']
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                controller: imageCtrl,
                decoration: const InputDecoration(labelText: 'URL Imagen'),
              ),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final product = ProductModel(
                id: '',
                name: nameCtrl.text,
                category: selectedCategory,
                price: double.parse(priceCtrl.text),
                description: descCtrl.text,
                imageUrl: imageCtrl.text,
                stock: int.parse(stockCtrl.text),
                createdAt: DateTime.now(),
              );

              await productService.addProduct(product);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showEditProductDialog(ProductModel product) {
    final nameCtrl = TextEditingController(text: product.name);
    final priceCtrl = TextEditingController(text: product.price.toString());
    final descCtrl = TextEditingController(text: product.description);
    final imageCtrl = TextEditingController(text: product.imageUrl);
    final stockCtrl = TextEditingController(text: product.stock.toString());
    String selectedCategory = product.category;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Producto'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              DropdownButton<String>(
                value: selectedCategory,
                onChanged: (value) => selectedCategory = value ?? product.category,
                items: ['Casual', 'Deportiva', 'Formal', 'Premium', 'Ofertas']
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                controller: imageCtrl,
                decoration: const InputDecoration(labelText: 'URL Imagen'),
              ),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedProduct = ProductModel(
                id: product.id,
                name: nameCtrl.text,
                category: selectedCategory,
                price: double.parse(priceCtrl.text),
                description: descCtrl.text,
                imageUrl: imageCtrl.text,
                stock: int.parse(stockCtrl.text),
                createdAt: product.createdAt,
              );

              await productService.updateProduct(product.id, updatedProduct);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(String productId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Producto'),
        content: const Text('¿Estás seguro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await productService.deleteProduct(productId);
      setState(() {});
    }
  }
}
