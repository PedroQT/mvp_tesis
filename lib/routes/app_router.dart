import 'package:go_router/go_router.dart';
import '../views/barberia/barberia_list_view.dart';
import '../views/barberia/barberia_form_view.dart';
import '../views/usuario/usuario_list_view.dart';
import '../views/usuario/usuario_form_view.dart';
import '../views/login/login_view.dart';
import '../views/login/register_view.dart';
import '../views/reserva/reserva_list_view.dart';
import '../views/reserva/reserva_form_view.dart';
import '../views/publicacion/publicacion_list_view.dart';
import '../views/publicacion/publicacion_form_view.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Ruta de login
    GoRoute(
      path: '/',
      name: 'login',
      builder: (context, state) => const LoginView(),
    ),
    
    // Ruta de registro
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterView(),
    ),
    
    // ===== RUTAS DE PUBLICACIONES (PRINCIPAL DESPUÉS DEL LOGIN) =====
    // Lista de publicaciones
    GoRoute(
      path: '/publicaciones',
      name: 'publicaciones',
      builder: (context, state) => const PublicacionListView(),
    ),
    // Crear nueva publicación
    GoRoute(
      path: '/publicaciones/create',
      name: 'publicacion_create',
      builder: (context, state) => const PublicacionFormView(),
    ),
    // Editar publicación existente
    GoRoute(
      path: '/publicaciones/edit/:id',
      name: 'publicacion_edit',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return PublicacionFormView(id: id);
      },
    ),
    
    // ===== RUTAS DE BARBERÍAS =====
    // Lista de barberías
    GoRoute(
      path: '/barberias',
      name: 'barberias',
      builder: (context, state) => const BarberiaListView(),
    ),
    // Crear nueva barbería
    GoRoute(
      path: '/barberias/create',
      name: 'barberia_create',
      builder: (context, state) => const BarberiaFormView(),
    ),
    // Editar barbería existente
    GoRoute(
      path: '/barberias/edit/:id',
      name: 'barberia_edit',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return BarberiaFormView(id: id);
      },
    ),
    
    // ===== RUTAS DE BARBEROS (USUARIOS CON ROL BARBERO) =====
    // Lista de barberos
    GoRoute(
      path: '/barberos',
      name: 'barberos',
      builder: (context, state) => const UsuarioListView(),
    ),
    // Crear nuevo barbero
    GoRoute(
      path: '/barberos/create',
      name: 'barbero_create',
      builder: (context, state) => const UsuarioFormView(),
    ),
    // Editar barbero existente
    GoRoute(
      path: '/barberos/edit/:id',
      name: 'barbero_edit',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return UsuarioFormView(id: id);
      },
    ),
    
    // ===== RUTAS DE RESERVAS =====
    // Lista de reservas
    GoRoute(
      path: '/reservas',
      name: 'reservas',
      builder: (context, state) => const ReservaListView(),
    ),
    // Crear nueva reserva
    GoRoute(
      path: '/reservas/create',
      name: 'reserva_create',
      builder: (context, state) => const ReservaFormView(),
    ),
    // Editar reserva existente
    GoRoute(
      path: '/reservas/edit/:id',
      name: 'reserva_edit',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return ReservaFormView(id: id);
      },
    ),
  ],
);