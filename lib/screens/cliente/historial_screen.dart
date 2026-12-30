import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  _HistorialScreenState createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _api = ApiService();
  List _ordenes = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() async {
    final data = await _api.getHistorial();
    setState(() => _ordenes = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Pedidos')),
      body: ListView.builder(
        itemCount: _ordenes.length,
        itemBuilder: (ctx, i) {
          final o = _ordenes[i];
          return Card(
            child: ListTile(
              title: Text('Orden #${o['id']} - ${o['estado'].toUpperCase()}'),
              subtitle: Text('Fecha: ${o['fechaCreacion']}'),
              trailing: Text('\$${o['total']}'),
            ),
          );
        },
      ),
    );
  }
}