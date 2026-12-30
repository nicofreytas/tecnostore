import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminOrdenesScreen extends StatefulWidget {
  const AdminOrdenesScreen({Key? key}) : super(key: key);

  @override
  _AdminOrdenesScreenState createState() => _AdminOrdenesScreenState();
}

class _AdminOrdenesScreenState extends State<AdminOrdenesScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _ordenes = [];
  List<dynamic> _ordenesFiltradas = []; 
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController(); 

  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliFondoGris = const Color(0xFFEBEBEB);

  @override
  void initState() {
    super.initState();
    _cargarOrdenes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _cargarOrdenes() async {
    setState(() => _isLoading = true);
    try {
      final lista = await _api.getOrdenes();
      setState(() {
        _ordenes = lista;
        _ordenesFiltradas = lista; 
        _isLoading = false;
      });
      _filtrarOrdenes(_searchController.text);
    } catch (e) {
      setState(() => _isLoading = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error de acceso a órdenes: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _filtrarOrdenes(String query) {
    if (query.isEmpty) {
      setState(() => _ordenesFiltradas = _ordenes);
      return;
    }

    final lowercaseQuery = query.toLowerCase();
    setState(() {
      _ordenesFiltradas = _ordenes.where((o) {
        final id = (o['id'] ?? o['Id'] ?? '').toString().toLowerCase();
        final cliente = (o['cliente'] ?? o['Cliente'] ?? '').toString().toLowerCase();
        final dni = (o['dni'] ?? o['Dni'] ?? '').toString().toLowerCase();

        return id.contains(lowercaseQuery) ||
               cliente.contains(lowercaseQuery) ||
               dni.contains(lowercaseQuery);
      }).toList();
    });
  }

  Map<String, dynamic> _obtenerEstiloEstado(String? estadoRaw) {
    final est = (estadoRaw ?? 'pendiente').toString().toLowerCase().trim();
    
    if (est == 'pago aprobado' || est == 'pagada' || est == 'pago approved') {
      return {
        'texto': 'PAGO APROBADO',
        'colorFondo': const Color(0xFFE8F5E9), 
        'colorTexto': const Color(0xFF2E7D32),  
      };
    } else if (est == 'entregado') {
      return {
        'texto': 'ENTREGADO',
        'colorFondo': Colors.blue.shade50,
        'colorTexto': Colors.blue.shade800,
      };
    } else {
      return {
        'texto': 'PENDIENTE DE PAGO',
        'colorFondo': const Color(0xFFFFF3E0), 
        'colorTexto': const Color(0xFFE65100), 
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: meliFondoGris,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text('Órdenes de Compra', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filtrarOrdenes,
                    decoration: InputDecoration(
                      hintText: 'Buscar por N° orden, cliente o DNI...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _filtrarOrdenes('');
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
                    onRefresh: () async => _cargarOrdenes(),
                    child: _ordenesFiltradas.isEmpty
                        ? const Center(child: Text('No se encontraron órdenes.'))
                        : ListView.builder(
                            itemCount: _ordenesFiltradas.length,
                            padding: const EdgeInsets.all(12),
                            itemBuilder: (context, index) {
                              final o = _ordenesFiltradas[index];
                              
                              
                              final estilo = _obtenerEstiloEstado(o['estado'] ?? o['Estado']);

                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.black12, width: 0.5),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Orden #${o['id'] ?? o['Id']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: estilo['colorFondo'],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            estilo['texto'],
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: estilo['colorTexto'],
                                              fontWeight: FontWeight.bold
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                    const Divider(height: 20),
                                    Text('Cliente: ${o['cliente']} (${o['email']})', style: const TextStyle(color: Colors.black87)),
                                    const SizedBox(height: 4),
                                    Text('Destino: ${o['direccionEnvio'] ?? o['DireccionEnvio']}, ${o['ciudad'] ?? o['Ciudad']}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.badge_outlined, size: 16, color: Colors.black54),
                                        const SizedBox(width: 4),
                                        Text(
                                          'DNI / CUIL: ${o['dni'] ?? o['Dni'] ?? "No registrado"}',
                                          style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500)
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Total facturado:', style: TextStyle(fontWeight: FontWeight.w500)),
                                        Text('\$ ${o['total'] ?? o['Total']}', style: TextStyle(color: meliAzul, fontWeight: FontWeight.bold, fontSize: 16)),
                                      ],
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}