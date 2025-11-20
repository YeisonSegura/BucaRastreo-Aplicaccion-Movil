import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'order_creation.dart';
import 'status_update.dart';
import 'user_avatar.dart';

// ==========================================
// PANTALLAS ESPECÍFICAS DE VENDEDOR
// ==========================================

// ------------------------------------------
// VENDEDOR: DASHBOARD (SellerHomeScreen)
// (Nueva, para la gestión de pedidos del vendedor)
// ------------------------------------------
class SellerHomeScreen extends StatefulWidget {
  final Usuario usuario;
  const SellerHomeScreen({required this.usuario, super.key});

  @override
  State<SellerHomeScreen> createState() => _SellerHomeScreenState();
}

class _SellerHomeScreenState extends State<SellerHomeScreen> {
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

    // Calcular estadísticas
    final nuevos = pedidos
        .where((p) => p.estado == 'Creado' || p.estado == 'Confirmado')
        .length;
    final enProceso = pedidos
        .where((p) => p.estado == 'Facturado' || p.estado == 'Separado')
        .length;
    final enCamino = pedidos
        .where((p) => p.estado == 'Despachado' || p.estado == 'En Camino')
        .length;
    final entregados = pedidos.where((p) => p.estado == 'Entregado').length;

    // Filtrar pedidos activos (no entregados)
    final pedidosActivos = pedidos
        .where((p) => p.estado != 'Entregado')
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Gestión de Pedidos - Vendedor'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () async {
              // Navegar a la pantalla de Creación de Pedidos
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderCreationScreen(usuario: widget.usuario),
                ),
              );

              // Si se creó un pedido exitosamente (result contiene el ID)
              if (result != null && result is int && mounted) {
                // Mostrar mensaje de éxito
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pedido #$result creado exitosamente'),
                    backgroundColor: successColor,
                    duration: const Duration(seconds: 2),
                  ),
                );

                // Recargar la lista después del frame actual
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _cargarPedidos();
                  }
                });
              }
            },
            tooltip: 'Crear Nuevo Pedido',
          ),
          UserAvatar(usuario: widget.usuario), // Muestra rol para vendedor
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Sección: Resumen de Órdenes
            _buildSectionHeader('Resumen de Órdenes', Icons.analytics),
            const SizedBox(height: 12),
            _buildStatsGrid(nuevos, enProceso, enCamino, entregados),

            const SizedBox(height: 24),

            // Sección: Pedidos Activos
            _buildSectionHeader('Pedidos Activos', Icons.inbox),
            const SizedBox(height: 12),

            // Lista dinámica de pedidos activos
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (pedidosActivos.isEmpty)
              _buildEmptyState()
            else
              ...pedidosActivos.map((pedido) {
                return _SellerOrderTile(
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
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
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
            _StatusCard(title: 'Nuevos', count: nuevos, color: Colors.blue),
            const SizedBox(width: 10),
            _StatusCard(
              title: 'En Proceso',
              count: enProceso,
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _StatusCard(
              title: 'En Camino',
              count: enCamino,
              color: primaryColor,
            ),
            const SizedBox(width: 10),
            _StatusCard(
              title: 'Entregados',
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No hay pedidos activos',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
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
          color: Colors.white,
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

// Sub-widget: Tile de Pedido para Vendedor
class _SellerOrderTile extends StatelessWidget {
  final String orderId;
  final String client;
  final String status;
  final VoidCallback onTap;

  const _SellerOrderTile({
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.shopping_bag_outlined, color: primaryColor),
        title: Text(
          'Pedido $orderId - Cliente: $client',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Estado: $status'),
        trailing: const Icon(Icons.edit_note_outlined, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
