import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'pedido_detalle_screen.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({Key? key}) : super(key: key);

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  late Future<List<dynamic>> _futurePedidos;

  @override
  void initState() {
    super.initState();
    _futurePedidos = ApiService().getHistorial(); 
  }

  
  Future<void> _refrescarPedidos() async {
    setState(() {
      _futurePedidos = ApiService().getHistorial();
    });
  }

  String formatarFecha(String? fechaRaw) {
    if (fechaRaw == null) return "Reciente";
    try {
      DateTime fecha = DateTime.parse(fechaRaw);
      return "${fecha.day} de ${_obtenerMesNombre(fecha.month)}";
    } catch (_) {
      return "Reciente";
    }
  }

  String _obtenerMesNombre(int mes) {
    const meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    return meses[mes - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text('Mis compras', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
      ),
      
      body: RefreshIndicator(
        color: const Color(0xFF00A650),
        onRefresh: _refrescarPedidos,
        child: FutureBuilder<List<dynamic>>(
          future: _futurePedidos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF00A650)));
            }
            
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Error al conectar con TecnoStore: ${snapshot.error}', 
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        const Text('Todavía no compraste nada', style: TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              );
            }

            final pedidosReales = snapshot.data!;

            return ListView.builder(
              // 🚀 OBLIGATORIO: Permite estirar para refrescar siempre
              physics: const AlwaysScrollableScrollPhysics(), 
              itemCount: pedidosReales.length,
              itemBuilder: (context, index) {
                final orden = pedidosReales[index];
                
                
                final String estadoRaw = (orden['estado'] ?? orden['Estado'] ?? 'pendiente').toString().toLowerCase().trim();
                final bool esPagada = estadoRaw == 'pagada' || estadoRaw == 'aprobado' || estadoRaw == 'pago aprobado';
                
                final String textoEstado = esPagada ? 'Pago Aprobado' : 'Pendiente de pago';
                final Color colorEstado = esPagada ? const Color(0xFF00A650) : Colors.orange.shade800;

                final List<dynamic> itemsOrden = orden['items'] ?? orden['Items'] ?? [];
                
                String nombreProducto = "Pedido TecnoStore";
                if (itemsOrden.isNotEmpty && itemsOrden[0]['producto'] != null) {
                  nombreProducto = itemsOrden[0]['producto']['nombre'] ?? 'Producto';
                  if (itemsOrden.length > 1) {
                    nombreProducto += " (y ${itemsOrden.length - 1} más)";
                  }
                }

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PedidoDetalleScreen(orden: orden),
                      ),
                    ).then((_) {
                      
                      _refrescarPedidos();
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.black12, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          textoEstado,
                          style: TextStyle(color: colorEstado, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          'Pedido n° 00${orden['id'] ?? orden['Id']} - ${formatarFecha(orden['fechaCreacion'] ?? orden['FechaCreacion'])}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        const Divider(height: 24),
                        
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.computer, color: Colors.grey),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nombreProducto,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$ ${orden['total'] ?? orden['Total']}',
                                    style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400])
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}