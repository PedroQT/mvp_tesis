import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  Future<void> _logout(BuildContext context) async {
    final authService = AuthService();
    try {
      await authService.logout();
    } catch (e) {
      // Si hay error, asegurarnos de limpiar de todos modos
      print('Error en logout: $e');
    }
    
    // Navegar al login y limpiar toda la pila de navegación
    if (context.mounted) {
      // Usar go con extra parámetro para forzar reemplazo completo
      context.go('/');
      
      // Mostrar confirmación
      Future.delayed(const Duration(milliseconds: 500), () {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Sesión cerrada correctamente'),
              backgroundColor: const Color(0xFF0047AB),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header elegante con gradiente
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF2A2A2A),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFDC143C),
                            const Color(0xFF8B0000),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDC143C).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.content_cut,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'BarberShop',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 3,
                      width: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFDC143C),
                            const Color(0xFF0047AB),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Menú items
          Expanded(
            child: Container(
              color: const Color(0xFFF5F5F0),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Text(
                      'MENÚ',
                      style: TextStyle(
                        color: Color(0xFF666666),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.photo_library,
                    title: 'Publicaciones',
                    route: '/publicaciones',
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFDC143C).withValues(alpha: 0.15),
                        const Color(0xFF8B0000).withValues(alpha: 0.15),
                      ],
                    ),
                    iconColor: const Color(0xFFDC143C),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.store,
                    title: 'Barberías',
                    route: '/barberias',
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0047AB).withValues(alpha: 0.15),
                        const Color(0xFF003080).withValues(alpha: 0.15),
                      ],
                    ),
                    iconColor: const Color(0xFF0047AB),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.person,
                    title: 'Barberos',
                    route: '/barberos',
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFDC143C).withValues(alpha: 0.15),
                        const Color(0xFF8B0000).withValues(alpha: 0.15),
                      ],
                    ),
                    iconColor: const Color(0xFFDC143C),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.event,
                    title: 'Reservas',
                    route: '/reservas',
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0047AB).withValues(alpha: 0.15),
                        const Color(0xFF003080).withValues(alpha: 0.15),
                      ],
                    ),
                    iconColor: const Color(0xFF0047AB),
                  ),
                ],
              ),
            ),
          ),
          
          // Logout section
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  // Ejecutar logout directamente sin cerrar el drawer primero
                  await _logout(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFDC143C).withValues(alpha: 0.15),
                              const Color(0xFF8B0000).withValues(alpha: 0.15),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.logout,
                          color: Color(0xFFDC143C),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          color: Color(0xFFDC143C),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
    required LinearGradient gradient,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            context.go(route);
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}