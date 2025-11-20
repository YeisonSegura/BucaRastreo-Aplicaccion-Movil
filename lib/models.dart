// ============================================================================
// MODELOS DE DATOS DE LA APLICACIÓN
// ============================================================================

class Usuario {
  final int id;
  final String nombres;
  final String? email;      // Del backend
  final String? correo;     // De database.dart
  final String? numeroDocumento; // De database.dart
  final String? telefono;
  final String? direccion;
  final String? ciudad;
  final String? password;   // De database.dart
  final String rol; // 'cliente', 'admin', 'vendedor'
  final int? vendedorId; // Solo para clientes

  Usuario({
    required this.id,
    required this.nombres,
    this.email,
    this.correo,
    this.numeroDocumento,
    this.telefono,
    this.direccion,
    this.ciudad,
    this.password,
    required this.rol,
    this.vendedorId,
  });

  // Getter para obtener email/correo de forma unificada
  String get emailAddress => email ?? correo ?? '';

  Usuario copyWith({
    String? nombres,
    String? email,
    String? correo,
    String? numeroDocumento,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? password,
    String? rol,
    int? vendedorId,
  }) {
    return Usuario(
      id: id,
      nombres: nombres ?? this.nombres,
      email: email ?? this.email,
      correo: correo ?? this.correo,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      password: password ?? this.password,
      rol: rol ?? this.rol,
      vendedorId: vendedorId ?? this.vendedorId,
    );
  }

  // Crear desde JSON del backend
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombres: json['nombre'] ?? json['nombres'] ?? '',
      email: json['email'],
      correo: json['correo'],
      numeroDocumento: json['numeroDocumento'],
      telefono: json['telefono'],
      direccion: json['direccion'],
      ciudad: json['ciudad'],
      password: json['password'],
      rol: json['rol'] ?? 'cliente',
      vendedorId: json['vendedor_asignado_id'] ?? json['vendedorId'],
    );
  }

  // Convertir a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombres,
      'email': email ?? correo,
      'telefono': telefono,
      'direccion': direccion,
      'ciudad': ciudad,
      'rol': rol,
      'vendedor_asignado_id': vendedorId,
    };
  }
}

class Pedido {
  final int id;
  final int clienteId;
  final String? clienteNombre;  // Nombre del cliente (opcional)
  final String? numeroGuia;  // Puede ser null si aún no se asigna
  final String? transportadora;  // Puede ser null si aún no se asigna
  final String? linkPedido;
  final String? linkFactura;
  final String estado;
  final DateTime fechaCreacion;
  final String? codigoQR;
  final bool entregaConfirmadaCliente;

  Pedido({
    required this.id,
    required this.clienteId,
    this.clienteNombre,
    this.numeroGuia,
    this.transportadora,
    this.linkPedido,
    this.linkFactura,
    required this.estado,
    required this.fechaCreacion,
    this.codigoQR,
    this.entregaConfirmadaCliente = false,
  });

  Pedido copyWith({
    String? clienteNombre,
    String? numeroGuia,
    String? transportadora,
    String? linkPedido,
    String? linkFactura,
    String? estado,
    String? codigoQR,
    bool? entregaConfirmadaCliente,
  }) {
    return Pedido(
      id: id,
      clienteId: clienteId,
      clienteNombre: clienteNombre ?? this.clienteNombre,
      numeroGuia: numeroGuia ?? this.numeroGuia,
      transportadora: transportadora ?? this.transportadora,
      linkPedido: linkPedido ?? this.linkPedido,
      linkFactura: linkFactura ?? this.linkFactura,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion,
      codigoQR: codigoQR ?? this.codigoQR,
      entregaConfirmadaCliente:
          entregaConfirmadaCliente ?? this.entregaConfirmadaCliente,
    );
  }

  // Helper para convertir int/bool de MySQL a bool de Dart
  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  // Crear desde JSON del backend
  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      clienteId: json['cliente_id'],
      clienteNombre: json['cliente_nombre'],  // Opcional, puede venir del backend
      numeroGuia: json['numero_guia'] ?? '',
      transportadora: json['transportadora_nombre'] ?? json['transportadora'] ?? 'Sin transportadora',
      linkPedido: json['link_pedido'],
      linkFactura: json['link_factura'],
      estado: json['estado_actual'] ?? 'pendiente',
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.parse(json['fecha_creacion'])
          : DateTime.now(),
      codigoQR: json['codigo_qr'],
      entregaConfirmadaCliente: _parseBool(json['confirmado_qr']),
    );
  }

  // Convertir a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'numero_guia': numeroGuia,
      'transportadora': transportadora,
      'link_pedido': linkPedido,
      'link_factura': linkFactura,
      'estado_actual': estado,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'codigo_qr': codigoQR,
      'confirmado_qr': entregaConfirmadaCliente,
    };
  }
}

// ============================================================================
// MODELOS PARA RASTREO DE PEDIDOS
// ============================================================================

class DatosRastreo {
  final String numeroGuia;
  final String transportadora;
  final String estadoActual;
  final List<CheckpointStatus> checkpoints;
  final String? mensajeError;
  final String? remesa;
  final String? bodegaOrigen;
  final String? fechaRecepcion;
  final String? ciudadDestino;
  final String? fechaLlegada;
  final String? lugarEntrega;
  final Map<String, dynamic>? datosAdicionales; // 🆕 NUEVO CAMPO

  DatosRastreo({
    required this.numeroGuia,
    required this.transportadora,
    required this.estadoActual,
    required this.checkpoints,
    this.mensajeError,
    this.remesa,
    this.bodegaOrigen,
    this.fechaRecepcion,
    this.ciudadDestino,
    this.fechaLlegada,
    this.lugarEntrega,
    this.datosAdicionales, // 🆕 NUEVO CAMPO
  });
}

class CheckpointStatus {
  final String name;
  final bool isActive;

  CheckpointStatus({
    required this.name,
    required this.isActive,
  });
}