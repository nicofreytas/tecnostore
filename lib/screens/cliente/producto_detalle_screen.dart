import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; 
import '../../services/api_service.dart';

class ProductoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> producto;

  const ProductoDetalleScreen({Key? key, required this.producto}) : super(key: key);

  @override
  _ProductoDetalleScreenState createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchCtrl = TextEditingController();

  String _nombreUsuario = "Cargando...";
  String _emailUsuario = "---";
  
  List<dynamic> _productosRelacionados = [];
  bool _loadingRelacionados = true;

  final Color meliAmarillo = const Color.fromARGB(255, 49, 103, 219); 
  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliVerdeEnvio = const Color(0xFF00A650);

  @override
  void initState() {
    super.initState();
    _cargarDatosPerfil();
    _cargarRelacionados(); 
  }

  void _cargarDatosPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nombreUsuario = prefs.getString('user_name') ?? 'Usuario';
      _emailUsuario = prefs.getString('user_email') ?? 'sin_email@tecnostore.com';
    });
  }


  void _cargarRelacionados() async {
    try {
      final todos = await _api.getProductosPublicos();
      final String categoriaActual = (widget.producto['categoria'] ?? '').toString().toLowerCase().trim();
      final int idActual = int.tryParse((widget.producto['id'] ?? widget.producto['Id'] ?? 0).toString()) ?? 0;

      setState(() {
        _productosRelacionados = todos.where((p) {
          final String cat = (p['categoria'] ?? '').toString().toLowerCase().trim();
          final int idProd = int.tryParse((p['id'] ?? p['Id'] ?? 0).toString()) ?? 0;
          final bool estaActivo = p['activo'] ?? true;

          
          return cat == categoriaActual && idProd != idActual && estaActivo;
        }).toList();
        _loadingRelacionados = false;
      });
    } catch (e) {
      print("--- TECNOSTORE ERROR al cargar relacionados: $e");
      setState(() => _loadingRelacionados = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final String nombre = p['nombre'] ?? p['Nombre'] ?? 'Componente de PC';
    final double precioRaw = double.tryParse((p['precio'] ?? p['Precio'] ?? 0).toString()) ?? 0.0;
    final String descripcion = p['descripcion'] ?? p['Descripcion'] ?? 'Sin descripción disponible por el momento.';
    final String imagenUrl = p['imagenUrl'] ?? p['ImagenUrl'] ?? '';
    final String marca = p['marca'] ?? p['Marca'] ?? 'Genérico';

    final NumberFormat formatter = NumberFormat('#,###', 'es_AR');
    final String precioFormateado = formatter.format(precioRaw);

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: meliAmarillo),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.grey, size: 40),
                ),
                accountName: Text('Hola, $_nombreUsuario', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                accountEmail: Text(_emailUsuario, style: const TextStyle(color: Colors.black54)),
              ),
              ListTile(
                leading: Icon(Icons.shopping_bag_outlined, color: meliAzul),
                title: const Text('Mis pedidos', style: TextStyle(fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/mis-pedidos');
                },
              ),
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: meliAzul),
                title: const Text('Nosotros', style: TextStyle(fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/nosotros');
                },
              ),
              ListTile(
                leading: Icon(Icons.home_outlined, color: meliAzul),
                title: const Text('Volver al catálogo', style: TextStyle(fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamedAndRemoveUntil(context, '/catalogo', (route) => false);
                },
              ),
              const Divider(),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
                title: const Text('Cerrar sesión', style: TextStyle(fontSize: 16, color: Colors.redAccent, fontWeight: FontWeight.w500)),
                onTap: () async {
                  await _api.logout();
                  if (mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: meliAmarillo,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pushNamedAndRemoveUntil(context, '/catalogo', (route) => false, arguments: value.trim());
              }
            },
            decoration: const InputDecoration(
              hintText: 'Buscar componentes, periféricos y más...',
              hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87),
            onPressed: () => Navigator.pushNamed(context, '/carrito'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 12.0),
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Volver al listado', style: TextStyle(fontSize: 14)),
                style: TextButton.styleFrom(foregroundColor: meliAzul),
              ),
            ),
            Container(
              color: Colors.white,
              width: double.infinity,
              height: 300,
              padding: const EdgeInsets.all(24),
              child: imagenUrl.isNotEmpty
                  ? Image.network(imagenUrl, fit: BoxFit.contain)
                  : Container(
                      color: Colors.grey[100],
                      child: const Icon(Icons.computer, size: 80, color: Colors.grey),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w400, color: Colors.black87, height: 1.3)),
                  if (marca.trim().toLowerCase() != 'genérico' && marca.trim().toLowerCase() != 'generico') ...[
                    const SizedBox(height: 6),
                    Text('Marca: $marca', style: const TextStyle(color: Colors.blueGrey, fontSize: 14, fontWeight: FontWeight.w500)),
                  ],
                  const SizedBox(height: 12),
                  Text('\$ $precioFormateado', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300, color: Colors.black87)),
                  const SizedBox(height: 6),
                  Text('Envíos a todo el país', style: TextStyle(color: meliVerdeEnvio, fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: meliAzul,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Agregando a TecnoStore...'), duration: Duration(milliseconds: 500)),
                        );
                        try {
                          final Map<String, dynamic> itemCarrito = {
                            'productoId': int.tryParse((p['id'] ?? p['Id'] ?? 0).toString()) ?? 0,
                            'cantidad': 1,
                            'precioUnitario': precioRaw
                          };

                          final exito = await _api.agregarAlCarrito(itemCarrito);

                          if (exito && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('¡$nombre agregado con éxito! 🛒'),
                                backgroundColor: meliVerdeEnvio,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Error al conectar con el servidor.'), backgroundColor: Colors.redAccent),
                            );
                          }
                        }
                      },
                      child: const Text('Agregar al carrito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Descripción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 12),
                  Text(descripcion, style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4)),
                ],
              ),
            ),
            
            
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      'Productos relacionados',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _loadingRelacionados
                      ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
                      : _productosRelacionados.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Text('No hay otros productos disponibles en esta categoría.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            )
                          : SizedBox(
                              height: 175,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                itemCount: _productosRelacionados.length,
                                itemBuilder: (context, index) {
                                  final rel = _productosRelacionados[index];
                                  final String rNombre = rel['nombre'] ?? 'Componente';
                                  final double rPrecio = double.tryParse((rel['precio'] ?? 0).toString()) ?? 0.0;
                                  final String rImg = rel['imagenUrl'] ?? '';

                                  return GestureDetector(
                                    onTap: () {
                                      // Navegamos al mismo detalle pero con el nuevo hardware elegido
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProductoDetalleScreen(producto: rel),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 130,
                                      margin: const EdgeInsets.symmetric(horizontal: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.black12, width: 0.5),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              width: double.infinity,
                                              child: rImg.isNotEmpty
                                                  ? Image.network(rImg, fit: BoxFit.contain)
                                                  : const Icon(Icons.computer, color: Colors.grey),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                            child: Text(
                                              rNombre,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.1),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              '\$ ${formatter.format(rPrecio)}',
                                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}