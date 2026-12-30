import 'package:flutter/material.dart';

class NosotrosScreen extends StatelessWidget {
  const NosotrosScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    const Color colorPrincipal = Color(0xFF3483FA); 
    const Color colorTextoGris = Color(0xFF666666); 
    const Color colorTextoCuerpo = Color(0xFF212121); 

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre Nosotros'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            
            
            Image.asset(
              'assets/logo.png', 
              height: 100,               
              fit: BoxFit.contain,       
            ),
            
            const SizedBox(height: 24),
            const Text(
              'TecnoStore',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            const Text(
              'E-Commerce de Componentes Gamer',
              style: TextStyle(color: colorTextoGris, fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const Divider(height: 40),
            const Text(
              'Nuestra Misión',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: colorPrincipal),
            ),
            const SizedBox(height: 12),
            const Text(
              'Somos un equipo apasionado por el hardware y gaming en Córdoba, Argentina. Nos dedicamos a seleccionar y distribuir los mejores componentes de PC, periféricos de alto rendimiento y notebooks del mercado, garantizando envíos rápidos y la mejor atención para potenciar tu setup.',
              style: TextStyle(fontSize: 15, height: 1.6, color: colorTextoCuerpo),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            const Text(
              '¿Por qué elegirnos?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: colorPrincipal),
            ),
            const SizedBox(height: 16),
            _buildItemBeneficio(Icons.local_shipping_outlined, 'Envíos a todo el país.', colorPrincipal),
            _buildItemBeneficio(Icons.verified_user_outlined, 'Garantía oficial en todos los componentes.', colorPrincipal),
            _buildItemBeneficio(Icons.support_agent_rounded, 'Soporte técnico especializado post-venta.', colorPrincipal),
            
            
            const Divider(height: 40),
            const Text(
              'Contactanos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: colorPrincipal),
            ),
            const SizedBox(height: 16),
            _buildItemBeneficio(Icons.phone_android_rounded, '+54 351 3989143', colorPrincipal),
            _buildItemBeneficio(Icons.mail_outline_rounded, 'TecnoStoreConsultas@gmail.com', colorPrincipal),
            
            const SizedBox(height: 40),
            const Text(
              'Versión 1.0.0',
              style: TextStyle(color: colorTextoGris, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildItemBeneficio(IconData icono, String texto, Color colorIcono) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icono, color: colorIcono, size: 24), 
          const SizedBox(width: 14),
          Expanded(
            child: Text(texto, style: const TextStyle(fontSize: 14, color: Colors.black87)),
          ),
        ],
      ),
    );
  }
}