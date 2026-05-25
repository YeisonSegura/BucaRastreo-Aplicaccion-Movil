import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';

class StatusUpdateScreen extends StatefulWidget {
  final int pedidoId;
  final Usuario? usuario;
  const StatusUpdateScreen({required this.pedidoId, this.usuario, super.key});

  @override
  State<StatusUpdateScreen> createState() => _StatusUpdateScreenState();
}

class _StatusUpdateScreenState extends State<StatusUpdateScreen> {
  Pedido? _pedido;
  String? _currentStatus;
  bool _isLoading = true;
  bool _isSaving = false;

  final _guideController = TextEditingController();
  final _linkFacturaController = TextEditingController();
  final _linkPedidoController = TextEditingController();
  String? _selectedTransporter;

  static const _transporters = ['Copetran', 'Cotrasmagdalena', 'Trasmoralar'];
  static const _allStates = [
    'recibido',
    'en_proceso',
    'entregado_transportadora',
    'en_transito',
    'entregado_cliente',
  ];
  static const _statesBodeguero = [
    'en_proceso',
    'entregado_transportadora',
    'en_transito',
  ];

  @override
  void initState() {
    super.initState();
    _cargarPedido();
  }

  @override
  void dispose() {
    _guideController.dispose();
    _linkFacturaController.dispose();
    _linkPedidoController.dispose();
    super.dispose();
  }

  bool get _esAdmin => widget.usuario?.rol == 'admin';
  bool get _esBodeguero => widget.usuario?.rol == 'bodeguero';

  bool get _puedeEditar {
    if (_pedido == null) return false;
    if (_esAdmin) return _pedido!.estado != 'entregado_cliente';
    if (_esBodeguero)
      return _pedido!.estado == 'recibido' ||
          _pedido!.estado == 'en_proceso' ||
          _pedido!.estado == 'entregado_transportadora';
    return false;
  }

  bool get _mostrarBotonGuia =>
      _esBodeguero &&
      _currentStatus == 'entregado_transportadora' &&
      (_pedido?.numeroGuia == null || _pedido!.numeroGuia!.isEmpty);

  List<String> get _estadosDisponibles {
    if (_pedido == null) return ['recibido'];
    final idx = _allStates.indexOf(_pedido!.estado);
    if (_esAdmin) {
      if (idx == -1 || _pedido!.estado == 'entregado_cliente')
        return [_pedido!.estado];
      return _allStates.sublist(idx);
    }
    if (_esBodeguero) {
      if (_pedido!.estado == 'recibido') return ['recibido', 'en_proceso'];
      if (_pedido!.estado == 'en_proceso')
        return ['en_proceso', 'entregado_transportadora'];
      if (_pedido!.estado == 'entregado_transportadora')
        return ['entregado_transportadora', 'en_transito'];
      return [_pedido!.estado];
    }
    return [_pedido!.estado];
  }

