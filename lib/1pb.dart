import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'status_update.dart';
import 'user_avatar.dart';
import 'app_localizations.dart';

// ==========================================
// PANTALLAS ESPECÍFICAS DE BODEGUERO
// ==========================================

// ------------------------------------------
// BODEGUERO: DASHBOARD (BodegueroHomeScreen)
// (Nueva, para la gestión de pedidos del bodeguero)
// ------------------------------------------
class BodegueroHomeScreen extends StatefulWidget {
  final Usuario usuario;
  const BodegueroHomeScreen({required this.usuario, super.key});

  @override
  State<BodegueroHomeScreen> createState() => _BodegueroHomeScreenState();
}

class _BodegueroHomeScreenState extends State<BodegueroHomeScreen> {
  List<Pedido> _pedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() {
      _isLoading = true;
    });

    final apiService = ApiService();
    final pedidos = await apiService.obtenerPedidos();

    setState(() {
      _pedidos = pedidos;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _pedidos;

    // Estadísticas — solo los estados que maneja el bodeguero
    final nuevos = pedidos.where((p) => p.estado == 'recibido').length;
    final enProceso = pedidos.where((p) => p.estado == 'en_proceso').length;
    final enCamino = pedidos
        .where(
          (p) =>
              p.estado == 'entregado_transportadora' ||
              p.estado == 'en_transito',
        )
        .length;
    final entregados = pedidos
        .where((p) => p.estado == 'entregado_cliente')
        .length;

    // Filtrar pedidos activos (no entregados)
    final pedidosActivos =
        pedidos.where((p) => p.estado != 'entregado_cliente').toList()
          ..sort((a, b) => b.id.compareTo(a.id));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('management') ??
              'Gestión de Pedidos - Bodeguero',
        ),
        centerTitle: false,
        actions: [UserAvatar(usuario: widget.usuario)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Sección: Resumen de Órdenes
            _buildSectionHeader(
              AppLocalizations.of(context)?.translate('order_summary') ??
                  'Resumen de Órdenes',
              Icons.analytics,
            ),
            const SizedBox(height: 12),
            _buildStatsGrid(nuevos, enProceso, enCamino, entregados),

            const SizedBox(height: 24),

            // Sección: Pedidos Activos
            _buildSectionHeader(
              AppLocalizations.of(context)?.translate('active_orders') ??
                  'Pedidos Activos',
              Icons.inbox,
            ),
            const SizedBox(height: 12),

            // Lista dinámica de pedidos activos
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (pedidosActivos.isEmpty)
              _buildEmptyState()
            else
              ...pedidosActivos.map((pedido) {
                return _BodegueroOrderTile(
                  orderId: '#${pedido.id}',
                  client: 'Cliente ID: ${pedido.clienteId}',
                  status: pedido.estado,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StatusUpdateScreen(
                        pedidoId: pedido.id,
                        usuario: widget.usuario,
                      ),
                    ),
                  ).then((_) => _cargarPedidos()),
                );
              }),
          ],
        ),
      ),
    );
  }

  // Widget: Header de sección
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue.shade700, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }

  // Widget: Grid de estadísticas
  Widget _buildStatsGrid(
    int nuevos,
    int enProceso,
    int enCamino,
    int entregados,
  ) {
    return Column(
      children: [
        Row(
          children: [
            _StatusCard(
              title:
                  AppLocalizations.of(context)?.translate('new_orders') ??
                  'Nuevos',
              count: nuevos,
              color: Colors.blue,
            ),
            const SizedBox(width: 10),
            _StatusCard(
              title:
                  AppLocalizations.of(context)?.translate('in_process') ??
                  'En Proceso',
              count: enProceso,
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _StatusCard(
              title:
                  AppLocalizations.of(context)?.translate('on_the_road') ??
                  'En Camino',
              count: enCamino,
              color: primaryColor,
            ),
            const SizedBox(width: 10),
            _StatusCard(
              title:
                  AppLocalizations.of(context)?.translate('delivered') ??
                  'Entregados',
              count: entregados,
              color: successColor,
            ),
          ],
        ),
      ],
    );
  }

  // Widget: Estado vacío
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('no_active_orders') ??
                  'No hay pedidos activos',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Tarjeta de Resumen de Estado
class _StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _StatusCard({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Tile de Pedido para Bodeguero
class _BodegueroOrderTile extends StatelessWidget {
  final String orderId;
  final String client;
  final String status;
  final VoidCallback onTap;

  const _BodegueroOrderTile({
    required this.orderId,
    required this.client,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.shopping_bag_outlined, color: primaryColor),
        title: Text(
          'Pedido $orderId - Cliente: $client',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Estado: $status'),
        trailing: Icon(
          Icons.edit_note_outlined,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
        onTap: onTap,
      ),
    );
  }
}
