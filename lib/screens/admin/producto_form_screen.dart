import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ProductoFormScreen extends StatefulWidget {
  final Map<String, dynamic>? producto; 

  const ProductoFormScreen({Key? key, this.producto}) : super(key: key);

  @override
  _ProductoFormScreenState createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos de texto del Hardware
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _marcaCtrl = TextEditingController();
  final TextEditingController _categoriaCtrl = TextEditingController();
  final TextEditingController _precioCtrl = TextEditingController();
  final TextEditingController _stockCtrl = TextEditingController();
  final TextEditingController _imagenCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    
    if (widget.producto != null) {
      final p = widget.producto!;
      _nombreCtrl.text = (p['nombre'] ?? p['Nombre'] ?? '').toString();
      _marcaCtrl.text = (p['marca'] ?? p['Marca'] ?? '').toString();
      _categoriaCtrl.text = (p['categoria'] ?? p['Categoria'] ?? '').toString();
      _precioCtrl.text = (p['precio'] ?? p['Precio'] ?? '').toString();
      _stockCtrl.text = (p['stock'] ?? p['Stock'] ?? '').toString();
      _imagenCtrl.text = (p['imagenUrl'] ?? p['ImagenUrl'] ?? '').toString();
      _descCtrl.text = (p['descripcion'] ?? p['Descripcion'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _marcaCtrl.dispose();
    _categoriaCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _imagenCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  
  void _confirmarEliminacion(int id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar Producto?'),
        content: Text('¿Estás seguro de que querés borrar definitivamente "$nombre"? Esta operación no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx); 
              setState(() => _isSaving = true);
              try {
                final exito = await _api.eliminarProducto(id);
                if (exito && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Componente eliminado correctamente'), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context); 
                }
              } catch (e) {
                setState(() => _isSaving = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al borrar: $e'), backgroundColor: Colors.redAccent),
                  );
                }
              }
            },
            child: const Text('Confirmar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final payload = {
      'nombre': _nombreCtrl.text.trim(),
      'marca': _marcaCtrl.text.trim(),
      'categoria': _categoriaCtrl.text.trim(),
      'precio': double.tryParse(_precioCtrl.text.trim()) ?? 0.0,
      'stock': int.tryParse(_stockCtrl.text.trim()) ?? 0,
      'imagenUrl': _imagenCtrl.text.trim(),
      'descripcion': _descCtrl.text.trim(),
      'activo': widget.producto?['activo'] ?? widget.producto?['Activo'] ?? true,
    };

    try {
      bool exito;
      if (widget.producto != null) {
        final id = int.parse((widget.producto!['id'] ?? widget.producto!['Id']).toString());
        exito = await _api.editarProducto(id, payload);
      } else {
        exito = await _api.crearProducto(payload);
      }

      if (exito && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.producto != null ? '¡Modificado con éxito!' : '¡Producto creado con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool esEdicion = widget.producto != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Componente' : 'Nuevo Componente'),
        actions: [
          
          if (esEdicion)
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 28),
              tooltip: 'Eliminar de base de datos',
              onPressed: () {
                final id = int.parse((widget.producto!['id'] ?? widget.producto!['Id']).toString());
                final nombre = (widget.producto!['nombre'] ?? widget.producto!['Nombre'] ?? '').toString();
                _confirmarEliminacion(id, nombre);
              },
            ),
        ],
      ),
      
      body: _isSaving
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF0000))))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nombreCtrl,
                      decoration: const InputDecoration(labelText: 'Nombre del Producto *'),
                      validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _marcaCtrl,
                            decoration: const InputDecoration(labelText: 'Marca *'),
                            validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _categoriaCtrl,
                            decoration: const InputDecoration(labelText: 'Categoría *'),
                            validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _precioCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Precio (\$) *'),
                            validator: (v) => double.tryParse(v ?? '') == null ? 'Número inválido' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _stockCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Stock Inicial *'),
                            validator: (v) => int.tryParse(v ?? '') == null ? 'Entero inválido' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _imagenCtrl,
                      decoration: const InputDecoration(labelText: 'URL de la Imagen (Opcional)'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Descripción del hardware...'),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _guardar,
                        child: Text(
                          esEdicion ? 'GUARDAR CAMBIOS' : 'CREAR COMPONENTE',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 14, 99, 209)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}