import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'auth_service.dart';

// ============================================================================
// SERVICIO API COMPLETO - SINCRONIZADO CON BACKEND
// ============================================================================

class ApiService {
  static const String baseUrl = 'https://trasnportadoras.onrender.com';

  // Singleton
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final AuthService _authService = AuthService();

  // Headers con autenticación
  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ============================================================================
  // PEDIDOS
  // ============================================================================

  // Obtener todos los pedidos (filtrados por rol en backend)
  Future<List<Pedido>> obtenerPedidos() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/pedidos'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        // ✅ CORREGIDO: Validar estructura de respuesta
        if (responseData['success'] != true) {
          print('⚠️ Backend no devolvió success: true');
          return [];
        }

        final List<dynamic> data = responseData['pedidos'] ?? [];
        print('📦 Datos de pedidos recibidos: ${data.length} pedidos');

        List<Pedido> pedidos = [];
        for (var i = 0; i < data.length; i++) {
          try {
            final pedido = Pedido.fromJson(data[i]);
            pedidos.add(pedido);
          } catch (e) {
            print('❌ Error al parsear pedido $i: $e');
          }
        }
        return pedidos;
      } else {
        print('❌ Error HTTP ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error en obtenerPedidos: $e');
      return [];
    }
  }

  // Obtener un pedido por ID
  Future<Pedido?> obtenerPedidoPorId(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/pedidos/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['pedido'] != null) {
          return Pedido.fromJson(data['pedido']);
        }
      }
      return null;
    } catch (e) {
      print('Error en obtenerPedidoPorId: $e');
      return null;
    }
  }

  // Crear un nuevo pedido
  Future<int?> crearPedido({
    required int clienteId,
    required String numeroGuia,
    required String transportadora,
    String? linkPedido,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/api/pedidos'),
        headers: headers,
        body: json.encode({
          'cliente_id': clienteId,
          'numero_guia': numeroGuia,
          'transportadora': transportadora,
          'link_pedido': linkPedido,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        // ✅ CORREGIDO: Validar success y existencia de pedido_id
        if (data['success'] == true && data['pedido_id'] != null) {
          return data['pedido_id'] as int;
        }
      }
      print('Error al crear pedido: ${response.body}');
      return null;
    } catch (e) {
      print('Error en crearPedido: $e');
      return null;
    }
  }

  // Actualizar estado de un pedido
  Future<bool> actualizarEstadoPedido({
    required int pedidoId,
    required String nuevoEstado,
    String? numeroGuia,
    String? transportadora,
    String? linkPedido,
    String? linkFactura,
    String? codigoQR,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{
        'nuevo_estado': nuevoEstado,
      };

      if (numeroGuia != null) body['numero_guia'] = numeroGuia;
      if (transportadora != null) body['transportadora'] = transportadora;
      if (linkPedido != null) body['link_pedido'] = linkPedido;
      if (linkFactura != null) body['link_factura'] = linkFactura;
      if (codigoQR != null) body['codigo_qr'] = codigoQR;

      final response = await http.put(
        Uri.parse('$baseUrl/api/pedidos/$pedidoId/estado'),
        headers: headers,
        body: json.encode(body),
      );

      // ✅ CORREGIDO: Validar el body de la respuesta
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en actualizarEstadoPedido: $e');
      return false;
    }
  }

  // ============================================================================
  // CÓDIGOS QR
  // ============================================================================

  // ✅ NUEVO: Listar todos los códigos QR
  Future<List<dynamic>> obtenerCodigosQR() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/qr'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['codigos'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error en obtenerCodigosQR: $e');
      return [];
    }
  }

  // ✅ NUEVO: Obtener QR por código
  Future<Map<String, dynamic>?> obtenerQRPorCodigo(String codigo) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/qr/codigo/$codigo'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error en obtenerQRPorCodigo: $e');
      return null;
    }
  }

  // Validar QR
  Future<Map<String, dynamic>?> validarQR(String codigoQR) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/api/qr/validar'),
        headers: headers,
        body: json.encode({'codigo_qr': codigoQR}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error en validarQR: $e');
      return null;
    }
  }

  // ============================================================================
  // USUARIOS
  // ============================================================================

  // Obtener usuario por ID
  Future<Usuario?> obtenerUsuarioPorId(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/usuarios/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return Usuario.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error en obtenerUsuarioPorId: $e');
      return null;
    }
  }

  // ✅ NUEVO: Crear usuario
  Future<int?> crearUsuario({
    required String nombre,
    required String email,
    required String password,
    required String rol,
    String? telefono,
    String? direccion,
    int? vendedorId,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/api/usuarios'),
        headers: headers,
        body: json.encode({
          'nombre': nombre,
          'email': email,
          'password': password,
          'rol': rol,
          'telefono': telefono,
          'direccion': direccion,
          'vendedor_id': vendedorId,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['usuario_id'];
        }
      }
      return null;
    } catch (e) {
      print('Error en crearUsuario: $e');
      return null;
    }
  }

  // ✅ NUEVO: Actualizar usuario
  Future<bool> actualizarUsuario({
    required int id,
    String? nombre,
    String? email,
    String? telefono,
    String? direccion,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = <String, dynamic>{};
      
      if (nombre != null) body['nombre'] = nombre;
      if (email != null) body['email'] = email;
      if (telefono != null) body['telefono'] = telefono;
      if (direccion != null) body['direccion'] = direccion;

      final response = await http.put(
        Uri.parse('$baseUrl/api/usuarios/$id'),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en actualizarUsuario: $e');
      return false;
    }
  }

  // ✅ NUEVO: Eliminar usuario (soft delete)
  Future<bool> eliminarUsuario(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/usuarios/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en eliminarUsuario: $e');
      return false;
    }
  }

  // ✅ NUEVO: Listar vendedores
  Future<List<Usuario>> obtenerVendedores() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/usuarios/vendedores/lista'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> vendedores = data['vendedores'] ?? [];
        return vendedores.map((json) => Usuario.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error en obtenerVendedores: $e');
      return [];
    }
  }

  // Obtener clientes de un vendedor
  Future<List<Usuario>> obtenerClientesVendedor(int vendedorId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/usuarios/vendedores/$vendedorId/clientes'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error en obtenerClientesVendedor: $e');
      return [];
    }
  }

  // Actualizar token FCM del usuario
  Future<bool> actualizarTokenFCM(int usuarioId, String token) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/api/usuarios/$usuarioId/fcm-token'),
        headers: headers,
        body: json.encode({'token_fcm': token}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en actualizarTokenFCM: $e');
      return false;
    }
  }

  // ============================================================================
  // ESTADOS DE PEDIDO
  // ============================================================================

  // ✅ NUEVO: Obtener estados de un pedido
  Future<List<dynamic>> obtenerEstadosPedido(int pedidoId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/estados-pedido/pedido/$pedidoId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['estados'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error en obtenerEstadosPedido: $e');
      return [];
    }
  }

  // ✅ NUEVO: Crear estado de pedido manualmente
  Future<bool> crearEstadoPedido({
    required int pedidoId,
    required String estado,
    String? comentarios,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/api/estados-pedido'),
        headers: headers,
        body: json.encode({
          'pedido_id': pedidoId,
          'estado': estado,
          'comentarios': comentarios,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en crearEstadoPedido: $e');
      return false;
    }
  }

  // ============================================================================
  // NOTIFICACIONES
  // ============================================================================

  // Obtener notificaciones de un usuario
  Future<List<dynamic>> obtenerNotificaciones(int usuarioId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/notificaciones/usuario/$usuarioId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['notificaciones'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error en obtenerNotificaciones: $e');
      return [];
    }
  }

  // Marcar notificación como leída
  Future<bool> marcarNotificacionLeida(int notificacionId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/api/notificaciones/$notificacionId/leer'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en marcarNotificacionLeida: $e');
      return false;
    }
  }

  // ✅ NUEVO: Marcar todas las notificaciones como leídas
  Future<bool> marcarTodasNotificacionesLeidas(int usuarioId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/api/notificaciones/usuario/$usuarioId/marcar-todas-leidas'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en marcarTodasNotificacionesLeidas: $e');
      return false;
    }
  }

  // ✅ NUEVO: Eliminar notificación
  Future<bool> eliminarNotificacion(int notificacionId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/notificaciones/$notificacionId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en eliminarNotificacion: $e');
      return false;
    }
  }

  // ✅ NUEVO: Eliminar notificaciones leídas
  Future<bool> eliminarNotificacionesLeidas(int usuarioId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/notificaciones/usuario/$usuarioId/eliminar-leidas'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error en eliminarNotificacionesLeidas: $e');
      return false;
    }
  }

  // ============================================================================
  // RASTREO
  // ============================================================================

  // ✅ CORREGIDO: Rastrear guía con POST (más confiable)
  Future<Map<String, dynamic>?> rastrearGuia(
    String numeroGuia, {
    String transportadora = 'copetran', // Por defecto Copetran
  }) async {
    try {
      print('🔍 Rastreando guía: $numeroGuia con transportadora: $transportadora');
      
      // Usar POST con transportadora incluida
      final response = await http.post(
        Uri.parse('$baseUrl/api/rastrear-guia'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'numeroGuia': numeroGuia,
          'transportadora': transportadora, // 🆕 Incluir transportadora
        }),
      ).timeout(
        const Duration(seconds: 25),
        onTimeout: () {
          throw Exception('Tiempo de espera agotado');
        },
      );

      print('📥 Respuesta del servidor: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Datos recibidos exitosamente');
        return data;
      } else if (response.statusCode == 404) {
        print('⚠️ Guía no encontrada');
        return {
          'success': false,
          'error': 'No se encontraron datos para esta guía',
        };
      } else {
        print('❌ Error del servidor: ${response.statusCode}');
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'error': errorData['error'] ?? 'Error al consultar la guía',
        };
      }
    } catch (e) {
      print('❌ Error en rastrearGuia: $e');
      return {
        'success': false,
        'error': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // ============================================================================
  // TRANSPORTADORAS
  // ============================================================================

  // ✅ NUEVO: Listar transportadoras
  Future<List<dynamic>> obtenerTransportadoras() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/transportadoras'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['transportadoras'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error en obtenerTransportadoras: $e');
      return [];
    }
  }

  // ✅ NUEVO: Crear transportadora
  Future<int?> crearTransportadora({
    required String nombre,
    String? urlRastreo,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/api/transportadoras'),
        headers: headers,
        body: json.encode({
          'nombre': nombre,
          'url_rastreo': urlRastreo,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['transportadora_id'];
        }
      }
      return null;
    } catch (e) {
      print('Error en crearTransportadora: $e');
      return null;
    }
  }

  // ============================================================================
  // ESTADÍSTICAS
  // ============================================================================

  // Obtener estadísticas admin
  Future<Map<String, dynamic>?> obtenerEstadisticasAdmin() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/admin'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error en obtenerEstadisticasAdmin: $e');
      return null;
    }
  }

  // Obtener estadísticas vendedor
  Future<Map<String, dynamic>?> obtenerEstadisticasVendedor(int vendedorId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/vendedor/$vendedorId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error en obtenerEstadisticasVendedor: $e');
      return null;
    }
  }
}