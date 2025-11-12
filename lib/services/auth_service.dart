import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/usuario.dart';

class AuthService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const _secureStorage = FlutterSecureStorage();

  // Registro de usuario (crear en Firestore)
  Future<Map<String, dynamic>> register({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
    String? fotoPerfil,
    String tipoCuenta = 'Gratis',
    String rol = 'Cliente',
  }) async {
    try {
      // Verificar si el correo ya existe
      final querySnapshot = await _firestore
          .collection('usuarios')
          .where('correo', isEqualTo: email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'El correo ya está en uso',
        };
      }

      // Crear nuevo documento con ID autogenerado
      final docRef = _firestore.collection('usuarios').doc();
      final uid = docRef.id;

      final usuario = Usuario(
        id: uid,
        nombre: nombre,
        correo: email,
        telefono: telefono,
        fotoPerfil: fotoPerfil ?? '',
        tipoCuenta: tipoCuenta,
        contrasena: password, // En producción deberías encriptar esto
        rol: rol,
      );

      await docRef.set(usuario.toMap());

      return {
        'success': true,
        'message': 'Usuario registrado correctamente',
        'user': usuario.toMap(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al registrar usuario: $e',
      };
    }
  }

  // Login (verificar credenciales en Firestore)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Buscar usuario por correo
      final querySnapshot = await _firestore
          .collection('usuarios')
          .where('correo', isEqualTo: email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      final doc = querySnapshot.docs.first;
      final usuario = Usuario.fromMap(doc.id, doc.data());

      // Verificar contraseña
      if (usuario.contrasena != password) {
        return {
          'success': false,
          'message': 'Contraseña incorrecta',
        };
      }

      // Guardar datos no sensibles
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('uid', usuario.id);
      await prefs.setString('name', usuario.nombre);
      await prefs.setString('email', usuario.correo);
      await prefs.setString('rol', usuario.rol);
      await prefs.setString('tipoCuenta', usuario.tipoCuenta);

      // Guardar token simple (el ID del usuario)
      await _secureStorage.write(key: 'access_token', value: usuario.id);

      return {
        'success': true,
        'message': 'Inicio de sesión exitoso',
        'user': usuario.toMap(),
        'token': usuario.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al iniciar sesión: $e',
      };
    }
  }

  // Obtener datos no sensibles
  Future<Map<String, String?>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'uid': prefs.getString('uid'),
      'name': prefs.getString('name'),
      'email': prefs.getString('email'),
      'rol': prefs.getString('rol'),
      'tipoCuenta': prefs.getString('tipoCuenta'),
    };
  }

  // Verificar si hay token
  Future<bool> hasToken() async {
    final token = await _secureStorage.read(key: 'access_token');
    return token != null && token.isNotEmpty;
  }

  // Verificar si el usuario está autenticado
  Future<bool> isAuthenticated() async {
    return await hasToken();
  }

  // Cerrar sesión
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('uid');
      await prefs.remove('name');
      await prefs.remove('email');
      await prefs.remove('rol');
      await prefs.remove('tipoCuenta');
      await _secureStorage.delete(key: 'access_token');
    } catch (e) {
      rethrow;
    }
  }
}
