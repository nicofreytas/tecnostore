import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckAuthScreen extends StatelessWidget {
  const CheckAuthScreen({Key? key}) : super(key: key);

  Future<bool> _verificarToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tecnostore_token');
    
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _verificarToken(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFEBEBEB),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3483FA)),
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          Future.microtask(() {
            Navigator.pushReplacementNamed(context, '/catalogo');
          });
          return const SizedBox.shrink();
        }

        Future.microtask(() {
          Navigator.pushReplacementNamed(context, '/login');
        });
        return const SizedBox.shrink();
      },
    );
  }
}