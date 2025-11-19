# ⚡ Guía Rápida - Start Here!

## 🎯 Lo que tienes ahora

Tu tienda Flutter tiene:
- 👨‍💼 Sistema de roles (Admin/Usuario)
- 🛍️ Sistema de recomendaciones personalizado
- 📋 Gestión completa de pedidos con estados
- 👥 Panel administrativo para gestionar usuarios y productos
- 🔐 Login seguro con datos personales

---

## 🚀 5 PASOS PARA EMPEZAR

### Paso 1: Ejecutar la app
```bash
cd D:\appstore\appstore
flutter run
```

### Paso 2: Crear primer Admin (EN FIRESTORE)
1. Ve a [Firebase Console](https://console.firebase.google.com)
2. Cloud Firestore → Nueva colección `users`
3. Agrega documento con estos campos:
   ```
   uid: "abc123" (cualquier ID único)
   email: "admin@test.com"
   fullName: "Administrador"
   age: 30
   dni: "12345678"
   preferences: []
   role: "admin"
   createdAt: Timestamp.now()
   ```

### Paso 3: Crear cuenta Admin en la app
1. Selecciona "¿No tienes cuenta? Regístrate"
2. Usa: `admin@test.com` / `123456`
3. Completa: nombre, edad (30), DNI (12345678)
4. Selecciona preferencias (ej: Casual)
5. Presiona Registrarse

### Paso 4: Hacer Admin el usuario
1. En Firebase Console → users → ese usuario
2. Cambia `role` de "user" a "admin"
3. Cierra sesión en la app
4. Vuelve a abrir: verás el **AdminPanel** 🎉

### Paso 5: Agregar productos
1. En AdminPanel → Productos → "Agregar Producto"
2. Llena los campos:
   ```
   Nombre: "Camiseta Casual"
   Categoría: "Casual"
   Precio: 29.99
   Descripción: "Cómoda"
   URL: https://via.placeholder.com/200
   Stock: 50
   ```
3. ¡Listo! Ya tienes un producto

---

## 📱 PANTALLAS PRINCIPALES

### **Login Screen** 🔐
- Iniciar sesión con email/contraseña
- Registrarse con datos completos
- Seleccionar preferencias de compra

### **AdminPanel** 👨‍💼
- **Productos**: Agregar, editar, eliminar
- **Pedidos**: Ver y cambiar estados
- **Usuarios**: Listar, promover a admin, eliminar

### **HomeScreen** 🏠
- Recomendaciones personalizadas
- Búsqueda de productos
- Ver solo tus categorías preferidas

### **ShopScreen** 🛒
- Todos los productos
- Filtro por categoría
- Búsqueda global

### **ProfileScreen** 👤
- Ver tu información personal
- Tus preferencias
- Cerrar sesión

---

## 🔧 USUARIOS DE PRUEBA

**Admin:**
- Email: `admin@test.com`
- Pass: `123456`
- Rol: Admin

**Usuario Normal:**
- Email: `user@test.com`
- Pass: `123456`
- Rol: User

---

## 🎮 COSAS QUE PUEDES HACER

### Como Admin:
```
✅ Agregar 100 productos diferentes
✅ Ver todos los pedidos de todos los usuarios
✅ Cambiar estado de pedidos: Pendiente → Entregado → Cancelado
✅ Ver quién compró qué
✅ Promover usuarios a admins
✅ Eliminar usuarios que no quieras
✅ Eliminar productos sin stock
```

### Como Usuario:
```
✅ Ver solo productos de tus categorías favoritas
✅ Buscar productos específicos
✅ Agregar al carrito
✅ Realizar pedidos
✅ Ver estado de mis pedidos
✅ Ver mi perfil completo
✅ Cambiar preferencias
```

---

## 📊 ESTRUCTURA DE DATOS

**En Firestore tienes 3 colecciones:**

1. **users** → Tu información y rol
2. **products** → Todos los productos disponibles
3. **orders** → Tus compras y su estado

---

## ❓ PREGUNTAS COMUNES

**P: ¿Cómo hago admin a alguien?**
A: Firebase → users → campo `role` → cambia a "admin"

**P: ¿Las imágenes no cargan?**
A: Usa URLs válidas, ej: `https://via.placeholder.com/200`

**P: ¿No aparece AdminPanel?**
A: Revisa que `role` sea "admin" (exactamente)

**P: ¿Cómo elimino un usuario?**
A: AdminPanel → Usuarios → Selecciona usuario → Eliminar

**P: ¿Dónde veo mis pedidos?**
A: HomeScreen (recomendaciones) → Mis Pedidos (en navbar)

---

## 📚 DOCUMENTACIÓN COMPLETA

Lee estos archivos en el proyecto:
1. `RESUMEN_IMPLEMENTACION.md` - Qué se hizo
2. `GUIA_NUEVAS_CARACTERISTICAS.md` - Cómo funciona todo
3. `INSTRUCCIONES_CONFIGURACION.md` - Paso a paso detallado

---

## 🎬 DEMO RÁPIDA (5 MIN)

1. Abre la app → Regístrate como usuario normal
2. Selecciona "Casual" y "Deportiva" como preferencias
3. HomeScreen mostrará recomendaciones de esas categorías
4. Ve a ShopScreen y busca un producto
5. Ábrelo, agrega al carrito
6. Realiza compra
7. Ve a "Mis Pedidos" y ¡verás el estado!

---

## 🚀 ¡LISTO PARA USAR!

Tu tienda está **100% funcional** y sin errores. 

**Solo falta que le agregues contenido (productos) y empieces a vender! 💰**

---

**¿Preguntas? Revisa los archivos MD en la carpeta del proyecto.** ✨
