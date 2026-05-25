import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'app_localizations.dart';

// ============================================================================
// ADMIN: CREACIÓN DE PEDIDOS
// Solo el administrador puede crear pedidos.
// Estado inicial: recibido
// ============================================================================
class OrderCreationScreen extends StatefulWidget {
  final Usuario usuario;
  const OrderCreationScreen({required this.usuario, super.key});

  @override
  State<OrderCreationScreen> createState() => _OrderCreationScreenState();
}

class _OrderCreationScreenState extends State<OrderCreationScreen> {
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _linkPedidoController = TextEditingController();

  Usuario? _clienteSeleccionado;
  Usuario? _bodegueroSeleccionado;
  List<Usuario> _clientes = [];
  List<Usuario> _bodegueros = [];
  bool _isCreating = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void dispose() {
    _direccionController.dispose();
    _linkPedidoController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    setState(() => _isLoading = true);
    final apiService = ApiService();
    final results = await Future.wait([
      apiService.obtenerClientesBodeguero(widget.usuario.id),
      apiService.obtenerBodegueros(),
    ]);
    setState(() {
      _clientes = results[0];
      _bodegueros = results[1];
      if (_clientes.isNotEmpty) _clienteSeleccionado = _clientes[0];
      if (_bodegueros.isNotEmpty) _bodegueroSeleccionado = _bodegueros[0];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.translate('create_new_order') ?? 'Crear Nuevo Pedido'),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: loc?.translate('client_data') ?? 'Datos del Cliente',
                  ),
                  _clientes.isEmpty
                      ? _buildWarning(
                          loc?.translate('no_clients') ??
                              'No hay clientes disponibles',
                          Colors.red,
                        )
                      : _buildDropdown<Usuario>(
                          hint: 'Seleccionar Cliente',
                          value: _clienteSeleccionado,
                          items: _clientes,
                          labelBuilder: (c) =>
                              '${c.nombres} - ${c.correo ?? c.email ?? ''}',
                          onChanged: (v) =>
                              setState(() => _clienteSeleccionado = v),
                        ),
                  if (_clienteSeleccionado != null) ...[
                    const SizedBox(height: 10),
                    _InfoCard(
                      children: [
                        _InfoRow(
                          label: 'Cliente',
                          value: _clienteSeleccionado!.nombres,
                        ),
                        _InfoRow(
                          label: 'Ciudad',
                          value:
                              _clienteSeleccionado!.ciudad ?? 'No especificada',
                        ),
                        _InfoRow(
                          label: 'Documento',
                          value:
                              _clienteSeleccionado!.numeroDocumento ??
                              'No registrado',
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),

                  _SectionHeader(title: 'Asignar Bodeguero'),
                  _bodegueros.isEmpty
                      ? _buildWarning(
                          'No hay bodegueros disponibles',
                          Colors.orange,
                        )
                      : _buildDropdown<Usuario>(
                          hint: 'Seleccionar Bodeguero',
                          value: _bodegueroSeleccionado,
                          items: _bodegueros,
                          labelBuilder: (b) => b.nombres,
                          onChanged: (v) =>
                              setState(() => _bodegueroSeleccionado = v),
                        ),
                  if (_bodegueroSeleccionado != null) ...[
                    const SizedBox(height: 10),
                    _InfoCard(
                      children: [
                        _InfoRow(
                          label: 'Bodeguero',
                          value: _bodegueroSeleccionado!.nombres,
                        ),
                        _InfoRow(
                          label: 'Ciudad',
                          value: _bodegueroSeleccionado!.ciudad ?? 'No especificada',
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),

                  _SectionHeader(
                    title:
                        loc?.translate('delivery_address') ??
                        'Dirección de Entrega',
                  ),
                  TextField(
                    controller: _direccionController,
                    decoration: InputDecoration(
                      labelText:
                          loc?.translate('delivery_address') ??
                          'Dirección de Entrega',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      hintText: 'Ingrese la dirección de entrega',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),

                  _SectionHeader(
                    title:
                        loc?.translate('order_details') ??
                        'Detalles del Pedido',
                  ),
                  TextField(
                    controller: _linkPedidoController,
                    decoration: InputDecoration(
                      labelText:
                          loc?.translate('order_link') ??
                          'Link del Pedido (PDF en Drive)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      hintText: 'https://drive.google.com/file/d/...',
                      prefixIcon: const Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    loc?.translate('order_note') ??
                        'El link del pedido debe contener el detalle completo.',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue.shade700,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Estado inicial: Recibido',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          (_clienteSeleccionado == null ||
                              _bodegueroSeleccionado == null ||
                              _isCreating)
                          ? null
                          : _crearPedido,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isCreating
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Creando pedido...',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            )
                          : const Text(
                              'Crear Pedido',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Future<void> _crearPedido() async {
    if (_isCreating) return;
    if (_direccionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingrese la dirección de entrega'),
        ),
      );
      return;
    }
    setState(() => _isCreating = true);
    try {
      final nuevoPedidoId = await ApiService().crearPedido(
        clienteId: _clienteSeleccionado!.id,
        bodegueroId: _bodegueroSeleccionado!.id,
        ciudadDestino: _clienteSeleccionado!.ciudad ?? 'No especificada',
        direccionEntrega: _direccionController.text.trim(),
        linkPedido: _linkPedidoController.text.trim().isEmpty
            ? null
            : _linkPedidoController.text.trim(),
      );
      if (!mounted) return;
      if (nuevoPedidoId != null) {
        // Mostrar éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pedido #$nuevoPedidoId creado exitosamente'),
            backgroundColor: successColor,
            duration: const Duration(seconds: 3),
          ),
        );
        // Limpiar el formulario para nuevo pedido
        setState(() {
          _isCreating = false;
          _direccionController.clear();
          _linkPedidoController.clear();
          _clienteSeleccionado = _clientes.isNotEmpty ? _clientes[0] : null;
          _bodegueroSeleccionado = _bodegueros.isNotEmpty
              ? _bodegueros[0]
              : null;
        });
      } else {
        setState(() => _isCreating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al crear el pedido.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCreating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildDropdown<T>({
    required String hint,
    required T? value,
    required List<T> items,
    required String Function(T) labelBuilder,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          hint: Text(hint),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    labelBuilder(item),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildWarning(String msg, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_outlined, color: color.shade700),
          const SizedBox(width: 8),
          Text(msg, style: TextStyle(color: color.shade700)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    ),
  );
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        Flexible(child: Text(value, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );
}