  Future<void> _cargarPedido() async {
    setState(() => _isLoading = true);
    final pedido = await ApiService().obtenerPedidoPorId(widget.pedidoId);
    setState(() {
      _pedido = pedido;
      _currentStatus = pedido?.estado ?? 'recibido';
      _guideController.text = pedido?.numeroGuia ?? '';
      _linkFacturaController.text = pedido?.linkFactura ?? '';
      _linkPedidoController.text = pedido?.linkPedido ?? '';
      _selectedTransporter =
          (pedido?.transportadora != null &&
              _transporters.contains(pedido!.transportadora))
          ? pedido.transportadora
          : null;
      _isLoading = false;
    });
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'entregado_cliente':
        return successColor;
      case 'en_transito':
      case 'entregado_transportadora':
        return primaryColor;
      case 'en_proceso':
        return Colors.orange;
      case 'recibido':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  Future<void> _guardarAdmin() async {
    if (_isSaving || _pedido == null || _currentStatus == null) return;
    final requiereGuia = [
      'entregado_transportadora',
      'en_transito',
      'entregado_cliente',
    ];
    if (requiereGuia.contains(_currentStatus)) {
      if (_guideController.text.trim().isEmpty) {
        _snack('El número de guía es obligatorio', Colors.orange);
        return;
      }
      if (_selectedTransporter == null) {
        _snack('Selecciona una transportadora', Colors.orange);
        return;
      }
    }
    setState(() => _isSaving = true);
    try {
      final ok = await ApiService().actualizarEstadoPedido(
        pedidoId: widget.pedidoId,
        nuevoEstado: _currentStatus!,
        numeroGuia: _guideController.text.trim().isEmpty
            ? null
            : _guideController.text.trim(),
        transportadora: _selectedTransporter,
        linkPedido: _linkPedidoController.text.trim().isEmpty
            ? null
            : _linkPedidoController.text.trim(),
        linkFactura: _linkFacturaController.text.trim().isEmpty
            ? null
            : _linkFacturaController.text.trim(),
      );
      if (mounted) {
        setState(() => _isSaving = false);
        _snack(
          ok ? 'Estado actualizado a $_currentStatus' : 'Error al actualizar',
          ok ? successColor : Colors.red,
        );
        if (ok) await _cargarPedido();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _snack('Error: $e', Colors.red);
      }
    }
  }

  Future<void> _cambiarEstadoBodeguero() async {
    if (_isSaving || _currentStatus == null) return;
    if (!_statesBodeguero.contains(_currentStatus)) {
      _snack(
        'Solo puedes cambiar a: ${_statesBodeguero.join(', ')}',
        Colors.orange,
      );
      return;
    }
    if (_currentStatus == 'entregado_transportadora') {
      _snack(
        'Para "Entregado a transportadora" debes asignar la guía en la sección de abajo',
        Colors.orange,
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final ok = await ApiService().actualizarEstadoPedido(
        pedidoId: widget.pedidoId,
        nuevoEstado: _currentStatus!,
      );
      if (mounted) {
        setState(() => _isSaving = false);
        _snack(
          ok ? 'Estado actualizado a $_currentStatus' : 'Error al actualizar',
          ok ? successColor : Colors.red,
        );
        if (ok) await _cargarPedido();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _snack('Error: $e', Colors.red);
      }
    }
  }

  Future<void> _asignarGuiaYEntregar() async {
    if (_isSaving) return;
    if (_guideController.text.trim().isEmpty) {
      _snack('Ingresa el número de guía', Colors.orange);
      return;
    }
    if (_selectedTransporter == null) {
      _snack('Selecciona la transportadora', Colors.orange);
      return;
    }
    setState(() => _isSaving = true);
    try {
      final transId = _selectedTransporter == 'Copetran'
          ? 1
          : _selectedTransporter == 'Trasmoralar'
          ? 2
          : 3;
      final ok = await ApiService().actualizarEstadoPedido(
        pedidoId: widget.pedidoId,
        nuevoEstado: 'entregado_transportadora',
        numeroGuia: _guideController.text.trim(),
        transportadora: _selectedTransporter,
        transportadoraId: transId,
      );
      if (mounted) {
        setState(() => _isSaving = false);
        _snack(
          ok
              ? 'Guía asignada y pedido entregado a transportadora'
              : 'Error al guardar',
          ok ? successColor : Colors.red,
        );
        if (ok) await _cargarPedido();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _snack('Error: $e', Colors.red);
      }
    }
  }

  Future<void> _confirmarAsignacionGuia() async {
    if (_guideController.text.trim().isEmpty) {
      _snack('Ingresa el número de guía', Colors.orange);
      return;
    }
    if (_selectedTransporter == null) {
      _snack('Selecciona la transportadora', Colors.orange);
      return;
    }
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Asignación'),
        content: Text(
          '¿Estás seguro de asignar la guía ${_guideController.text.trim()} a $_selectedTransporter?\n\n'
          '⚠️ Esta acción NO se puede deshacer y ocultará la opción de asignar guía.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      _asignarGuiaYEntregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _pedido == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cargando...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido #${widget.pedidoId}'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_esBodeguero && _puedeEditar)
              _banner(
                Icons.info_outline,
                Colors.blue,
                'Puedes cambiar el estado a: En proceso, Entregado a transportadora o En transito',
              ),
            if (_esBodeguero && !_puedeEditar)
              _banner(
                Icons.lock_outline,
                Colors.orange,
                'Este pedido ya no puede ser modificado por el bodeguero',
              ),
            if (!_esAdmin && !_esBodeguero)
              _banner(
                Icons.lock_outline,
                Colors.orange,
                'No tienes permiso para modificar este pedido',
              ),

            // Info del pedido
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Información del Pedido',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _estadoBadge(_pedido!.estado),
                      ],
                    ),
                    const Divider(height: 20),
                    _infoRow(
                      Icons.person_outline,
                      'Cliente',
                      _pedido!.clienteNombre ?? 'ID: ${_pedido!.clienteId}',
                    ),
                    _infoRow(
                      Icons.calendar_today_outlined,
                      'Fecha',
                      DateFormat(
                        'dd/MM/yyyy HH:mm',
                      ).format(_pedido!.fechaCreacion),
                    ),
                    _infoRow(
                      Icons.pin_outlined,
                      'Guía',
                      _pedido!.numeroGuia?.isNotEmpty == true
                          ? _pedido!.numeroGuia!
                          : 'Sin asignar',
                    ),
                    _infoRow(
                      Icons.local_shipping_outlined,
                      'Transportadora',
                      _pedido!.transportadora ?? 'Sin asignar',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_puedeEditar) ...[
              _sectionTitle('Cambiar Estado'),
              _dropdownEstado(),
              const SizedBox(height: 16),
            ],

            if (_esAdmin && _puedeEditar) ...[
              _sectionTitle('Transportadora y Guía'),
              _dropdownTransportadora(enabled: true),
              const SizedBox(height: 10),
              _campoGuia(enabled: true),
              const SizedBox(height: 10),
              _sectionTitle('Links (opcional)'),
              TextField(
                controller: _linkPedidoController,
                decoration: InputDecoration(
                  labelText: 'Link Pedido (Drive)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _linkFacturaController,
                decoration: InputDecoration(
                  labelText: 'Link Factura (Drive)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.receipt_long_outlined),
                ),
              ),
              const SizedBox(height: 16),
              _boton(
                label: _isSaving ? 'Guardando...' : 'Guardar Cambios',
                color: primaryColor,
                icon: Icons.save_outlined,
                onPressed: _isSaving ? null : _guardarAdmin,
              ),
            ],

            if (_esBodeguero &&
                _puedeEditar &&
                _currentStatus != 'entregado_transportadora') ...[
              const SizedBox(height: 8),
              _boton(
                label: _isSaving ? 'Guardando...' : 'Cambiar Estado',
                color: primaryColor,
                icon: Icons.update,
                onPressed: _isSaving ? null : _cambiarEstadoBodeguero,
              ),
            ],

            // Sección roja asignar guía — solo cuando bodeguero selecciona entregado_transportadora
            if (_mostrarBotonGuia) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Asignar Guía y Transportadora',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Obligatorio para confirmar entrega a transportadora',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _dropdownTransportadora(enabled: true),
                    const SizedBox(height: 10),
                    _campoGuia(enabled: true),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _confirmarAsignacionGuia,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.pin_outlined),
                        label: Text(
                          _isSaving
                              ? 'Guardando...'
                              : 'Asignar Guía y Entregar a Transportadora',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _banner(IconData icon, MaterialColor color, String text) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.shade50,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.shade300),
    ),
    child: Row(
      children: [
        Icon(icon, color: color.shade700, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color.shade700, fontSize: 13),
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    ),
  );

