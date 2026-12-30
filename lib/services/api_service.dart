import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

class ApiService {

  // Se cambia al ejecutar: flutter run --dart-define=API_URL=http://TU_IP:5185/api
  // 10.0.2.2 es la PC vista desde el emulador de Android.
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:5185/api',
  );

  static final ApiService _instancia = ApiService._internal();

  factory ApiService() => _instancia;

  ApiService._internal();

  SharedPreferences? _prefs;

  Future<void> _initPrefs() async {

    _prefs ??= await SharedPreferences.getInstance();

  }

  String? get _token {

    return _prefs?.getString('tecnostore_token');

  }

  Future<void> guardarToken(String token) async {

    await _initPrefs();

    await _prefs?.setString('tecnostore_token', token.trim());


  }

  Future<void> guardarDatosUsuario(Map<String, dynamic> data) async {

    await _initPrefs();

    final String nombre = data['nombre'] ?? data['Nombre'] ?? 'Usuario';

    final String email = data['email'] ?? data['Email'] ?? 'sin_email@tecnostore.com';

    await _prefs?.setString('user_name', nombre.trim());

    await _prefs?.setString('user_email', email.trim());

  }

  Future<void> logout() async {

    await _initPrefs();

    await _prefs?.remove('tecnostore_token');

    await _prefs?.remove('user_name');

    await _prefs?.remove('user_email');

  }

  Map<String, String> _getHeaders() {

    final Map<String, String> headers = {

      'Content-Type': 'application/json; charset=UTF-8',

      'Accept': 'application/json',

    };

    final tokenActual = _token;

    if (tokenActual != null && tokenActual.isNotEmpty) {

      headers['Authorization'] = 'Bearer $tokenActual';

    }

    return headers;

  }

  Future<Map<String, dynamic>> login(String email, String password) async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Auth/login');

    try {

      final response = await http.post(

        url,

        headers: {'Content-Type': 'application/json; charset=UTF-8'},

        body: jsonEncode({'email': email, 'password': password}),

      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        String? tokenEncontrado = data['token'] ?? data['Token'] ?? data['jwt'] ?? data['Jwt'];

        if (tokenEncontrado != null) {

          await guardarToken(tokenEncontrado.toString());

          await guardarDatosUsuario(data);

        }

        return data;

      } else {

        throw Exception("Error en API: ${response.statusCode}");

      }

    } catch (e) {

      throw Exception("Error al intentar iniciar sesión: $e");

    }

  }

  Future<String> register(String nombre, String email, String password) async {

    final url = Uri.parse('$baseUrl/Auth/register');

    try {

      final response = await http.post(

        url,

        headers: {'Content-Type': 'application/json; charset=UTF-8'},

        body: jsonEncode({'nombre': nombre, 'email': email, 'password': password}),

      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        final data = jsonDecode(response.body);

        return data['mensaje'] ?? data['Mensaje'] ?? "Éxito";

      }

      throw Exception(response.body);

    } catch (e) {

      throw Exception("Error: $e");

    }

  }

  Future<bool> agregarAlCarrito(Map<String, dynamic> item) async {

    final url = Uri.parse('$baseUrl/Carrito/items');

    try {


      final response = await http.post(url, headers: _getHeaders(), body: jsonEncode(item));

      return response.statusCode == 200 || response.statusCode == 201;

    } catch (e) {

      throw Exception("Error al añadir producto al carrito: $e");

    }

  }

  Future<Map<String, dynamic>> getCarrito() async {

    final url = Uri.parse('$baseUrl/Carrito');

    try {

      final response = await http.get(url, headers: _getHeaders());

      if (response.statusCode == 200) {

        return jsonDecode(response.body) as Map<String, dynamic>;

      }

      throw Exception("Error al traer carrito: ${response.statusCode}");

    } catch (e) {

      throw Exception("Error getCarrito: $e");

    }

  }

  Future<bool> actualizarCantidadCarrito(int productoId, int nuevaCantidad) async {

    final url = Uri.parse('$baseUrl/Carrito/items/$productoId');

    try {


      final response = await http.put(

        url,

        headers: _getHeaders(),

        body: jsonEncode({'cantidad': nuevaCantidad}),

      );

      return response.statusCode == 200;

    } catch (e) {

      throw Exception("Error actualizarCantidadCarrito: $e");

    }

  }

  Future<bool> eliminarItemCarrito(int productoId) async {

    final url = Uri.parse('$baseUrl/Carrito/items/$productoId');

    try {


      final response = await http.delete(url, headers: _getHeaders());

      return response.statusCode == 200 || response.statusCode == 204;

    } catch (e) {

      throw Exception("Error eliminarItemCarrito: $e");

    }

  }

  Future<Map<String, dynamic>> generarOrden(Map<String, dynamic> datosEnvio) async {

    final url = Uri.parse('$baseUrl/Ordenes');

    try {

      final response = await http.post(

        url,

        headers: _getHeaders(),

        body: jsonEncode(datosEnvio)

      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        return jsonDecode(response.body) as Map<String, dynamic>;

      }

      throw Exception("Error de respuesta en OrdenesController: ${response.body}");

    } catch (e) {

      throw Exception("Error en orden de compra: $e");

    }

  }

  Future<Map<String, dynamic>> reintentarPagoOrden(int ordenId) async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Ordenes/$ordenId/reintentar-pago');

    try {

      final response = await http.post(url, headers: _getHeaders());

      if (response.statusCode == 200) {

        return jsonDecode(response.body) as Map<String, dynamic>;

      }

      throw Exception("Error de respuesta en reintento: ${response.body}");

    } catch (e) {

      throw Exception("Error al reintentar pago en ApiService: $e");

    }

  }

  Future<List<dynamic>> getProductosPublicos() async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Productos');

    try {

      final response = await http.get(url, headers: {

        'Content-Type': 'application/json; charset=UTF-8',

        'Accept': 'application/json',

      });

      if (response.statusCode == 200) {

        return jsonDecode(response.body) as List<dynamic>;

      } else {

        throw Exception("Error público: ${response.statusCode}");

      }

    } catch (e) {

      throw Exception("Error catálogo público: $e");

    }

  }

  Future<List<dynamic>> getHistorial() async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Ordenes');

    final response = await http.get(url, headers: _getHeaders());

    return jsonDecode(response.body) as List<dynamic>;

  }

  Future<List<dynamic>> getProductos() async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Admin/productos');

    final response = await http.get(url, headers: _getHeaders());

    return jsonDecode(response.body) as List<dynamic>;

  }

  Future<bool> crearProducto(Map<String, dynamic> p) async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Admin/productos');

    final response = await http.post(url, headers: _getHeaders(), body: jsonEncode(p));

    return response.statusCode == 200 || response.statusCode == 201;

  }

  Future<bool> editarProducto(int id, Map<String, dynamic> p) async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Admin/productos/$id');

    final response = await http.put(url, headers: _getHeaders(), body: jsonEncode(p));

    return response.statusCode == 200;

  }

  Future<bool> eliminarProducto(int id) async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Admin/productos/$id');

    try {


      final response = await http.delete(url, headers: _getHeaders());

      return response.statusCode == 200 || response.statusCode == 204;

    } catch (e) {

      throw Exception("Error eliminarProducto en ApiService: $e");

    }

  }

  Future<List<dynamic>> getOrdenes() async {

    await _initPrefs();

    final url = Uri.parse('$baseUrl/Admin/ordenes');

    try {

      final response = await http.get(url, headers: _getHeaders());

      if (response.statusCode == 200) {

        return jsonDecode(response.body) as List<dynamic>;

      }

      throw Exception("Error en panel de administración: ${response.statusCode}");

    } catch (e) {

      throw Exception("Error getOrdenes en ApiService: $e");

    }

  }

}