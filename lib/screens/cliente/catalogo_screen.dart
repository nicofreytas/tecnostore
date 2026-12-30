import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; 
import '../../services/api_service.dart';
import 'producto_detalle_screen.dart'; 

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({Key? key}) : super(key: key);

  @override
  _CatalogoScreenState createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _productos = [];
  bool _isLoading = true;
  
  String? _categoriaPadreSeleccionada;
  String? _subcategoriaSeleccionada;

  String _criterioOrden = 'relevancia';

  String _nombreUsuario = "Cargando...";
  String _emailUsuario = "---";

  final TextEditingController _searchCtrl = TextEditingController();
  String _textoBusqueda = "";

  final Color meliAmarillo = const Color.fromARGB(255, 49, 103, 219);
  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliFondoGris = const Color(0xFFEBEBEB);
  final Color meliVerdeEnvio = const Color(0xFF00A650);

  final List<Map<String, dynamic>> _categoriasPrincipales = [
    {
      'nombre': 'Componentes de PC', 
      'icono': Icons.developer_board_rounded,
      'subcategorias': [
        'Procesadores', 'Placas de video', 'Memorias RAM (Notebook)', 'Memorias RAM (PC)', 
        'Almacenamiento (SSD)', 'Almacenamiento (HDD)', 'Fuentes de Alimentacion', 
        'Motherboard (AMD)', 'Motherboard (INTEL)', 'Refrigeracion'
      ]
    },
    { 'nombre': 'Notebooks', 'icono': Icons.laptop, 'subcategorias': <String>[] },
    { 'nombre': 'Monitores', 'icono': Icons.monitor, 'subcategorias': <String>[] },
    { 'nombre': 'Gabinetes', 'icono': Icons.check_box_outline_blank_rounded, 'subcategorias': <String>[] },
    {
      'nombre': 'Periféricos', 
      'icono': Icons.mouse,
      'subcategorias': [
        'Mouse', 'Teclados', 'Auriculares', 'Mousepads', 'Joysticks', 'Microfonos', 'Webcams'
      ]
    },
  ];

  @override
  void initState() {
    super.initState();
    _cargarDatosPerfil(); 
    _cargarProductos();

    Future.microtask(() {
      final String? queryBuscada = ModalRoute.of(context)?.settings.arguments as String?;
      if (queryBuscada != null && queryBuscada.isNotEmpty) {
        setState(() {
          _searchCtrl.text = queryBuscada;
          _textoBusqueda = queryBuscada.toLowerCase();
        });
      }
    });

    _searchCtrl.addListener(() {
      setState(() {
        _textoBusqueda = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose(); 
    super.dispose();
  }

  void _cargarDatosPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nombreUsuario = prefs.getString('user_name') ?? 'Usuario';
      _emailUsuario = prefs.getString('user_email') ?? 'sin_email@tecnostore.com';
    });
  }

  void _cargarProductos() async {
    setState(() => _isLoading = true);
    try {
      final productos = await _api.getProductosPublicos();
      print("--- TECNOSTORE DEBUG: Productos recibidos desde la API ---");
      print(productos);
      
      setState(() {
        _productos = productos;
        _isLoading = false;
      });
    } catch (e) {
      print("--- TECNOSTORE ERROR al traer productos: $e");
      setState(() => _isLoading = false);
    }
  }

  void _mostrarModalOrdenamiento() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Ordenar por',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.star_border_rounded, color: _criterioOrden == 'relevancia' ? meliAzul : Colors.grey),
                title: Text('Relevancia', style: TextStyle(fontWeight: _criterioOrden == 'relevancia' ? FontWeight.bold : FontWeight.normal)),
                trailing: _criterioOrden == 'relevancia' ? Icon(Icons.check, color: meliAzul) : null,
                onTap: () {
                  setState(() => _criterioOrden = 'relevancia');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.arrow_downward_rounded, color: _criterioOrden == 'menor_precio' ? meliAzul : Colors.grey),
                title: Text('Menor precio', style: TextStyle(fontWeight: _criterioOrden == 'menor_precio' ? FontWeight.bold : FontWeight.normal)),
                trailing: _criterioOrden == 'menor_precio' ? Icon(Icons.check, color: meliAzul) : null,
                onTap: () {
                  setState(() => _criterioOrden = 'menor_precio');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.arrow_upward_rounded, color: _criterioOrden == 'mayor_precio' ? meliAzul : Colors.grey),
                title: Text('Mayor precio', style: TextStyle(fontWeight: _criterioOrden == 'mayor_precio' ? FontWeight.bold : FontWeight.normal)),
                trailing: _criterioOrden == 'mayor_precio' ? Icon(Icons.check, color: meliAzul) : null,
                onTap: () {
                  setState(() => _criterioOrden = 'mayor_precio');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Filtrado base de productos
    final productosFiltrados = _productos.where((p) {
      final String nombreProducto = (p['nombre'] ?? p['Nombre'] ?? '').toString().toLowerCase();
      final String descripcionProducto = (p['descripcion'] ?? p['Descripcion'] ?? '').toString().toLowerCase();
      final String marcaProducto = (p['marca'] ?? p['Marca'] ?? '').toString().toLowerCase();
      final String catProducto = (p['categoria'] ?? '').toString().trim().toLowerCase();
      final bool estaActivo = p['activo'] ?? true;
      final String estado = (p['estado'] ?? '').toString().toLowerCase();

      if (!estaActivo || estado == 'inactivo') return false;

      if (_textoBusqueda.isNotEmpty) {
        bool coincideTexto = nombreProducto.contains(_textoBusqueda) || 
                             descripcionProducto.contains(_textoBusqueda) ||
                             marcaProducto.contains(_textoBusqueda);
        if (!coincideTexto) return false; 
      }

      if (_categoriaPadreSeleccionada == null) return true;
      
      if (_subcategoriaSeleccionada != null) {
        return catProducto == _subcategoriaSeleccionada!.trim().toLowerCase();
      }
      
      final padreActual = _categoriasPrincipales.firstWhere(
        (c) => c['nombre'] == _categoriaPadreSeleccionada
      );
      final List<String> subs = List<String>.from(padreActual['subcategorias']);
      
      if (subs.isEmpty) {
        return catProducto == _categoriaPadreSeleccionada!.trim().toLowerCase();
      } else {
        return subs.any((s) => s.trim().toLowerCase() == catProducto);
      }
    }).toList();

    // 2. Aplicación de la lógica de ordenamiento por precio en tiempo real
    if (_criterioOrden == 'menor_precio') {
      productosFiltrados.sort((a, b) {
        double precioA = double.tryParse((a['precio'] ?? a['Precio'] ?? 0).toString()) ?? 0.0;
        double precioB = double.tryParse((b['precio'] ?? b['Precio'] ?? 0).toString()) ?? 0.0;
        return precioA.compareTo(precioB);
      });
    } else if (_criterioOrden == 'mayor_precio') {
      productosFiltrados.sort((a, b) {
        double precioA = double.tryParse((a['precio'] ?? a['Precio'] ?? 0).toString()) ?? 0.0;
        double precioB = double.tryParse((b['precio'] ?? b['Precio'] ?? 0).toString()) ?? 0.0;
        return precioB.compareTo(precioA);
      });
    }

    return Scaffold(
      backgroundColor: meliFondoGris,
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: meliAmarillo),
                // 🚀 MODIFICADO: Totalmente cuadrado, sin CircleAvatar ni fondos blancos de fondo
                currentAccountPicture: Container(
                  color: Colors.transparent,
                  child: Image.asset(
                    'assets/logo_app.png',
                    fit: BoxFit.contain,
                  ),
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
            // 🚀 CORREGIDO: Solucionado el error de compilación cambiando a Colors.black12
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar componentes, periféricos y más...',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _textoBusqueda.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                      onPressed: () => _searchCtrl.clear(),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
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
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
          : RefreshIndicator(
              onRefresh: () async { _cargarProductos(); },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(), 
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_textoBusqueda.isEmpty)
                      Container(
                        width: double.infinity,
                        height: 140,
                        margin: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: const DecorationImage(
                            image: NetworkImage('https://assets.spartangeek.com/cc/Ryzen-5000-G-precio.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          alignment: Alignment.bottomLeft,
                          child: const Text(
                            'ESPECIAL COMPONENTES DE PC\nHasta 6 cuotas sin interés!',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, height: 1.2),
                          ),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Text('Categorías', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black54)),
                        ),
                        if (_categoriaPadreSeleccionada != null || _searchCtrl.text.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _categoriaPadreSeleccionada = null;
                                _subcategoriaSeleccionada = null;
                                _searchCtrl.clear(); 
                              });
                            },
                            child: Text('Ver todas', style: TextStyle(color: meliAzul, fontSize: 13)),
                          ),
                      ],
                    ),
                    SizedBox(
                      height: 95,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _categoriasPrincipales.length,
                        itemBuilder: (context, index) {
                          final cat = _categoriasPrincipales[index];
                          final bool esSeleccionada = _categoriaPadreSeleccionada == cat['nombre'];

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _categoriaPadreSeleccionada = esSeleccionada ? null : cat['nombre'];
                                  _subcategoriaSeleccionada = null; 
                                });
                              },
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    child: CircleAvatar(
                                      radius: 26,
                                      backgroundColor: esSeleccionada ? meliAzul : Colors.white,
                                      child: Icon(cat['icono'], color: esSeleccionada ? Colors.white : meliAzul, size: 24),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    cat['nombre'],
                                    style: TextStyle(
                                      fontSize: 11, 
                                      color: esSeleccionada ? meliAzul : Colors.black87, 
                                      fontWeight: esSeleccionada ? FontWeight.bold : FontWeight.w500
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (_categoriaPadreSeleccionada != null) ...[
                      (() {
                        final categoriaActual = _categoriasPrincipales.firstWhere((element) => element['nombre'] == _categoriaPadreSeleccionada);
                        final List<String> subLista = List<String>.from(categoriaActual['subcategorias']);
                        
                        if (subLista.isNotEmpty) {
                          return SizedBox(
                            height: 45,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              children: subLista.map((sub) {
                                final bool esSubSeleccionada = _subcategoriaSeleccionada == sub;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: FilterChip(
                                    label: Text(sub, style: TextStyle(fontSize: 12, color: esSubSeleccionada ? Colors.white : Colors.black87)),
                                    selected: esSubSeleccionada,
                                    selectedColor: meliAzul,
                                    checkmarkColor: Colors.white,
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.black12)),
                                    onSelected: (bool selected) {
                                      setState(() { _subcategoriaSeleccionada = selected ? sub : null; });
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }()),
                    ],
                    
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, top: 16.0, right: 16.0, bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _searchCtrl.text.isNotEmpty
                                  ? 'Buscando: "${_searchCtrl.text}"'
                                  : _subcategoriaSeleccionada != null 
                                      ? 'Resultados en $_subcategoriaSeleccionada'
                                      : _categoriaPadreSeleccionada != null 
                                          ? 'Modelos de $_categoriaPadreSeleccionada'
                                          : 'Productos destacados',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black87),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ActionChip(
                            avatar: Icon(
                              _criterioOrden == 'relevancia' ? Icons.sort_rounded : Icons.filter_list_rounded,
                              size: 16,
                              color: meliAzul,
                            ),
                            label: Text(
                              _criterioOrden == 'relevancia' 
                                  ? 'Ordenar' 
                                  : _criterioOrden == 'menor_precio' 
                                      ? 'Menor precio' 
                                      : 'Mayor precio',
                              style: TextStyle(fontSize: 12, color: meliAzul, fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: meliAzul.withOpacity(0.3)),
                            ),
                            onPressed: _mostrarModalOrdenamiento,
                          ),
                        ],
                      ),
                    ),
                    
                    productosFiltrados.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  _searchCtrl.text.isNotEmpty 
                                      ? 'No encontramos ningún componente que coincida con tu búsqueda.'
                                      : 'No hay stock disponible o cargado en esta sección.', 
                                  style: TextStyle(color: Colors.grey[600], fontSize: 14), 
                                  textAlign: TextAlign.center
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: productosFiltrados.length,
                            itemBuilder: (context, index) {
                              final p = productosFiltrados[index];
                              
                              final double precioRaw = double.tryParse((p['precio'] ?? 0).toString()) ?? 0.0;
                              final NumberFormat formatter = NumberFormat('#,###', 'es_AR');
                              final String precioFormateado = formatter.format(precioRaw);

                              return InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProductoDetalleScreen(producto: p),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.black12, width: 0.5),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 110,
                                        height: 110,
                                        padding: const EdgeInsets.all(8),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: p['imagenUrl'] != null && p['imagenUrl'].toString().isNotEmpty
                                              ? Image.network(p['imagenUrl'], fit: BoxFit.contain)
                                              : Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(Icons.computer, color: Colors.grey, size: 35),
                                                ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p['nombre'] ?? 'Componente de PC',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.2),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '\$ $precioFormateado',
                                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Envíos a todo el país',
                                                style: TextStyle(color: meliVerdeEnvio, fontSize: 12, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}