  Widget _estadoBadge(String estado) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: _statusColor(estado).withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      estado,
      style: TextStyle(
        color: _statusColor(estado),
        fontWeight: FontWeight.bold,
        fontSize: 11,
      ),
    ),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    ),
  );

  Widget _dropdownEstado() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      border: Border.all(color: primaryColor, width: 2),
      borderRadius: BorderRadius.circular(12),
      color: primaryColor.withValues(alpha: 0.05),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        value: _currentStatus,
        items: _estadosDisponibles
            .map(
              (v) => DropdownMenuItem(
                value: v,
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: _statusColor(v)),
                    const SizedBox(width: 8),
                    Text(v),
                  ],
                ),
              ),
            )
            .toList(),
        onChanged: (v) => setState(() => _currentStatus = v),
      ),
    ),
  );

  Widget _dropdownTransportadora({required bool enabled}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        value: _selectedTransporter,
        hint: const Text('Seleccionar Transportadora'),
        items: _transporters
            .map((v) => DropdownMenuItem(value: v, child: Text(v)))
            .toList(),
        onChanged: enabled
            ? (v) => setState(() => _selectedTransporter = v)
            : null,
      ),
    ),
  );

  Widget _campoGuia({required bool enabled}) => TextField(
    controller: _guideController,
    enabled: enabled,
    decoration: InputDecoration(
      labelText: 'Número de Guía',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      hintText: 'Ej: 12345678',
      prefixIcon: const Icon(Icons.pin_outlined),
    ),
  );

  Widget _boton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback? onPressed,
  }) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: onPressed == null
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Icon(icon),
      label: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
