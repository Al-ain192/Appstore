import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/user_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final fullNameCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final dniCtrl = TextEditingController();

  bool isLogin = true;
  List<String> selectedPreferences = [];

  final List<String> availableCategories = [
    'Casual',
    'Deportiva',
    'Formal',
    'Premium',
    'Ofertas',
  ];

  Future<void> _auth() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      if (isLogin) {
        // Solo necesita email y contraseña para login
        await userProvider.createUserWithDetails(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
          fullName: '',
          age: 0,
          dni: '',
          preferences: [],
        );
      } else {
        // Registro con todos los campos
        if (fullNameCtrl.text.isEmpty ||
            ageCtrl.text.isEmpty ||
            dniCtrl.text.isEmpty ||
            selectedPreferences.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Por favor completa todos los campos")),
          );
          return;
        }

        final success = await userProvider.createUserWithDetails(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
          fullName: fullNameCtrl.text.trim(),
          age: int.parse(ageCtrl.text.trim()),
          dni: dniCtrl.text.trim(),
          preferences: selectedPreferences,
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Cuenta creada exitosamente")),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const Text(
                  "🛍️ Tienda de Ropa",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
                const SizedBox(height: 30),
                // LOGIN
                if (isLogin) ...[
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: "📧 Correo",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                      labelText: "🔐 Contraseña",
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                ] else ...[
                  // REGISTRO
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: "📧 Correo",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                      labelText: "🔐 Contraseña",
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: fullNameCtrl,
                    decoration: const InputDecoration(
                      labelText: "👤 Nombre Completo",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ageCtrl,
                          decoration: const InputDecoration(
                            labelText: "🎂 Edad",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: TextField(
                          controller: dniCtrl,
                          decoration: const InputDecoration(
                            labelText: "📝 DNI",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Selecciona tus preferencias:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: availableCategories.map((category) {
                      final isSelected = selectedPreferences.contains(category);
                      return FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              selectedPreferences.add(category);
                            } else {
                              selectedPreferences.remove(category);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: _auth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 15,
                    ),
                  ),
                  child: Text(
                    isLogin ? "🔑 Iniciar Sesión" : "✨ Registrarse",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(
                    isLogin
                        ? "¿No tienes cuenta? Regístrate"
                        : "¿Ya tienes cuenta? Inicia sesión",
                    style: const TextStyle(color: Colors.pink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    fullNameCtrl.dispose();
    ageCtrl.dispose();
    dniCtrl.dispose();
    super.dispose();
  }
}
