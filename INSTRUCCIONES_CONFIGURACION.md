# 🔧 Instrucciones para Configuración Inicial

## Paso 1: Primer Admin (Manual)

### Método 1: Crear en Firestore Console (Recomendado)

1. Ve a [Firebase Console](https://console.firebase.google.com)
2. Selecciona tu proyecto
3. Ve a **Cloud Firestore**
4. Crea una nueva colección llamada **`users`**
5. Agrega un documento con estos campos:

```
uid: (debes copiar el UID del usuario de Authentication primero)
email: "admin@example.com"
fullName: "Administrador"
age: 30
dni: "12345678"
preferences: [] (array vacío)
role: "admin"
createdAt: (fecha actual)
```

### Método 2: Registrarse y Editar en Firestore

1. Abre la app y regístrate normalmente
2. Ve a Firestore → users → [tu_usuario]
3. Cambia el campo `role` de "user" a "admin"
4. Cierra sesión y vuelve a abrir la app
5. Verás el **AdminPanel** automáticamente

---

## Paso 2: Agregar Productos Iniciales

### A través del AdminPanel:

1. **Inicia sesión como Admin**
2. Ve a **AdminPanel → Productos**
3. Presiona **"Agregar Producto"**
4. Completa los campos:
   - **Nombre**: Ej: "Camiseta Casual"
   - **Categoría**: Ej: "Casual"
   - **Precio**: Ej: 29.99
   - **Descripción**: Ej: "Cómoda y transpirable"
   - **URL Imagen**: Ej: "https://via.placeholder.com/200"
   - **Stock**: Ej: 50

5. Presiona **"Guardar"**

### Categorías disponibles:
- Casual
- Deportiva
- Formal
- Premium
- Ofertas

### Ejemplo de URLs de imágenes para prueba:
```
https://via.placeholder.com/200x200?text=Producto
https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=200
https://images.unsplash.com/photo-1542272604-787c62002a9e?w=200
```

---

## Paso 3: Pruebas Iniciales

### Registrar un Usuario Normal:
1. Cierra sesión si estás como admin
2. Presiona **"¿No tienes cuenta? Regístrate"**
3. Completa:
   - Email: `user@test.com`
   - Contraseña: `123456`
   - Nombre: `Juan Test`
   - Edad: `25`
   - DNI: `87654321`
   - Preferencias: Selecciona "Casual" y "Deportiva"
4. Presiona **"Registrarse"**

### Verificar Recomendaciones:
1. Verás **HomeScreen** con productos de tus categorías preferidas
2. Busca productos por nombre
3. Abre un producto para ver detalles

### Realizar una Compra de Prueba:
1. En HomeScreen o ShopScreen, abre un producto
2. Selecciona cantidad
3. Presiona **"Agregar"**
4. Dirígete al carrito (ShopScreen→CartScreen)
5. Confirma la compra
6. Ve a **"Mis Pedidos"** para ver el estado

### Cambiar Estado de Pedido (como Admin):
1. Regresa a login como admin
2. Ve a **AdminPanel → Pedidos**
3. Expande un pedido
4. Presiona **"Entregado"**, **"Pendiente"** o **"Cancelado"**
5. Regresa como usuario y recarga **"Mis Pedidos"**

---

## 📊 Estructura de Datos de Prueba

### Usuario Admin:
```
Email: admin@test.com
Contraseña: 123456
Rol: admin
```

### Usuario Normal:
```
Email: user@test.com
Contraseña: 123456
Nombre: Juan Test
Edad: 25
DNI: 87654321
Preferencias: Casual, Deportiva
```

### Productos de Ejemplo:
```
1. Camiseta Casual
   - Categoría: Casual
   - Precio: $19.99
   - Stock: 50

2. Zapatillas Deportivas
   - Categoría: Deportiva
   - Precio: $79.99
   - Stock: 30

3. Pantalón Formal
   - Categoría: Formal
   - Precio: $49.99
   - Stock: 25
```

---

## 🐛 Solución de Problemas

### "No aparece AdminPanel al iniciar"
- ✅ Verifica que el campo `role` en Firestore sea exactamente **"admin"**
- ✅ Cierra sesión y vuelve a abrir la app

### "No aparecen productos en HomeScreen"
- ✅ Verifica que tengas productos en Firestore
- ✅ Revisa que la categoría del producto coincida con tus preferencias
- ✅ Intenta ir a **ShopScreen → Categoría "todas"**

### "Las imágenes no cargan"
- ✅ Verifica que la URL sea válida y accesible desde internet
- ✅ Prueba con: `https://via.placeholder.com/200x200?text=Test`

### "No se guardan los datos"
- ✅ Verifica que Firebase esté correctamente configurado
- ✅ Revisa en **Cloud Firestore** que la colección se creó
- ✅ Comprueba permisos en **Rules** (deben permitir lectura/escritura)

---

## 🔐 Reglas de Firestore Recomendadas

Para desarrollo (⚠️ NO USAR EN PRODUCCIÓN):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

Para producción (más seguro):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow read: if get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    match /products/{document=**} {
      allow read: if request.auth != null;
      allow write: if get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    match /orders/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

---

¡Listo! Tu tienda está configurada y lista para usar. 🚀
