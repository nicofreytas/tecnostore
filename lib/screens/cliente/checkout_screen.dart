import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  final double subtotalProductos;

  const CheckoutScreen({Key? key, required this.subtotalProductos}) : super(key: key);

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _dirCtrl = TextEditingController();
  final _ciuCtrl = TextEditingController();
  final _cpCtrl = TextEditingController();
  final _dniCtrl = TextEditingController(); 
  final _api = ApiService();
  bool _isProcessing = false;

  // Costo unificado con C#
  final double _costoEnvio = 2500.00;

  @override
  void dispose() {
    _dirCtrl.dispose();
    _ciuCtrl.dispose();
    _cpCtrl.dispose();
    _dniCtrl.dispose();
    super.dispose();
  }

  void _pagar() async {
    if (_dirCtrl.text.isEmpty || _ciuCtrl.text.isEmpty || _cpCtrl.text.isEmpty || _dniCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos obligatorios.')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final res = await _api.generarOrden({
        'direccionEnvio': _dirCtrl.text.trim(),
        'ciudad': _ciuCtrl.text.trim(),
        'codigoPostal': _cpCtrl.text.trim(),
        'dni': _dniCtrl.text.trim(), 
      });
      
      await launchUrl(Uri.parse(res['initPoint']), mode: LaunchMode.externalApplication);
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat formatter = NumberFormat('#,###', 'es_AR');
    final double totalGeneral = widget.subtotalProductos + _costoEnvio;

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB), 
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text('Datos de Envío y Facturación', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: Column(
                  children: [
                    TextField(controller: _dirCtrl, decoration: const InputDecoration(labelText: 'Dirección (Ej: Av. Colón 1234)', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: _ciuCtrl, decoration: const InputDecoration(labelText: 'Ciudad (Ej: Córdoba)', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: _cpCtrl, decoration: const InputDecoration(labelText: 'C.P. (Ej: 5000)', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 12),
                    TextField(controller: _dniCtrl, decoration: const InputDecoration(labelText: 'DNI / CUIL del destinatario', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumen de Costos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal componentes:', style: TextStyle(color: Colors.black54)),
                        Text('\$ ${formatter.format(widget.subtotalProductos)}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Costo de envío:', style: TextStyle(color: Colors.black54)),
                        Text('\$ ${formatter.format(_costoEnvio)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Final:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('\$ ${formatter.format(totalGeneral)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00A650))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 💳 Ejecutor
              _isProcessing 
                ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3483FA)))) 
                : SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009EE3), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _pagar, 
                      child: const Text('IR A MERCADO PAGO 💳', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15))
                    ),
                  )
            ],
          ),
        ),
      ),
    );
  }
}