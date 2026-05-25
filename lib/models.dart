// ============================================================================
// MODELOS DE DATOS DE LA APLICACIÓN
// ============================================================================

class Usuario {
  final int id;
  final String nombres;
  final String? email; // Del backend
  final String? correo; // De database.dart
  final String? numeroDocumento; // De database.dart
  final String? telefono;
  final String? direccion;
  final String? ciudad;
  final String? password; // De database.dart
  final String rol; // 'cliente', 'admin', 'bodeguero'
  final int? bodegueroId; // Solo para clientes (bodeguero asignado)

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
    this.bodegueroId,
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
    int? bodegueroId,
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
      bodegueroId: bodegueroId ?? this.bodegueroId,
    );
  }

  // Crear desde JSON del backend
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombres: json['nombre'] ?? json['nombres'] ?? '',
      email: json['email'],
      correo: json['correo'],
      numeroDocumento: json['numero_documento'] ?? json['numeroDocumento'],
      telefono: json['telefono'],
      direccion: json['direccion'],
      ciudad: json['ciudad'],
      password: json['password'],
      rol: json['rol'] ?? 'cliente',
      bodegueroId: json['bodeguero_asignado_id'] ?? json['bodegueroId'],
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
      'bodeguero_asignado_id': bodegueroId,
    };
  }
}

class Pedido {
  final int id;
  final int clienteId;
  final String? clienteNombre; // Nombre del cliente (opcional)
  final String? numeroGuia; // Puede ser null si aún no se asigna
  final String? transportadora; // Puede ser null si aún no se asigna
  final String? linkPedido;
  final String? linkFactura;
  final String estado;
  final bool pedidoEntregado;
  final DateTime? fechaConfirmacionEntrega;
  final DateTime fechaCreacion;

  Pedido({
    required this.id,
    required this.clienteId,
    this.clienteNombre,
    this.numeroGuia,
    this.transportadora,
    this.linkPedido,
    this.linkFactura,
    required this.estado,
    this.pedidoEntregado = false,
    this.fechaConfirmacionEntrega,
    required this.fechaCreacion,
  });

  Pedido copyWith({
    String? clienteNombre,
    String? numeroGuia,
    String? transportadora,
    String? linkPedido,
    String? linkFactura,
    String? estado,
    bool? pedidoEntregado,
    DateTime? fechaConfirmacionEntrega,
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
      pedidoEntregado: pedidoEntregado ?? this.pedidoEntregado,
      fechaConfirmacionEntrega:
          fechaConfirmacionEntrega ?? this.fechaConfirmacionEntrega,
      fechaCreacion: fechaCreacion,
    );
  }

  // Crear desde JSON del backend
  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      clienteId: json['cliente_id'],
      clienteNombre:
          json['cliente_nombre'], // Opcional, puede venir del backend
      numeroGuia: json['numero_guia'] ?? '',
      transportadora:
          json['transportadora_nombre'] ??
          json['transportadora'] ??
          'Sin transportadora',
      linkPedido: json['link_pedido'],
      linkFactura: json['link_factura'],
      estado: json['estado_actual'] ?? 'pendiente',
      pedidoEntregado:
          (json['pedido_entregado'] == 1 || json['pedido_entregado'] == true),
      fechaConfirmacionEntrega: json['fecha_confirmacion_entrega'] != null
          ? DateTime.parse(json['fecha_confirmacion_entrega'])
          : null,
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.parse(json['fecha_creacion'])
          : DateTime.now(),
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
  final Map<String, dynamic>? datosAdicionales;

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
    this.datosAdicionales,
  });
}

class CheckpointStatus {
  final String name;
  final bool isActive;

  CheckpointStatus({required this.name, required this.isActive});
}
