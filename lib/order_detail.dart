import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'app_localizations.dart';

// ==========================================
// PANTALLA DE DETALLE DEL PEDIDO INTEGRADA
// ==========================================

class OrderDetailScreen extends StatefulWidget {
  final int? pedidoId; // ID del pedido si existe en el array
  final String? numeroGuia; // Número de guía para consulta directa
  final bool esConsultaDirecta; // Si es una consulta directa a la API

  const OrderDetailScreen({
    this.pedidoId,
    this.numeroGuia,
    this.esConsultaDirecta = false,
    super.key,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  static const String backendUrl = 'http://10.10.1.243:3000';

  bool _isLoading = true;
  String? _errorMessage;
  Pedido? _pedidoLocal;
  DatosRastreo? _datosRastreo;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final apiService = ApiService();

    if (widget.pedidoId != null) {
      _pedidoLocal = await apiService.obtenerPedidoPorId(widget.pedidoId!);

      if (_pedidoLocal != null) {
        // Solo consultar API si hay número de guía
        if (_pedidoLocal!.numeroGuia != null && _pedidoLocal!.numeroGuia!.isNotEmpty) {
          await _consultarAPI(_pedidoLocal!.numeroGuia!);
        } else {
          // Sin número de guía, mostrar datos de BD
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Pedido no encontrado';
          _isLoading = false;
        });
      }
    } else if (widget.numeroGuia != null) {
      await _consultarAPI(widget.numeroGuia!);
    } else {
      setState(() {
        _errorMessage = 'Información insuficiente';
        _isLoading = false;
      });
    }
  }

