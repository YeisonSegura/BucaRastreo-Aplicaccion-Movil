import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'auth_service.dart';

// ============================================================================
// SERVICIO API PARA TODAS LAS LLAMADAS AL BACKEND
// ============================================================================

class ApiService {
  static const String baseUrl = 'http://10.10.1.243:3000';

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
        final List<dynamic> data = responseData['pedidos'] ?? [];
        print('📦 Datos de pedidos recibidos: ${data.length} pedidos');

        // Parsear cada pedido con manejo de errores
        List<Pedido> pedidos = [];
        for (var i = 0; i < data.length; i++) {
          try {
            print('Parseando pedido $i: ${data[i]}');
            final pedido = Pedido.fromJson(data[i]);
            pedidos.add(pedido);
            print('✅ Pedido $i parseado correctamente');
          } catch (e) {
            print('❌ Error al parsear pedido $i: $e');
            print('Datos del pedido que falló: ${data[i]}');
          }
        }
        return pedidos;
      } else {
        throw Exception('Error al obtener pedidos: ${response.statusCode}');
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
        // El backend devuelve { success: true, pedido: {...}, estados: [...] }
        if (data['success'] == true && data['pedido'] != null) {
          return Pedido.fromJson(data['pedido']);
        }
        return null;
      } else {
        return null;
      }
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
        return data['pedido_id'];
      } else {
        print('Error al crear pedido: ${response.body}');
        return null;
      }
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

      return response.statusCode == 200;
    } catch (e) {
      print('Error en actualizarEstadoPedido: $e');
      return false;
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
      } else {
        return null;
      }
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
      } else {
        return null;
      }
    } catch (e) {
      print('Error en obtenerUsuarioPorId: $e');
      return null;
    }
  }

  // Obtener clientes de un vendedor
  Future<List<Usuario>> obtenerClientesVendedor(int vendedorId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/vendedores/$vendedorId/clientes'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        return [];
      }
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
  // NOTIFICACIONES
  // ============================================================================

  // Obtener notificaciones de un usuario
  Future<List<dynamic>> obtenerNotificaciones(int usuarioId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/notificaciones/$usuarioId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return [];
      }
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

  // ============================================================================
  // RASTREO
  // ============================================================================

  // Rastrear guía
  Future<Map<String, dynamic>?> rastrearGuia(String numeroGuia) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/rastrear-guia/$numeroGuia'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Error en rastrearGuia: $e');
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
      } else {
        return null;
      }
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
      } else {
        return null;
      }
    } catch (e) {
      print('Error en obtenerEstadisticasVendedor: $e');
      return null;
    }
  }
}
