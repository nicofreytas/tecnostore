import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import '../../services/api_service.dart';
import 'checkout_screen.dart'; 

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({Key? key}) : super(key: key);

  @override
  _CarritoScreenState createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final _api = ApiService();
  List _items = [];
  double _total = 0.0;
  bool _isLoading = true;

  final Color meliAmarillo = const Color.fromARGB(255, 49, 103, 219);
  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliVerdeEnvio = const Color(0xFF00A650);

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() async {
    try {
      final data = await _api.getCarrito();
      setState(() {
        _items = data['items'] ?? data['Items'] ?? [];
        _total = (data['total'] as num? ?? 0.0).toDouble();
        _isLoading = false;
      });
    } catch (e) {
      print("--- TECNOSTORE ERROR getCarrito: $e");
      setState(() => _isLoading = false);
    }
  }

  void _alterarCantidad(int productoId, int cantidadActual, bool esIncremento) async {
    int nuevaCantidad = esIncremento ? cantidadActual + 1 : cantidadActual - 1;

    if (nuevaCantidad < 1) {
      _removerItem(productoId);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final exito = await _api.actualizarCantidadCarrito(productoId, nuevaCantidad);
      if (exito) {
        _cargar(); 
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay más stock de este producto.')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cambiar cantidad: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  void _removerItem(int productoId) async {
    setState(() => _isLoading = true);
    try {
      final exito = await _api.eliminarItemCarrito(productoId);
      if (exito) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto removido con éxito.'), backgroundColor: Colors.black87),
        );
        _cargar();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al remover ítem: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat formatter = NumberFormat('#,###', 'es_AR');

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      appBar: AppBar(
        backgroundColor: meliAmarillo,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mi Carrito', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Tu carrito está vacío', style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(backgroundColor: meliAzul),
                        child: const Text('Buscar productos', style: TextStyle(color: Colors.white)),
                      )
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (ctx, i) {
                          final item = _items[i];
                          final int prodId = int.tryParse((item['productoId'] ?? item['ProductoId'] ?? 0).toString()) ?? 0;
                          final String nombre = item['nombre'] ?? item['Nombre'] ?? 'Componente';
                          final int cantidad = int.tryParse(item['cantidad'].toString()) ?? 1;
                          final double precioUnitario = double.tryParse(item['precioUnitario'].toString()) ?? 0.0;
                          final double subtotal = double.tryParse(item['subtotal'].toString()) ?? (precioUnitario * cantidad);
                          final String imagenUrl = item['imagenUrl'] ?? item['ImagenUrl'] ?? '';

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.black12, width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 70,
                                  height: 70,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: imagenUrl.isNotEmpty
                                      ? Image.network(imagenUrl, fit: BoxFit.contain)
                                      : const Icon(Icons.computer, color: Colors.grey, size: 40),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(nombre, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                      const SizedBox(height: 6),
                                      Text('Cant: $cantidad x \$${formatter.format(precioUnitario)}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Subtotal: \$${formatter.format(subtotal)}',
                                        style: TextStyle(color: meliVerdeEnvio, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                      onPressed: () => _removerItem(prodId),
                                      tooltip: 'Eliminar del carrito',
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _alterarCantidad(prodId, cantidad, false),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                                            child: const Icon(Icons.remove, size: 16, color: Colors.black87),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                          child: Text('$cantidad', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                        ),
                                        GestureDetector(
                                          onTap: () => _alterarCantidad(prodId, cantidad, true),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                                            child: const Icon(Icons.add, size: 16, color: Colors.black87),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
                      ),
                      child: SafeArea(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total de tu compra:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                                Text(
                                  '\$ ${formatter.format(_total)}',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: meliAzul,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CheckoutScreen(subtotalProductos: _total),
                                    ),
                                  );
                                }, 
                                child: const Text('Continuar compra', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
    );
  }
}