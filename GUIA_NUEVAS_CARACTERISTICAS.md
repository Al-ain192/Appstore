# 🛍️ Sistema de Tienda Mejorado - Guía Completa

## ✨ Nuevas Características Implementadas

### 1. **Sistema de Roles (Admin/Usuario)**
- **Rol Admin**: Acceso a panel administrativo completo
- **Rol Usuario**: Acceso a tienda y compras personalizadas
- El rol se asigna durante el registro (por defecto "usuario")

### 2. **Registro Mejorado con Datos Personales**
- **Campos añadidos**:
  - 👤 Nombre completo
  - 🎂 Edad
  - 📝 DNI
  - 🎯 Preferencias (categorías de productos)

**Categorías disponibles**:
- Casual
- Deportiva
- Formal
- Premium
- Ofertas

### 3. **Panel de Administrador** (`admin_panel.dart`)

#### 📦 Gestión de Productos
- ✅ Ver todos los productos
- ➕ Agregar nuevos productos
- ✏️ Editar productos existentes
- 🗑️ Eliminar productos
- 📊 Visualizar stock

#### 📋 Gestión de Pedidos
- 👀 Ver todos los pedidos del sistema
- 🔄 Cambiar estados: **Pendiente → Entregado → Cancelado**
- 📊 Visualizar detalles de cada pedido

#### 👥 Gestión de Usuarios
- 📋 Listar todos los usuarios registrados
- 👨‍💼 Cambiar usuarios a administrador
- 🗑️ Eliminar usuarios
- 📊 Ver información personal: edad, DNI, preferencias

### 4. **Sistema de Recomendaciones**
- Pantalla **HomeScreen** personalizada según preferencias
- Muestra productos que coinciden con las categorías seleccionadas por el usuario
- Buscador integrado para filtrar productos
- Mensaje de bienvenido personalizado

### 5. **Estados de Pedidos**
Los pedidos pueden tener 3 estados:
- 🟠 **Pendiente**: El pedido está siendo procesado
- 🟢 **Entregado**: El pedido fue entregado al cliente
- 🔴 **Cancelado**: El pedido fue cancelado

El usuario puede ver el estado en:
- Pantalla de **Historial de Pedidos**
- Icono y badge colorido según el estado
- Detalles del pedido expandible

### 6. **Pantalla de Perfil Mejorada**
Muestra:
- 👤 Información personal completa
- 📊 Rol actual
- 🎯 Preferencias seleccionadas
- 📅 Fecha de registro
- 🚪 Botón para cerrar sesión

---

## 📱 Flujo de Navegación

### **Para Usuarios Normales**:
```
Login → HomeScreen (Recomendaciones) → Tienda → Pedidos → Perfil
```

### **Para Administradores**:
```
Login → AdminPanel (3 tabs: Productos, Pedidos, Usuarios)
```

---

## 🔧 Estructura de Carpetas Nuevas

```
lib/
├── models/
│   ├── user_model.dart      # Modelo de usuario con roles y preferencias
│   ├── product_model.dart   # Modelo de producto con categorías
│   └── order_model.dart     # Modelo de pedido con estados
├── provider/
│   ├── cart_provider.dart   # Gestor del carrito (existente)
│   └── user_provider.dart   # Gestor de usuarios y roles (NUEVO)
├── services/
│   ├── order_service.dart   # Actualizado con nuevos métodos
│   └── product_service.dart # Servicio de productos (NUEVO)
└── screens/
    ├── admin_panel.dart     # Panel administrativo (NUEVO)
    ├── home_screen.dart     # Recomendaciones personalizadas (ACTUALIZADO)
    ├── shop_screen.dart     # Tienda con categorías (ACTUALIZADO)
    ├── profile_screen.dart  # Perfil de usuario (ACTUALIZADO)
    └── ...
```

---

## 💾 Estructura de Base de Datos (Firestore)

### **Colección: users**
```json
{
  "uid": "user_id",
  "email": "user@example.com",
  "fullName": "Juan Pérez",
  "age": 25,
  "dni": "12345678",
  "preferences": ["Casual", "Deportiva"],
  "role": "user", // o "admin"
  "createdAt": Timestamp
}
```

### **Colección: products**
```json
{
  "id": "prod_id",
  "name": "Camiseta Casual",
  "category": "Casual",
  "price": 29.99,
  "description": "Camiseta cómoda...",
  "imageUrl": "https://...",
  "stock": 50,
  "createdAt": "2025-11-19T..."
}
```

### **Colección: orders**
```json
{
  "userId": "user_id",
  "date": Timestamp,
  "total": 129.97,
  "status": "pendiente", // pendiente, entregado, cancelado
  "items": [
    {
      "id": "prod_id",
      "name": "Producto",
      "price": 29.99,
      "quantity": 2,
      "imageUrl": "https://..."
    }
  ]
}
```

---

## 🚀 Cómo Usar el Sistema

### **Registro de Usuario Normal**:
1. Abre la app
2. Haz clic en "¿No tienes cuenta? Regístrate"
3. Completa todos los campos (nombre, edad, DNI, preferencias)
4. Presiona "Registrarse"
5. Se creará con rol "user" por defecto

### **Promover a Administrador**:
1. Debe haber un admin ya registrado
2. El admin accede a: AdminPanel → Usuarios
3. Busca el usuario y presiona "Hacer Admin"
4. Al cerrar sesión y volver a iniciar, verá el AdminPanel

### **Agregar Productos (Admin)**:
1. AdminPanel → Productos
2. Presiona "Agregar Producto"
3. Completa nombre, categoría, precio, descripción, imagen, stock
4. Presiona "Guardar"

### **Cambiar Estado de Pedido (Admin)**:
1. AdminPanel → Pedidos
2. Expande un pedido haciendo clic en él
3. Presiona el botón de estado deseado (Pendiente, Entregado, Cancelado)

### **Ver Recomendaciones Personalizadas (Usuario)**:
1. Inicia sesión como usuario normal
2. En HomeScreen verá productos según sus preferencias
3. Puede buscar y agregar al carrito

---

## 🔐 Seguridad

- Firebase Auth maneja la autenticación
- Roles controlados en Firestore
- UserProvider valida permisos antes de operaciones admin
- Confirmación de dialogo antes de eliminar datos

---

## 📝 Próximas Mejoras Sugeridas

- [ ] Pagos integrados (Stripe, PayPal)
- [ ] Notificaciones en tiempo real
- [ ] Sistema de comentarios y reseñas
- [ ] Wishlist (Favoritos)
- [ ] Historial de búsqueda
- [ ] Cupones y descuentos
- [ ] Estadísticas de ventas (admin)
- [ ] Exportar reportes

---

## ⚠️ Notas Importantes

1. **First Admin**: Debes crear manualmente el primer usuario admin en Firestore, cambiando su `role` a "admin"
2. **URLs de Imágenes**: Usa URLs válidas en internet para las imágenes
3. **Stock**: Se debe actualizar manualmente cuando se realiza una compra (opcional implementar decrementación automática)
4. **Preferencias**: El usuario puede tener múltiples preferencias seleccionadas

---

¡Tu tienda está lista! 🎉
