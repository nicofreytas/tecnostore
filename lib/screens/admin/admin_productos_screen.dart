import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminProductosScreen extends StatefulWidget {
  const AdminProductosScreen({Key? key}) : super(key: key);

  @override
  _AdminProductosScreenState createState() => _AdminProductosScreenState();
}

class _AdminProductosScreenState extends State<AdminProductosScreen> {
  final _api = ApiService();
  List<dynamic> _productos = []; 
  List<dynamic> _productosFiltrados = []; 
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController(); 

  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliFondoGris = const Color(0xFFEBEBEB);

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _searchController.dispose(); 
    super.dispose();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final prods = await _api.getProductos();
      if (mounted) {
        setState(() {
          _productos = prods;
          _productosFiltrados = prods; 
          _isLoading = false;
        });
        
        _filtrar(_searchController.text);
      }
    } catch (e) {
      print("--- TECNOSTORE ERROR AL CARGAR LISTA: $e ---");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

 
  void _filtrar(String query) {
    if (query.isEmpty) {
      setState(() => _productosFiltrados = _productos);
      return;
    }

    final lowercaseQuery = query.toLowerCase();
    setState(() {
      _productosFiltrados = _productos.where((p) {
        final nombre = (p['nombre'] ?? p['Nombre'] ?? '').toString().toLowerCase();
        final categoria = (p['categoria'] ?? p['Categoria'] ?? '').toString().toLowerCase();
        final marca = (p['marca'] ?? p['Marca'] ?? '').toString().toLowerCase();

        return nombre.contains(lowercaseQuery) || 
               categoria.contains(lowercaseQuery) || 
               marca.contains(lowercaseQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: meliFondoGris, 
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text('Panel de Stock (ABM)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined), 
            tooltip: 'Órdenes de compra',
            onPressed: () => Navigator.pushNamed(context, '/admin/ordenes'),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.redAccent), 
            tooltip: 'Cerrar sesión',
            onPressed: () { 
              _api.logout(); 
              Navigator.pushReplacementNamed(context, '/login'); 
            }
          )
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
          : Column(
              children: [
                
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filtrar,
                    decoration: InputDecoration(
                      hintText: 'Buscar por producto, marca o categoría...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _filtrar('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _cargar,
                    color: meliAzul,
                    child: _productosFiltrados.isEmpty
                        ? const Center(child: Text('No se encontraron productos.'))
                        : ListView.builder(
                            itemCount: _productosFiltrados.length,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemBuilder: (ctx, i) {
                              final p = _productosFiltrados[i];
                              
                              final String nombre = p['nombre'] ?? p['Nombre'] ?? 'Sin nombre';
                              final int stock = p['stock'] ?? p['Stock'] ?? 0;
                              final double precio = double.tryParse((p['precio'] ?? p['Precio'] ?? 0).toString()) ?? 0.0;
                              final String imagen = p['imagenUrl'] ?? p['ImagenUrl'] ?? '';

                              return Container(
                                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.black12, width: 0.5),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  leading: Container(
                                    width: 45,
                                    height: 45,
                                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                                    child: imagen.isNotEmpty
                                        ? Image.network(
                                            imagen.startsWith('http') 
                                                ? 'https://api.allorigins.win/raw?url=${Uri.encodeComponent(imagen)}' 
                                                : imagen,
                                            fit: BoxFit.contain,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(Icons.broken_image_outlined, color: Colors.grey);
                                            },
                                          )
                                        : const Icon(Icons.computer, color: Colors.grey),
                                  ),
                                  title: Text(
                                    nombre,
                                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Stock: $stock',
                                          style: TextStyle(color: stock > 0 ? Colors.black54 : Colors.red, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(width: 14),
                                        Text('\$ ${precio.toStringAsFixed(2)}', style: TextStyle(color: meliAzul, fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(Icons.edit_note, color: meliAzul, size: 28), 
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context, 
                                        '/admin/producto-form', 
                                        arguments: p
                                      ).then((_) => _cargar());
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: meliAzul,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_shopping_cart),
        onPressed: () => Navigator.pushNamed(context, '/admin/producto-form').then((_) => _cargar()),
      ),
    );
  }
}