  Future<void> _consultarAPI(String numeroGuia) async {
    try {
      final response = await http
          .post(
            Uri.parse('$backendUrl/api/rastrear-guia'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'numeroGuia': numeroGuia}),
          )
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              throw Exception('Tiempo de espera agotado');
            },
          );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true && jsonData['html'] != null) {
          final datosRastreo = _parseHtmlResponse(jsonData['html'], numeroGuia);

          if (mounted) {
            setState(() {
              _datosRastreo = datosRastreo;
              _isLoading = false;
            });

            _mostrarNotificacion('✅ Pedido encontrado', Colors.green);
          }
        } else {
          throw Exception('No se recibieron datos válidos');
        }
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error desconocido');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = _getErrorMessage(e);
          _isLoading = false;
        });
      }
    }
  }

  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString();

    if (errorStr.contains('SocketException') ||
        errorStr.contains('NetworkException')) {
      return 'Error de conexión. Verifica tu internet.';
    } else if (errorStr.contains('TimeoutException') ||
        errorStr.contains('Tiempo de espera')) {
      return 'La consulta tardó demasiado. Intenta nuevamente.';
    } else if (errorStr.toLowerCase().contains('no se encontraron datos') ||
        errorStr.toLowerCase().contains('la remesa consultada no existe') ||
        errorStr.toLowerCase().contains('remesa consultada no existe') ||
        errorStr.toLowerCase().contains('no se encontro')) {
      return 'No se encontró información para esta guía.';
    } else {
      return 'Error al consultar: ${error.toString()}';
    }
  }

  DatosRastreo _parseHtmlResponse(String htmlContent, String numeroGuia) {
    final document = html_parser.parse(htmlContent);

    final dom.Element? body = document.body;
    final bodyText = (body?.text ?? '').toLowerCase();
    if (bodyText.contains('la remesa consultada no existe') ||
        bodyText.contains('remesa consultada no existe') ||
        bodyText.contains('no se encontraron remesas') ||
        bodyText.contains('sin resultados') ||
        bodyText.contains('no hay registros')) {
      final snippet = bodyText.length > 200
          ? bodyText.substring(0, 200)
          : bodyText;
      throw Exception('No se encontraron datos en Copetran: ${snippet.trim()}');
    }

    final rows = document.querySelectorAll('tbody tr');

    if (rows.isEmpty) {
      final altRows = document.querySelectorAll('table tr');
      if (altRows.isEmpty) {
        throw Exception('No se encontraron datos para esta guía');
      }
    }

    final firstRow = (rows.isNotEmpty
        ? rows.first
        : document.querySelectorAll('table tr').first);
    final cells = firstRow.querySelectorAll('td');

    if (cells.isEmpty) {
      throw Exception('No se pudo extraer la información');
    }

    final checkpoints = _parseCheckpoints(document);

    String estadoActual = 'Desconocido';
    if (checkpoints.isNotEmpty) {
      for (int i = checkpoints.length - 1; i >= 0; i--) {
        if (checkpoints[i].isActive) {
          estadoActual = checkpoints[i].name;
          break;
        }
      }
      if (estadoActual == 'Desconocido') {
        estadoActual = checkpoints.first.name;
      }
    }

    return DatosRastreo(
      numeroGuia: numeroGuia,
      transportadora: 'Copetran',
      estadoActual: estadoActual,
      remesa: cells.isNotEmpty ? cells[0].text.trim() : '',
      bodegaOrigen: cells.length > 1 ? cells[1].text.trim() : '',
      fechaRecepcion: cells.length > 2 ? cells[2].text.trim() : '',
      ciudadDestino: cells.length > 3 ? cells[3].text.trim() : '',
      fechaLlegada: cells.length > 4 ? cells[4].text.trim() : '',
      lugarEntrega: cells.length > 5 ? cells[5].text.trim() : '',
      checkpoints: checkpoints,
    );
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

  void _mostrarNotificacion(String mensaje, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == Colors.green ? Icons.check_circle : Icons.info,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)?.translate('loading') ?? 'Cargando...',
          ),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Consultando información del pedido...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)?.translate('error') ?? 'Error',
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _cargarDatos,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    AppLocalizations.of(context)?.translate('retry') ??
                        'Reintentar',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('order_detail_title') ??
              'Detalle del Pedido',
        ),
        elevation: 0,
      ),
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildTimeline(),
            _buildAdditionalInfo(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final titulo = _pedidoLocal != null
        ? 'Pedido #${_pedidoLocal!.id}'
        : 'Guía #${widget.numeroGuia}';

    final estado =
        _datosRastreo?.estadoActual ?? _pedidoLocal?.estado ?? 'Consultando...';

    final bool sinGuia = _pedidoLocal != null &&
        (_pedidoLocal!.numeroGuia == null || _pedidoLocal!.numeroGuia!.isEmpty);

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              estado,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          if (sinGuia) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pedido pendiente de asignación de guía de envío',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final estados = _mapCheckpointsToStates();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: estados.asMap().entries.map((entry) {
          final index = entry.key;
          final estado = entry.value;
          final isLast = index == estados.length - 1;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: estado.isActive
                              ? primaryColor
                              : Colors.grey[300],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          estado.isActive ? Icons.check : Icons.circle,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        estado.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: estado.isActive
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: estado.isActive ? textColor : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 40),
                      color: estado.isActive ? primaryColor : Colors.grey[300],
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  List<TimelineState> _mapCheckpointsToStates() {
    if (_datosRastreo == null || _datosRastreo!.checkpoints.isEmpty) {
      return [
        TimelineState(name: 'Bodega origen', isActive: false),
        TimelineState(name: 'Viajando', isActive: false),
        TimelineState(name: 'Bodega Destino', isActive: false),
        TimelineState(name: 'Entregado', isActive: false),
      ];
    }

    return _datosRastreo!.checkpoints.map((checkpoint) {
      return TimelineState(
        name: checkpoint.name,
        isActive: checkpoint.isActive,
      );
    }).toList();
  }

  Widget _buildAdditionalInfo() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)?.translate('additional_info') ??
                'Información adicional',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 24),

          if (_pedidoLocal != null) ...[
            if (_pedidoLocal!.linkPedido != null)
              _buildInfoItemWithLink(
                'Pedido',
                'Ver documento',
                _pedidoLocal!.linkPedido!,
              ),
            if (_pedidoLocal!.linkFactura != null)
              _buildInfoItemWithLink(
                'Factura',
                'Ver documento',
                _pedidoLocal!.linkFactura!,
              ),
          ],

          if (_datosRastreo != null) ...[
            _buildInfoItem('Nº Guía', _datosRastreo!.numeroGuia),
            _buildInfoItem('Transportadora', _datosRastreo!.transportadora),
            _buildInfoItem('Estado Actual', _datosRastreo!.estadoActual),
            if (_datosRastreo!.remesa?.isNotEmpty ?? false)
              _buildInfoItem('Remesa', _datosRastreo!.remesa ?? ''),
            if (_datosRastreo!.fechaRecepcion?.isNotEmpty ?? false)
              _buildInfoItem('Fecha Recepción', _datosRastreo!.fechaRecepcion ?? ''),
            if (_datosRastreo!.bodegaOrigen?.isNotEmpty ?? false)
              _buildInfoItem('Bodega Origen', _datosRastreo!.bodegaOrigen ?? ''),
            if (_datosRastreo!.ciudadDestino?.isNotEmpty ?? false)
              _buildInfoItem('Ciudad Destino', _datosRastreo!.ciudadDestino ?? ''),
            if (_datosRastreo!.fechaLlegada?.isNotEmpty ?? false)
              _buildInfoItem('Fecha Llegada', _datosRastreo!.fechaLlegada ?? ''),
            if (_datosRastreo!.lugarEntrega?.isNotEmpty ?? false)
              _buildInfoItem('Lugar Entrega', _datosRastreo!.lugarEntrega ?? ''),
          ] else if (_pedidoLocal != null) ...[
            // Mostrar información de la BD cuando no hay rastreo web
            _buildInfoItem('Nº Guía', _pedidoLocal!.numeroGuia ?? 'Sin asignar'),
            _buildInfoItem('Transportadora', _pedidoLocal!.transportadora ?? 'Sin asignar'),
            _buildInfoItem('Estado Actual', _pedidoLocal!.estado),
            _buildInfoItem('Fecha Creación', DateFormat('dd/MM/yyyy HH:mm').format(_pedidoLocal!.fechaCreacion)),
            if (_pedidoLocal!.entregaConfirmadaCliente)
              _buildInfoItem('Entrega Confirmada', 'Sí (por QR)'),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value.isNotEmpty ? value : 'N/A',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItemWithLink(String label, String text, String link) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () async {
              final Uri url = Uri.parse(link);
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: primaryColor,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineState {
  final String name;
  final bool isActive;

  TimelineState({required this.name, required this.isActive});
}
