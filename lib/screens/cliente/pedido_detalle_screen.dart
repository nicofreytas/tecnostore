import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../../services/api_service.dart';

class PedidoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> orden;

  const PedidoDetalleScreen({Key? key, required this.orden}) : super(key: key);

  @override
  State<PedidoDetalleScreen> createState() => _PedidoDetalleScreenState();
}

class _PedidoDetalleScreenState extends State<PedidoDetalleScreen> {
  bool _cargandoPago = false;

  Future<void> _reintentarPago() async {
    setState(() => _cargandoPago = true);
    try {
      final int ordenId = widget.orden['id'] ?? widget.orden['Id'];
      final respuesta = await ApiService().reintentarPagoOrden(ordenId);
      final String? initPoint = respuesta['initPoint'];

      if (initPoint != null && initPoint.isNotEmpty) {
        final Uri url = Uri.parse(initPoint);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          throw 'No se pudo abrir el link de Mercado Pago';
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar el pago: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _cargandoPago = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orden = widget.orden;
    final List<dynamic> items = orden['items'] ?? orden['Items'] ?? [];
    
    
    final String estadoRaw = (orden['estado'] ?? orden['Estado'] ?? 'pendiente').toString().toLowerCase().trim();
    final bool esPendiente = estadoRaw != 'pagada' && estadoRaw != 'aprobado' && estadoRaw != 'pago aprobado';

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: Text('Pedido #00${orden['id'] ?? orden['Id']}', style: const TextStyle(fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    esPendiente ? 'Pendiente de Pago' : 'Pago Aprobado',
                    style: TextStyle(
                      color: esPendiente ? Colors.orange.shade800 : const Color(0xFF00A650),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Importe Total: \$${orden['total'] ?? orden['Total']}', style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Destino y Facturación', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const Divider(),
                  Text('Dirección: ${orden['direccionEnvio'] ?? orden['DireccionEnvio'] ?? "No especificada"}'),
                  Text('Ciudad: ${orden['ciudad'] ?? orden['Ciudad'] ?? "Córdoba"} (CP: ${orden['codigoPostal'] ?? orden['CodigoPostal'] ?? ""})'),
                  const SizedBox(height: 4),
                  Text(
                    'DNI / CUIL: ${orden['dni'] ?? orden['Dni'] ?? "No registrado"}', 
                    style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500)
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Productos en la Orden', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const Divider(),
                  items.isEmpty 
                    ? const Text("No se adjuntaron detalles del producto.")
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, idx) {
                          final item = items[idx];
                          final prod = item['producto'] ?? item['Producto'] ?? {};
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${prod['nombre'] ?? prod['Nombre'] ?? 'Item'} (x${item['cantidad'] ?? item['Cantidad']})',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                Text('\$${item['precioUnitario'] ?? item['PrecioUnitario']}', style: TextStyle(color: Colors.grey.shade700)),
                              ],
                            ),
                          );
                        },
                      ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Costo Envío:'),
                      Text('\$${orden['costoEnvio'] ?? orden['CostoEnvio'] ?? "0"}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total General:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('\$${orden['total'] ?? orden['Total']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            
            if (esPendiente)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF009EE3), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  onPressed: _cargandoPago ? null : _reintentarPago,
                  child: _cargandoPago
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Pagar ahora con Mercado Pago',
                          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}