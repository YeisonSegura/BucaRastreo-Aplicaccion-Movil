import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import 'constants.dart';
import 'app_localizations.dart';
import 'models.dart';
import 'api_service.dart';
import 'order_detail.dart';

// ------------------------------------------
// CLIENTE: ACTIVIDADES / NOTIFICACIONES (ClientActivitiesScreen)
// Ahora con consulta en tiempo real a la API
// ------------------------------------------
class ClientActivitiesScreen extends StatefulWidget {
  final Usuario usuario;
  const ClientActivitiesScreen({required this.usuario, super.key});

  @override
  State<ClientActivitiesScreen> createState() => _ClientActivitiesScreenState();
}

class _ClientActivitiesScreenState extends State<ClientActivitiesScreen> {
  static const String backendUrl = 'https://api-transportadoras-1.onrender.com';

  bool _isLoading = true;
  final List<NotificacionPedido> _notificaciones = [];

  @override
  void initState() {
    super.initState();
    _cargarNotificaciones();
  }

  Future<void> _cargarNotificaciones() async {
    setState(() {
      _isLoading = true;
      _notificaciones.clear();
    });

    final apiService = ApiService();
    final pedidos = await apiService.obtenerPedidos();

    // Consultar el estado real de cada pedido en la API
    for (var pedido in pedidos) {
      try {
        // Solo consultar API si hay número de guía
        final estadoReal = pedido.numeroGuia != null
            ? await _consultarEstadoAPI(pedido.numeroGuia!)
            : pedido.estado;

        _notificaciones.add(
          NotificacionPedido(
            pedidoId: pedido.id,
            numeroGuia: pedido.numeroGuia,
            estado: estadoReal,
            fecha: pedido.fechaCreacion,
            transportadora: pedido.transportadora,
          ),
        );
      } catch (e) {
        // Si falla la API, usar el estado local como fallback
        _notificaciones.add(
          NotificacionPedido(
            pedidoId: pedido.id,
            numeroGuia: pedido.numeroGuia,
            estado: pedido.estado,
            fecha: pedido.fechaCreacion,
            transportadora: pedido.transportadora,
          ),
        );
      }
    }

    // Ordenar por fecha más reciente
    _notificaciones.sort((a, b) => b.fecha.compareTo(a.fecha));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<String> _consultarEstadoAPI(String numeroGuia) async {
    try {
      final response = await http
          .post(
            Uri.parse('$backendUrl/api/rastrear-guia'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'numeroGuia': numeroGuia}),
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Timeout');
            },
          );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true && jsonData['html'] != null) {
          final estadoActual = _parseEstadoFromHtml(jsonData['html']);
          return estadoActual;
        }
      }

      throw Exception('Error al consultar');
    } catch (e) {
      rethrow;
    }
  }

  String _parseEstadoFromHtml(String htmlContent) {
    final document = html_parser.parse(htmlContent);

    // Verificar si la remesa no existe
    final dom.Element? body = document.body;
    final bodyText = (body?.text ?? '').toLowerCase();
    if (bodyText.contains('la remesa consultada no existe') ||
        bodyText.contains('remesa consultada no existe')) {
      return 'No encontrado';
    }

    // Parsear checkpoints para encontrar el último activo
    final checkpoints = _parseCheckpoints(document);

    if (checkpoints.isNotEmpty) {
      // Buscar el último checkpoint activo (green)
      for (int i = checkpoints.length - 1; i >= 0; i--) {
        if (checkpoints[i].isActive) {
          return checkpoints[i].name;
        }
      }
      // Si ninguno está activo, retornar el primero
      return checkpoints.first.name;
    }

    return 'Consultando...';
  }

  List<CheckpointStatus> _parseCheckpoints(dom.Document document) {
    final List<CheckpointStatus> checkpoints = [];
    final tables = document.querySelectorAll('table');

    dom.Element? checkpointTable;

    for (var table in tables) {
      final cells = table.querySelectorAll('td[align="center"]');
      if (cells.isNotEmpty) {
        final firstImg = cells.first.querySelector('img');
        if (firstImg != null &&
            (firstImg.attributes['src']?.contains('checkCarga') ?? false)) {
          checkpointTable = table;
          break;
        }
      }
    }

    if (checkpointTable != null) {
      final cells = checkpointTable.querySelectorAll('td[align="center"]');

      for (var cell in cells) {
        final img = cell.querySelector('img');

        if (img != null &&
            (img.attributes['src']?.contains('checkCarga') ?? false)) {
          final isActive = img.attributes['src']?.contains('green') ?? false;

          String text = '';
          final cellHtml = cell.innerHtml;
          final regex = RegExp(
            r'</i>\s*(?:&nbsp;)?\s*([^<]+)',
            caseSensitive: false,
          );
          final match = regex.firstMatch(cellHtml);

          if (match != null && match.groupCount >= 1) {
            text = match.group(1)?.trim() ?? '';
            text = text
                .replaceAll('&nbsp;', '')
                .replaceAll('\u00A0', '')
                .trim();
          }

          if (text.isEmpty) {
            text = cell.text.trim();
            text = text
                .replaceAll('\u00A0', ' ')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();

            final words = text.split(' ').where((w) => w.isNotEmpty).toList();
            if (words.length > 2) {
              text = words.sublist(words.length - 2).join(' ');
            }
          }

          if (text.isNotEmpty) {
            checkpoints.add(CheckpointStatus(name: text, isActive: isActive));
          }
        }
      }
    }

    return checkpoints;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.translate('notifications') ?? 'Notificaciones'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _cargarNotificaciones,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Consultando estados actuales...',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            )
          : _notificaciones.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 64,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      loc?.translate('no_notifications') ??
                          'No tienes notificaciones',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _cargarNotificaciones,
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: _notificaciones.length,
                itemBuilder: (context, index) {
                  final notif = _notificaciones[index];
                  return _ActivityTile(
                    pedidoId: notif.pedidoId,
                    numeroGuia: notif.numeroGuia,
                    status: notif.estado,
                    description: _obtenerDescripcion(
                      context,
                      notif.estado,
                      notif.pedidoId,
                    ),
                    icon: _obtenerIcono(notif.estado),
                    color: _obtenerColor(notif.estado),
                    fecha: notif.fecha,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailScreen(pedidoId: notif.pedidoId),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  String _obtenerDescripcion(
    BuildContext context,
    String estado,
    int pedidoId,
  ) {
    final loc = AppLocalizations.of(context);

    // Mapear estados de Copetran a descripciones
    final estadoLower = estado.toLowerCase();

    if (estadoLower.contains('bodega origen') ||
        estadoLower.contains('origen')) {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId ${loc?.translate('at_origin') ?? 'en bodega de origen'}';
    } else if (estadoLower.contains('viajando') ||
        estadoLower.contains('tránsito')) {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId ${loc?.translate('on_the_way') ?? 'está en camino'}';
    } else if (estadoLower.contains('bodega destino') ||
        estadoLower.contains('destino')) {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId ${loc?.translate('at_destination') ?? 'llegó a bodega de destino'}';
    } else if (estadoLower.contains('entregado') ||
        estadoLower.contains('entrega')) {
      return loc?.translate('thank_you') ?? '¡Gracias por tu compra!';
    } else if (estadoLower.contains('confirmado')) {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId ${loc?.translate('confirmed') ?? 'confirmado'}';
    } else if (estadoLower.contains('creado')) {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId ${loc?.translate('created') ?? 'ha sido creado'}';
    } else {
      return '${loc?.translate('order') ?? 'Pedido'} #$pedidoId - $estado';
    }
  }

  IconData _obtenerIcono(String estado) {
    final estadoLower = estado.toLowerCase();

    if (estadoLower.contains('entregado')) {
      return Icons.check_circle_outline;
    } else if (estadoLower.contains('viajando') ||
        estadoLower.contains('tránsito') ||
        estadoLower.contains('camino')) {
      return Icons.local_shipping_outlined;
    } else if (estadoLower.contains('bodega destino')) {
      return Icons.warehouse_outlined;
    } else if (estadoLower.contains('bodega origen')) {
      return Icons.inventory_2_outlined;
    } else if (estadoLower.contains('confirmado')) {
      return Icons.assignment_outlined;
    } else {
      return Icons.info_outline;
    }
  }

  Color _obtenerColor(String estado) {
    final estadoLower = estado.toLowerCase();

    if (estadoLower.contains('entregado')) {
      return successColor;
    } else if (estadoLower.contains('viajando') ||
        estadoLower.contains('camino') ||
        estadoLower.contains('destino')) {
      return primaryColor;
    } else if (estadoLower.contains('origen')) {
      return Colors.orange;
    } else {
      return Colors.blue;
    }
  }
}

// Modelo para notificaciones
class NotificacionPedido {
  final int pedidoId;
  final String? numeroGuia;
  final String estado;
  final DateTime fecha;
  final String? transportadora;

  NotificacionPedido({
    required this.pedidoId,
    required this.numeroGuia,
    required this.estado,
    required this.fecha,
    required this.transportadora,
  });
}

// Sub-widget: Tile de Actividad
class _ActivityTile extends StatelessWidget {
  final int pedidoId;
  final String? numeroGuia;
  final String status;
  final String description;
  final IconData icon;
  final Color color;
  final DateTime fecha;
  final VoidCallback onTap;

  const _ActivityTile({
    required this.pedidoId,
    required this.numeroGuia,
    required this.status,
    required this.description,
    required this.icon,
    required this.color,
    required this.fecha,
    required this.onTap,
  });

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inMinutes < 60) {
      return 'Hace ${diferencia.inMinutes} min';
    } else if (diferencia.inHours < 24) {
      return 'Hace ${diferencia.inHours}h';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays}d';
    } else {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          status,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(description),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatearFecha(fecha),
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.local_shipping,
                  size: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Text(
                  'Guía: ${numeroGuia ?? "Sin asignar"}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
        onTap: onTap,
      ),
    );
  }
}
