import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';

// ==========================================
// ADMIN/VENDEDOR: PANTALLA DE ACTUALIZACIÓN DE ESTADO
// ==========================================

class StatusUpdateScreen extends StatefulWidget {
  final int pedidoId;
  final Usuario? usuario; // Para verificar si es admin
  const StatusUpdateScreen({required this.pedidoId, this.usuario, super.key});

  @override
  State<StatusUpdateScreen> createState() => _StatusUpdateScreenState();
}

class _StatusUpdateScreenState extends State<StatusUpdateScreen> {
  Pedido? _pedido;
  String? _currentStatus;
  TextEditingController? _linkFacturaController;
  TextEditingController? _guideNumberController;
  TextEditingController? _codigoQRController;
  TextEditingController? _linkPedidoController;

  String? _selectedTransporter;
  // Estados del backend (deben coincidir exactamente con la BD)
  final List<String> statusOptions = [
    'pendiente',
    'recibido',
    'en_proceso',
    'facturado',
    'entregado_transportadora',
    'en_transito',
    'entregado_cliente',
    'confirmado_qr',
  ];

  final List<String> _transporterOptions = [
    'Copetran',
    'Cotrasmagdalena',
    'Trasmoralar',
  ];

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _cargarPedido();
  }

  Future<void> _cargarPedido() async {
    setState(() {
      _isLoading = true;
    });

    final apiService = ApiService();
    final pedido = await apiService.obtenerPedidoPorId(widget.pedidoId);

    if (pedido == null) {
      // Si no existe, crear uno temporal (esto no debería pasar)
      setState(() {
        _pedido = Pedido(
          id: widget.pedidoId,
          clienteId: 0,
          numeroGuia: '',
          transportadora: 'Copetran',
          estado: 'pendiente',
          fechaCreacion: DateTime.now(),
        );
        _currentStatus = _pedido!.estado;
        _linkFacturaController = TextEditingController(text: _pedido!.linkFactura ?? '');
        _linkPedidoController = TextEditingController(text: _pedido!.linkPedido ?? '');
        _guideNumberController = TextEditingController(text: _pedido!.numeroGuia);
        _codigoQRController = TextEditingController(text: _pedido!.codigoQR ?? '');
        // Validar que la transportadora esté en la lista de opciones
        _selectedTransporter = _transporterOptions.contains(_pedido!.transportadora)
            ? _pedido!.transportadora
            : null;
        _isLoading = false;
      });
    } else {
      // Si el pedido no tiene el nombre del cliente, cargarlo
      Pedido pedidoConNombre = pedido;
      if (pedido.clienteNombre == null || pedido.clienteNombre!.isEmpty) {
        final cliente = await apiService.obtenerUsuarioPorId(pedido.clienteId);
        if (cliente != null) {
          pedidoConNombre = pedido.copyWith(clienteNombre: cliente.nombres);
        }
      }

      setState(() {
        _pedido = pedidoConNombre;
        _currentStatus = _pedido!.estado;
        _linkFacturaController = TextEditingController(text: _pedido!.linkFactura ?? '');
        _linkPedidoController = TextEditingController(text: _pedido!.linkPedido ?? '');
        _guideNumberController = TextEditingController(text: _pedido!.numeroGuia);
        _codigoQRController = TextEditingController(text: _pedido!.codigoQR ?? '');
        // Validar que la transportadora esté en la lista de opciones
        _selectedTransporter = (_pedido!.transportadora != null &&
                                 _transporterOptions.contains(_pedido!.transportadora))
            ? _pedido!.transportadora
            : null;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _linkFacturaController?.dispose();
    _linkPedidoController?.dispose();
    _guideNumberController?.dispose();
    _codigoQRController?.dispose();
    super.dispose();
  }

  void _actualizarPedido() async {
    // Prevenir múltiples clicks
    if (_isSaving) return;
    if (_pedido == null || _currentStatus == null) return;

    // Verificar si es admin
    if (widget.usuario != null && widget.usuario!.rol != 'admin') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solo el administrador puede actualizar el estado de los pedidos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validar número de guía y transportadora SOLO si se está pasando a "entregado_transportadora" o posterior
    final estadosQueRequierenGuia = ['entregado_transportadora', 'en_transito', 'entregado_cliente', 'confirmado_qr'];

    if (estadosQueRequierenGuia.contains(_currentStatus)) {
      if (_guideNumberController == null || _guideNumberController!.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El número de guía es obligatorio para este estado'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (_selectedTransporter == null || _selectedTransporter!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecciona una transportadora para este estado'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final apiService = ApiService();

      // Actualizar pedido con todos los datos
      // NOTA: El código QR NO se envía, se genera automáticamente en el backend
      final exito = await apiService.actualizarEstadoPedido(
        pedidoId: widget.pedidoId,
        nuevoEstado: _currentStatus!,
        numeroGuia: _guideNumberController?.text.trim(),
        transportadora: _selectedTransporter,
        linkPedido: _linkPedidoController?.text.trim().isEmpty ?? true
            ? null
            : _linkPedidoController!.text.trim(),
        linkFactura: _linkFacturaController?.text.trim().isEmpty ?? true
            ? null
            : _linkFacturaController!.text.trim(),
        // codigoQR se genera automáticamente en el backend, no se envía
      );

      if (mounted) {
        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exito
                ? 'Pedido #${widget.pedidoId} actualizado a $_currentStatus correctamente'
                : 'Error al actualizar el pedido. Intenta nuevamente.'),
            backgroundColor: exito ? successColor : Colors.red,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );

        // Si fue exitoso, recargar el pedido
        if (exito) {
          await _cargarPedido();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<String> _obtenerEstadosPermitidos() {
    if (_pedido == null) return ['pendiente'];

    final indiceActual = statusOptions.indexOf(_pedido!.estado);

    // Si el estado actual no está en la lista o es un estado final
    if (indiceActual == -1 ||
        _pedido!.estado == 'entregado_cliente' ||
        _pedido!.estado == 'confirmado_qr') {
      return [_pedido!.estado];
    }

    // Permitir avanzar hacia adelante
    return statusOptions.sublist(indiceActual).toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmado_qr':
      case 'entregado_cliente':
        return successColor;
      case 'en_transito':
      case 'entregado_transportadora':
        return primaryColor;
      case 'pendiente':
      case 'recibido':
        return warningColor;
      case 'en_proceso':
      case 'facturado':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar loading mientras se carga el pedido
    if (_isLoading || _pedido == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cargando pedido...'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando información del pedido...'),
            ],
          ),
        ),
      );
    }

    final estadosPermitidos = _obtenerEstadosPermitidos();

    // Verificar si es admin
    final esAdmin = widget.usuario != null && widget.usuario!.rol == 'admin';

    // Verificar si el pedido ya tiene guía y transportadora asignadas
    final tieneGuiaAsignada = _pedido!.numeroGuia != null &&
                               _pedido!.numeroGuia!.isNotEmpty &&
                               _pedido!.transportadora != null &&
                               _pedido!.transportadora!.isNotEmpty;

    // Permitir edición solo si es admin Y no tiene guía asignada
    final puedeEditar = esAdmin && !tieneGuiaAsignada;

    return Scaffold(
      appBar: AppBar(
        title: Text(tieneGuiaAsignada ? 'Ver Pedido #${widget.pedidoId}' : 'Actualizar Pedido #${widget.pedidoId}'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Advertencia si no es admin
            if (!esAdmin)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Solo el administrador puede actualizar el estado de los pedidos',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Advertencia si ya tiene guía asignada
            if (tieneGuiaAsignada)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryColor),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Este pedido ya tiene guía y transportadora asignada. Solo puedes ver el estado del envío.',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Información del pedido
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Información del Pedido',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(_pedido!.estado).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _pedido!.estado,
                            style: TextStyle(
                              color: _getStatusColor(_pedido!.estado),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    _buildInfoRow(
                      Icons.person,
                      'Cliente',
                      _pedido!.clienteNombre ?? 'ID: ${_pedido!.clienteId}',
                    ),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Fecha',
                      DateFormat('dd/MM/yyyy HH:mm').format(_pedido!.fechaCreacion),
                    ),
                    _buildInfoRow(
                      Icons.qr_code_2,
                      'Número de Guía',
                      _pedido!.numeroGuia ?? 'Sin asignar',
                    ),
                    _buildInfoRow(
                      Icons.local_shipping,
                      'Transportadora',
                      _pedido!.transportadora ?? 'Sin asignar',
                    ),
                    if (_pedido!.entregaConfirmadaCliente)
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: successColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: successColor),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.verified, color: successColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Entrega confirmada por el cliente',
                              style: TextStyle(
                                color: successColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 1. Estado del Pedido
            _buildSection(
              '1. Estado del Pedido',
              'Actualiza el estado según el progreso',
              child: Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _currentStatus,
                      items: estadosPermitidos.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 12,
                                color: _getStatusColor(value),
                              ),
                              const SizedBox(width: 8),
                              Text(value),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: puedeEditar
                          ? (String? newValue) {
                              setState(() {
                                _currentStatus = newValue!;
                              });
                            }
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 2. Link de Pedido
            _buildSection(
              '2. Link de Pedido (PDF en Drive)',
              'URL del documento del pedido',
              child: TextField(
                controller: _linkPedidoController,
                enabled: puedeEditar,
                decoration: InputDecoration(
                  labelText: 'Link de Pedido',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'https://drive.google.com/file/d/...',
                  prefixIcon: const Icon(Icons.description),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Link de Factura
            _buildSection(
              '3. Link de Factura (PDF en Drive)',
              'URL de la factura del pedido',
              child: TextField(
                controller: _linkFacturaController,
                enabled: puedeEditar,
                decoration: InputDecoration(
                  labelText: 'Link de Factura',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'https://drive.google.com/file/d/...',
                  prefixIcon: const Icon(Icons.receipt_long),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 4. Información de Transportadora
            _buildSection(
              '4. Información de Transportadora',
              'Datos para rastreo del pedido',
              child: Column(
                children: [
                  // Transportadora Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedTransporter,
                        hint: const Text('Seleccionar Transportadora'),
                        items: _transporterOptions.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: puedeEditar
                            ? (String? newValue) {
                                setState(() {
                                  _selectedTransporter = newValue;
                                });
                              }
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Número de Guía
                  TextField(
                    controller: _guideNumberController,
                    enabled: puedeEditar,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Número de Guía *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      hintText: '12345678',
                      prefixIcon: const Icon(Icons.local_shipping_outlined),
                      helperText: 'Obligatorio para rastreo del pedido',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. Código QR
            _buildSection(
              '5. Código QR para Confirmación',
              'Se genera automáticamente',
              child: TextField(
                controller: _codigoQRController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Código QR (Auto-generado)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  hintText: 'Se genera al asignar transportadora',
                  prefixIcon: const Icon(Icons.qr_code),
                  suffixIcon: _codigoQRController?.text.isNotEmpty ?? false
                      ? const Icon(Icons.check_circle, color: successColor)
                      : null,
                  helperText: _codigoQRController?.text.isEmpty ?? true
                      ? 'Se creará automáticamente'
                      : null,
                  helperStyle: TextStyle(color: Colors.blue.shade700),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Botón para actualizar
            if (puedeEditar)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _actualizarPedido,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving ? 'Guardando...' : 'Guardar Cambios',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String subtitle, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}