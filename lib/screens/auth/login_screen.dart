import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isLoading = false;
  bool _obscureText = true;

  final Color meliAzul = const Color(0xFF3483FA);
  final Color meliAmarillo = const Color(0xFFFFF159);
  final Color meliFondoGris = const Color(0xFFEBEBEB);

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _intentarLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> respuesta = await _api.login(
        _emailCtrl.text.trim(),
        _passwordCtrl.text.trim(),
      );

      if (context.mounted) {
        final bool tieneToken = respuesta.containsKey('token') || 
                               respuesta.containsKey('Token') || 
                               respuesta.containsKey('jwt') || 
                               respuesta.containsKey('Jwt');

        if (tieneToken) {
          final String rol = (respuesta['rol'] ?? respuesta['Rol'] ?? 'cliente').toString().toLowerCase();
          final String nombre = respuesta['nombre'] ?? respuesta['Nombre'] ?? 'Usuario';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡Bienvenido, $nombre!'), 
              backgroundColor: Colors.green
            ),
          );

          if (rol == 'admin') {
            Navigator.pushReplacementNamed(context, '/admin/productos');
          } else {
            Navigator.pushReplacementNamed(context, '/catalogo');
          }

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: El servidor no devolvió una sesión válida.'), 
              backgroundColor: Colors.redAccent
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de ingreso: ${e.toString().replaceAll('Exception: ', '')}'), 
            backgroundColor: Colors.redAccent
          ),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: meliFondoGris,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(meliAzul)))
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'TecnoStore',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: meliAzul, letterSpacing: 1),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black12, width: 0.5),
                        ),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'E-mail o usuario',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) => v!.isEmpty ? 'Ingresá tu correo' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscureText,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _obscureText = !_obscureText),
                                ),
                              ),
                              validator: (v) => v!.isEmpty ? 'Ingresá tu contraseña' : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: meliAzul,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          onPressed: _intentarLogin,
                          child: const Text('Iniciar sesión', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/registro'),
                        child: Text('Crear una cuenta nueva', style: TextStyle(color: meliAzul)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}