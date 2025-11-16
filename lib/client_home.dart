import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'app_localizations.dart';
import 'models.dart';
import 'api_service.dart';
import 'order_detail.dart';
import 'user_avatar.dart';
import 'search_tracking.dart';
import 'qr_scanner_screen.dart';
// ⭐ NUEVO: Pantalla de búsqueda y escáner QR

// ==========================================
// PANTALLA DE INICIO DEL CLIENTE
// ==========================================

class ClientHomeScreen extends StatefulWidget {
  final Usuario usuario;
  const ClientHomeScreen({required this.usuario, super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final ApiService _apiService = ApiService();
  List<Pedido> _pedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() => _isLoading = true);
    final pedidos = await _apiService.obtenerPedidos();
    setState(() {
      _pedidos = pedidos;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _pedidos;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('home') ?? 'Inicio',
        ),
        actions: [UserAvatar(usuario: widget.usuario, mostrarRol: false)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Nombre del cliente centrado
            Center(
              child: Text(
                '${AppLocalizations.of(context)?.translate('hello') ?? 'Hola'}, ${widget.usuario.nombres.split(' ')[0]}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Botones con ancho limitado y centrados
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Column(
                  children: [
                    // Botón de Realizar un Pedido
                    _ActionButton(
                      text:
                          AppLocalizations.of(
                            context,
                          )?.translate('create_order') ??
                          'Crear Pedido',
                      color: successColor,
                      onPressed: () {
                        // TODO: Navegar a pantalla de crear pedido
                      },
                    ),
                    const SizedBox(height: 12),

                    // ⭐ NUEVO: Botón de Buscar Pedido
                    _ActionButton(
                      text:
                          AppLocalizations.of(
                            context,
                          )?.translate('search_by_tracking') ??
                          'Buscar pedido por guía',
                      color: primaryColor,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SearchTrackingScreen(usuario: widget.usuario),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // ⭐ NUEVO: Botón de Escanear QR
                    _ActionButton(
                      text:
                          AppLocalizations.of(
                            context,
                          )?.translate('scan_qr') ??
                          'Escanear código QR',
                      color: successColor,
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QRScannerScreen(),
                          ),
                        );
                        // Si el escaneo fue exitoso, se podría refrescar la lista
                        if (result == true) {
                          _cargarPedidos(); // Recargar pedidos del backend
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            Text(
              AppLocalizations.of(context)?.translate('my_orders') ??
                  'Mis pedidos',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const Divider(height: 20),

            // ⭐ Lista de pedidos con número de guía
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (pedidos.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)?.translate('no_orders') ??
                            'No tienes pedidos registrados',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SearchTrackingScreen(usuario: widget.usuario),
                            ),
                          );
                        },
                        icon: const Icon(Icons.search),
                        label: Text(
                          AppLocalizations.of(
                                context,
                              )?.translate('search_order') ??
                              'Buscar pedido',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...pedidos.map((pedido) {
                final diferencia = DateTime.now().difference(
                  pedido.fechaCreacion,
                );
                String fechaTexto;

                if (diferencia.inDays == 0) {
                  fechaTexto =
                      AppLocalizations.of(context)?.translate('today') ?? 'Hoy';
                } else if (diferencia.inDays == 1) {
                  fechaTexto =
                      AppLocalizations.of(context)?.translate('day_ago') ??
                      'Hace 1 día';
                } else if (diferencia.inDays < 7) {
                  fechaTexto =
                      (AppLocalizations.of(context)?.translate('days_ago') ??
                              'Hace {n} días')
                          .replaceAll('{n}', '${diferencia.inDays}');
                } else {
                  fechaTexto = DateFormat(
                    'MMM dd',
                  ).format(pedido.fechaCreacion);
                }

                return _OrderTile(
                  orderId: '#${pedido.id}',
                  numeroGuia: pedido.numeroGuia,
                  transportadora: pedido.transportadora,
                  status: pedido.estado,
                  date: fechaTexto,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(pedidoId: pedido.id),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Botón de acción grande
class _ActionButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.text,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ⭐ Sub-widget: Tile de Pedido ACTUALIZADO con número de guía
class _OrderTile extends StatelessWidget {
  final String orderId;
  final String? numeroGuia;
  final String? transportadora;
  final String status;
  final String date;
  final VoidCallback onTap;

  const _OrderTile({
    required this.orderId,
    required this.numeroGuia,
    required this.transportadora,
    required this.status,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        color: primaryColor.withValues(alpha: 0.7),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pedido $orderId',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.qr_code_2,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Guía: ${numeroGuia ?? "Sin asignar"}',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.business,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              transportadora ?? "Sin asignar",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
        return warningColor;
      default:
        return Colors.grey;
    }
  }
}
