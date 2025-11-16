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
  late Pedido _pedido;
  late String _currentStatus;
  late TextEditingController _linkFacturaController;
  late TextEditingController _guideNumberController;
  late TextEditingController _codigoQRController;
  late TextEditingController _linkPedidoController;

  String? _selectedTransporter;
  final List<String> statusOptions = [
    'Creado',
    'Confirmado',
    'Separado',
    'Facturado',
    'Despachado',
    'En tránsito',
    'En centro de distribución',
    'Entregado',
    'Cancelado',
  ];

  final List<String> _transporterOptions = [
    'Copetran',
    'Servientrega',
    'Interrapidísimo',
    'Coordinadora',
    'TCC',
    'Deprisa',
    'Envia',
    'Otros',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarPedido();
  }

  Future<void> _cargarPedido() async {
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
          estado: 'Creado',
          fechaCreacion: DateTime.now(),
        );
      });
    } else {
      setState(() {
        _pedido = pedido;
      });
    }

    _currentStatus = _pedido.estado;
    _linkFacturaController = TextEditingController(text: _pedido.linkFactura ?? '');
    _linkPedidoController = TextEditingController(text: _pedido.linkPedido ?? '');
    _guideNumberController = TextEditingController(text: _pedido.numeroGuia);
    _codigoQRController = TextEditingController(text: _pedido.codigoQR ?? '');
    _selectedTransporter = _pedido.transportadora;
  }

  @override
  void dispose() {
    _linkFacturaController.dispose();
    _linkPedidoController.dispose();
    _guideNumberController.dispose();
    _codigoQRController.dispose();
    super.dispose();
  }

  void _actualizarPedido() async {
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

    // Validar que el número de guía y la transportadora estén completos
    if (_guideNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El número de guía es obligatorio'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedTransporter == null || _selectedTransporter!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una transportadora'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final apiService = ApiService();

    // Actualizar pedido con todos los datos
    final exito = await apiService.actualizarEstadoPedido(
      pedidoId: widget.pedidoId,
      nuevoEstado: _currentStatus,
      numeroGuia: _guideNumberController.text.trim(),
      transportadora: _selectedTransporter!,
      linkPedido: _linkPedidoController.text.trim().isEmpty
          ? null
          : _linkPedidoController.text.trim(),
      linkFactura: _linkFacturaController.text.trim().isEmpty
          ? null
          : _linkFacturaController.text.trim(),
      codigoQR: _codigoQRController.text.trim().isEmpty
          ? null
          : _codigoQRController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exito
              ? 'Pedido #${widget.pedidoId} actualizado a $_currentStatus'
              : 'Error al actualizar el pedido'),
          backgroundColor: exito ? successColor : Colors.red,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  List<String> _obtenerEstadosPermitidos() {
    final indiceActual = statusOptions.indexOf(_pedido.estado);

    // Si el estado actual no está en la lista o es Entregado/Cancelado
    if (indiceActual == -1 || 
        _pedido.estado == 'Entregado' || 
        _pedido.estado == 'Cancelado') {
      return [_pedido.estado, 'Cancelado'];
    }

    // Permitir avanzar hacia adelante o cancelar
    return statusOptions.sublist(indiceActual).toList()..add('Cancelado');
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'entregado':
        return successColor;
      case 'en tránsito':
      case 'despachado':
        return primaryColor;
      case 'pendiente':
      case 'creado':
      case 'confirmado':
        return warningColor;
      case 'cancelado':
        return dangerColor;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final estadosPermitidos = _obtenerEstadosPermitidos();

    // Verificar si es admin
    final esAdmin = widget.usuario != null && widget.usuario!.rol == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('Actualizar Pedido #${widget.pedidoId}'),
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
                            color: _getStatusColor(_pedido.estado).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _pedido.estado,
                            style: TextStyle(
                              color: _getStatusColor(_pedido.estado),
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
                      'ID: ${_pedido.clienteId}',
                    ),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Fecha',
                      DateFormat('dd/MM/yyyy HH:mm').format(_pedido.fechaCreacion),
                    ),
                    _buildInfoRow(
                      Icons.qr_code_2,
                      'Número de Guía',
                      _pedido.numeroGuia ?? 'Sin asignar',
                    ),
                    _buildInfoRow(
                      Icons.local_shipping,
                      'Transportadora',
                      _pedido.transportadora ?? 'Sin asignar',
                    ),
                    if (_pedido.entregaConfirmadaCliente)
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
                      onChanged: esAdmin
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
                enabled: esAdmin,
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
                enabled: esAdmin,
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
                        onChanged: esAdmin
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
                    enabled: esAdmin,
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
              'Código para confirmar entrega al cliente',
              child: TextField(
                controller: _codigoQRController,
                enabled: esAdmin,
                decoration: InputDecoration(
                  labelText: 'Código QR',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'QR1234567890',
                  prefixIcon: const Icon(Icons.qr_code),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Botón para actualizar
            if (esAdmin)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _actualizarPedido,
                  icon: _isLoading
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
                    _isLoading ? 'Guardando...' : 'Guardar Cambios',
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