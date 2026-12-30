# TecnoStore

E-commerce móvil de hardware y periféricos: app en Flutter, API REST en ASP.NET Core, MySQL y pagos con Mercado Pago.

## Capturas

| Login | Catálogo | Categorías | Detalle | Menú |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/capturas/login.jpg" width="180" alt="Pantalla de inicio de sesión"> | <img src="docs/capturas/catalogo.jpg" width="180" alt="Catálogo con productos destacados"> | <img src="docs/capturas/categorias.jpg" width="180" alt="Productos filtrados por auriculares"> | <img src="docs/capturas/detalle.jpg" width="180" alt="Detalle de un producto"> | <img src="docs/capturas/menu.jpg" width="180" alt="Menú lateral de la app"> |

*Capturas de una versión anterior: algunos textos y precios pueden verse distintos en la actual.*

## Qué hace

**Cliente**
- Registro e inicio de sesión
- Catálogo, detalle de producto y carrito
- Checkout con Mercado Pago y reintento de pagos pendientes
- Historial de pedidos y comprobante en PDF por email

**Administrador**
- Alta, edición y baja de productos
- Listado de órdenes con búsqueda por número, cliente o DNI

## Tecnologías

| Parte | Tecnologías |
|---|---|
| App | Flutter, Dart |
| API | C#, ASP.NET Core, Entity Framework Core, Swagger |
| Base de datos | MySQL |
| Seguridad | JWT, BCrypt, roles |
| Integraciones | Mercado Pago, MailKit, QuestPDF |

## Cómo se confirma un pago

1. La API crea la orden como `pendiente` y le pide a Mercado Pago un link de pago.
2. El cliente paga y Mercado Pago avisa al webhook de la API.
3. El aviso solo trae un ID, así que la API consulta el estado real a Mercado Pago.
4. Si está aprobado y el monto alcanza, la orden pasa a `pago aprobado` y se descuenta el stock en la misma transacción.

El cambio de estado es un `UPDATE` que solo afecta órdenes pendientes. Si Mercado Pago repite el aviso, el stock no se descuenta dos veces. Si la base falla, el webhook responde 500 para que Mercado Pago reintente.

## Estructura

```
lib/                 App Flutter (pantallas y servicio de API)
TecnoStore2.Api/     API REST
database/schema.sql  Tablas y productos de ejemplo
docs/capturas/       Imágenes de este README
```

## Cómo ejecutarlo

Necesitás el SDK de .NET 10, Flutter y MySQL.

### 1. Base de datos

```bash
mysql -u root -p < database/schema.sql
```

### 2. API

Las claves no están en el repositorio. Se guardan en tu PC con `user-secrets`:

```bash
cd TecnoStore2.Api
dotnet user-secrets set "Jwt:Key" "una-clave-propia-de-32-caracteres-o-mas"
dotnet user-secrets set "MercadoPago:AccessToken" "TU_ACCESS_TOKEN"
dotnet user-secrets set "App:PublicUrl" "https://tu-url.ngrok-free.dev"
dotnet run
```

Swagger queda en `http://localhost:5185/swagger`.

`App:PublicUrl` es la dirección pública de la API, para que Mercado Pago pueda avisar del pago. En desarrollo: `ngrok http 5185`.

Opcionales:

| Clave | Para qué |
|---|---|
| `ConnectionStrings:DefaultConnection` | Si tu MySQL no usa `root` sin contraseña |
| `Email:User` y `Email:AppPassword` | Enviar el comprobante desde Gmail |
| `MercadoPago:TestPayerEmail` | Email del comprador de prueba |

### 3. App

```bash
flutter pub get
flutter run
```

Desde un celular, indicá la IP de tu PC:

```bash
flutter run --dart-define=API_URL=http://TU_IP:5185/api
```

### Usuario administrador

Registrate desde la app, ejecutá esto y volvé a iniciar sesión:

```sql
UPDATE usuario SET Rol = 'admin' WHERE Email = 'tu@email.com';
```

## Próximos pasos

- Validar la firma de los avisos de Mercado Pago
- Mover la lógica de los controladores a servicios
- Sumar tests de la API

## Autor

Nicolás Freytas · [Portfolio](https://nicofreytas.github.io/)
