import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'app_localizations.dart';
import 'delivery_confirmation.dart';

// ==========================================
// PANTALLA DE DETALLE DEL PEDIDO INTEGRADA
// Con soporte para múltiples transportadoras
// ==========================================

class OrderDetailScreen extends StatefulWidget {
  final int? pedidoId;
  final String? numeroGuia;
  final String? transportadora;
  final bool esConsultaDirecta;

  const OrderDetailScreen({
    this.pedidoId,
    this.numeroGuia,
    this.transportadora,
    this.esConsultaDirecta = false,
    super.key,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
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
        if (_pedidoLocal!.numeroGuia != null &&
            _pedidoLocal!.numeroGuia!.isNotEmpty) {
          final transportadora =
              _pedidoLocal!.transportadora?.toLowerCase() ?? 'copetran';
          await _consultarAPI(_pedidoLocal!.numeroGuia!, transportadora);
        } else {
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
      final transportadora = widget.transportadora ?? 'copetran';
      await _consultarAPI(widget.numeroGuia!, transportadora);
    } else {
      setState(() {
        _errorMessage = 'Información insuficiente';
        _isLoading = false;
      });
    }
  }

  Future<void> _consultarAPI(String numeroGuia, String transportadora) async {
    try {
      print('🔍 Consultando guía $numeroGuia con $transportadora');

      final apiService = ApiService();
      final resultado = await apiService.rastrearGuia(
        numeroGuia,
        transportadora: transportadora,
      );

      if (resultado == null) {
        throw Exception('No se recibió respuesta del servidor');
      }

      if (resultado['success'] == true) {
        DatosRastreo datosRastreo;

        // 🆕 Verificar si viene JSON con datos estructurados
        if (resultado['datos'] != null) {
          datosRastreo = _parseDatosJSON(resultado, numeroGuia, transportadora);
        } else {
          // Fallback a HTML para Copetran
          final htmlContent = resultado['html'] as String?;
          if (htmlContent != null && htmlContent.isNotEmpty) {
            datosRastreo = _parseHtmlCopetran(htmlContent, numeroGuia);
          } else {
            throw Exception('No se recibieron datos de la transportadora');
          }
        }

        if (mounted) {
          setState(() {
            _datosRastreo = datosRastreo;
            _isLoading = false;
          });
          _mostrarNotificacion('✅ Pedido encontrado', Colors.green);
        }
      } else {
        final error = resultado['error'] as String? ?? 'Error desconocido';
        throw Exception(error);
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
        errorStr.toLowerCase().contains('no existe')) {
      return 'No se encontró información para esta guía.';
    } else {
      return 'Error al consultar: ${error.toString()}';
    }
  }

  // 🆕 NUEVO: Parser unificado para datos JSON de todas las transportadoras
  DatosRastreo _parseDatosJSON(
    Map<String, dynamic> resultado,
    String numeroGuia,
    String transportadora,
  ) {
    final datos = resultado['datos'] as Map<String, dynamic>;
    final transportadoraNombre = transportadora.toLowerCase();

    List<CheckpointStatus> checkpoints = [];
    String estadoActual = datos['estadoActual']?.toString() ?? 'Consultado';

    // 🆕 Mapear historial según la transportadora
    if (datos['historial'] != null) {
      final historial = datos['historial'] as List<dynamic>;

      if (transportadoraNombre == 'cootransmagdalena') {
        checkpoints = _mapearHistorialCootransmagdalena(historial);
      } else if (transportadoraNombre == 'transmoralar') {
        checkpoints = _mapearHistorialTransmoralar(historial);
      }
    }

    return DatosRastreo(
      numeroGuia: datos['numeroGuia']?.toString() ?? numeroGuia,
      transportadora: _getNombreTransportadora(transportadoraNombre),
      estadoActual: estadoActual,
      remesa: numeroGuia,
      bodegaOrigen:
          datos['remitente']?['origen']?.toString() ??
          datos['origen']?.toString() ??
          '',
      fechaRecepcion:
          datos['fecha']?.toString() ??
          datos['fechaCreacion']?.toString() ??
          '',
      ciudadDestino:
          datos['destinatario']?['destino']?.toString() ??
          datos['destino']?.toString() ??
          '',
      fechaLlegada: '',
      lugarEntrega: datos['agenciaDestino']?.toString() ?? '',
      checkpoints: checkpoints,
      // 🆕 Datos adicionales específicos
      datosAdicionales: {
        'remitente': datos['remitente'],
        'destinatario': datos['destinatario'],
        'tipo': datos['tipo'],
        'formaPago': datos['formaPago'],
        'contiene': datos['contiene'],
        'valorAsegurado': datos['valorAsegurado'],
      },
    );
  }

  // 🆕 Mapear historial de Cootransmagdalena a checkpoints
  List<CheckpointStatus> _mapearHistorialCootransmagdalena(
    List<dynamic> historial,
  ) {
    // Estados esperados en orden
    final estadosEsperados = [
      'GENERADA',
      'EN BODEGA DE ORIGEN',
      'ASIGNADA A VEHICULO',
      'VIAJANDO',
      'EN BODEGA DE DESTINO',
      'ENTREGADA',
    ];

    // Nombres amigables para mostrar
    final nombresAmigables = {
      'GENERADA': 'Generada',
      'EN BODEGA DE ORIGEN': 'En Bodega Origen',
      'ASIGNADA A VEHICULO': 'Asignada',
      'VIAJANDO': 'Viajando',
      'EN BODEGA DE DESTINO': 'En Bodega Destino',
      'ENTREGADA': 'Entregada',
    };

    // Crear un mapa de estados activos
    final estadosActivos = <String, bool>{};
    for (var item in historial) {
      final estado = item['estado']?.toString().toUpperCase() ?? '';
      estadosActivos[estado] = true;
    }

    // Crear checkpoints en orden
    return estadosEsperados.map((estado) {
      return CheckpointStatus(
        name: nombresAmigables[estado] ?? estado,
        isActive: estadosActivos.containsKey(estado),
      );
    }).toList();
  }

  // 🆕 Mapear historial de Transmoralar a checkpoints
  List<CheckpointStatus> _mapearHistorialTransmoralar(List<dynamic> historial) {
    // Estados esperados en orden
    final estadosEsperados = [
      'DIGITADA',
      'EN BODEGA',
      'EN TRANSPORTE NACIONAL',
      'ENTREGADA',
      'ENTREGADA SIN CUMPLIDO',
    ];

    // Nombres amigables
    final nombresAmigables = {
      'DIGITADA': 'Digitada',
      'EN BODEGA': 'En Bodega',
      'EN TRANSPORTE NACIONAL': 'En Transporte',
      'ENTREGADA': 'Entregada',
      'ENTREGADA SIN CUMPLIDO': 'Entregada sin cumplido',
    };

    // Crear mapa de estados activos
    final estadosActivos = <String, bool>{};
    for (var item in historial) {
      final estado = item['estado']?.toString().toUpperCase() ?? '';
      estadosActivos[estado] = true;
    }

    // Crear checkpoints en orden
    final checkpoints = <CheckpointStatus>[];
    for (var estado in estadosEsperados) {
      if (estadosActivos.containsKey(estado)) {
        checkpoints.add(
          CheckpointStatus(
            name: nombresAmigables[estado] ?? estado,
            isActive: true,
          ),
        );
      }
    }

    return checkpoints;
  }

  String _getNombreTransportadora(String codigo) {
    final nombres = {
      'copetran': 'Copetran',
      'transmoralar': 'Transmoralar',
      'cootransmagdalena': 'Cootransmagdalena',
    };
    return nombres[codigo] ?? codigo;
  }

  DatosRastreo _parseHtmlCopetran(String htmlContent, String numeroGuia) {
    final document = html_parser.parse(htmlContent);

    final dom.Element? body = document.body;
    final bodyText = (body?.text ?? '').toLowerCase();

    if (bodyText.contains('la remesa consultada no existe') ||
        bodyText.contains('no se encontraron remesas')) {
      throw Exception('No se encontraron datos en Copetran');
    }

    final rows = document.querySelectorAll('tbody tr');
    if (rows.isEmpty) {
      throw Exception('No se encontraron datos para esta guía');
    }

    final firstRow = rows.first;
    final cells = firstRow.querySelectorAll('td');

    if (cells.isEmpty) {
      throw Exception('No se pudo extraer la información');
    }

    final checkpoints = _parseCheckpointsCopetran(document);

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

  List<CheckpointStatus> _parseCheckpointsCopetran(dom.Document document) {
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
      // Si hay error pero tenemos datos del pedido, mostrar igual con info disponible
      if (_pedidoLocal != null) {
        // Continuar al scaffold normal con los datos que tenemos
      } else {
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
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('order_detail_title') ??
              'Detalle del Pedido',
        ),
        elevation: 0,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildTimeline(),
            _buildAdditionalInfo(),

            // ── Botón confirmar recepción ──────────────────────
            // Solo para cliente cuando estado es en_transito
            if (_pedidoLocal != null &&
                _pedidoLocal!.estado == 'en_transito' &&
                !_pedidoLocal!.pedidoEntregado)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeliveryConfirmationScreen(
                            pedidoId: _pedidoLocal!.id,
                            numeroPedido: _pedidoLocal!.id.toString(),
                            numeroGuia: _pedidoLocal!.numeroGuia,
                            transportadora: _pedidoLocal!.transportadora,
                          ),
                        ),
                      );
                      if (result == true && mounted) {
                        await _cargarDatos();
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text(
                      'Confirmar que recibí mi pedido',
                      style: TextStyle(
                        fontSize: 15,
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
              ),

            // Banner pedido ya confirmado
            if (_pedidoLocal != null && _pedidoLocal!.pedidoEntregado)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: successColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: successColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified_outlined, color: successColor),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Has confirmado la recepción de este pedido',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    final titulo = _pedidoLocal != null
        ? 'Pedido #${_pedidoLocal!.id}'
        : 'Guía #${widget.numeroGuia}';

    final estado =
        _datosRastreo?.estadoActual ?? _pedidoLocal?.estado ?? 'Consultando...';

    final bool sinGuia =
        _pedidoLocal != null &&
        (_pedidoLocal!.numeroGuia == null || _pedidoLocal!.numeroGuia!.isEmpty);

    return Container(
      width: double.infinity,
      color: theme.cardColor,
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
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pedido pendiente de asignación de guía de envío',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color,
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

  // 🆕 MEJORADO: Timeline con alineación correcta
  Widget _buildTimeline() {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;

    if (_datosRastreo == null || _datosRastreo!.checkpoints.isEmpty) {
      // Construir checkpoints desde el estado actual del pedido
      final estadoActual = _pedidoLocal?.estado ?? '';
      final todosEstados = [
        'Recibido',
        'En proceso',
        'Entregado a transportadora',
        'En tránsito',
        'Entregado al cliente',
      ];
      final estadosKey = [
        'recibido',
        'en_proceso',
        'entregado_transportadora',
        'en_transito',
        'entregado_cliente',
      ];
      final idxActual = estadosKey.indexOf(estadoActual);

      final checkpoints = todosEstados.asMap().entries.map((e) {
        return CheckpointStatus(name: e.value, isActive: e.key <= idxActual);
      }).toList();

      // Usar exactamente el mismo layout que el timeline real
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seguimiento',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: checkpoints.asMap().entries.map((entry) {
                  final index = entry.key;
                  final checkpoint = entry.value;
                  final isLast = index == checkpoints.length - 1;

                  return Row(
                    children: [
                      SizedBox(
                        width: 70,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: checkpoint.isActive
                                    ? primaryColor
                                    : theme.dividerColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                checkpoint.isActive
                                    ? Icons.check
                                    : Icons.circle,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              checkpoint.name,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: checkpoint.isActive
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: checkpoint.isActive
                                    ? textColor
                                    : theme.textTheme.bodyMedium?.color,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 20,
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 30),
                          color: checkpoint.isActive
                              ? primaryColor
                              : theme.dividerColor,
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    final checkpoints = _datosRastreo!.checkpoints;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seguimiento',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: checkpoints.asMap().entries.map((entry) {
                final index = entry.key;
                final checkpoint = entry.value;
                final isLast = index == checkpoints.length - 1;

                return Row(
                  children: [
                    // Columna del checkpoint
                    SizedBox(
                      width: 70,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Círculo más pequeño
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: checkpoint.isActive
                                  ? primaryColor
                                  : theme.dividerColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              checkpoint.isActive ? Icons.check : Icons.circle,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Texto del estado (más pequeño y compacto)
                          Text(
                            checkpoint.name,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: checkpoint.isActive
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: checkpoint.isActive
                                  ? textColor
                                  : theme.textTheme.bodyMedium?.color,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Línea conectora (solo si no es el último)
                    if (!isLast)
                      Container(
                        width: 20,
                        height: 2,
                        margin: const EdgeInsets.only(bottom: 30),
                        color: checkpoint.isActive
                            ? primaryColor
                            : theme.dividerColor,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfo() {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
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
              _buildInfoItem(
                'Fecha Recepción',
                _datosRastreo!.fechaRecepcion ?? '',
              ),
            if (_datosRastreo!.bodegaOrigen?.isNotEmpty ?? false)
              _buildInfoItem(
                'Bodega Origen',
                _datosRastreo!.bodegaOrigen ?? '',
              ),
            if (_datosRastreo!.ciudadDestino?.isNotEmpty ?? false)
              _buildInfoItem(
                'Ciudad Destino',
                _datosRastreo!.ciudadDestino ?? '',
              ),
            if (_datosRastreo!.fechaLlegada?.isNotEmpty ?? false)
              _buildInfoItem(
                'Fecha Llegada',
                _datosRastreo!.fechaLlegada ?? '',
              ),
            if (_datosRastreo!.lugarEntrega?.isNotEmpty ?? false)
              _buildInfoItem(
                'Lugar Entrega',
                _datosRastreo!.lugarEntrega ?? '',
              ),

            // 🆕 Mostrar datos adicionales específicos de la transportadora
            if (_datosRastreo!.datosAdicionales != null)
              ..._buildDatosEspecificos(),
          ] else if (_pedidoLocal != null) ...[
            _buildInfoItem(
              'Nº Guía',
              _pedidoLocal!.numeroGuia ?? 'Sin asignar',
            ),
            _buildInfoItem(
              'Transportadora',
              _pedidoLocal!.transportadora ?? 'Sin asignar',
            ),
            _buildInfoItem('Estado Actual', _pedidoLocal!.estado),
            _buildInfoItem(
              'Fecha Creación',
              DateFormat(
                'dd/MM/yyyy HH:mm',
              ).format(_pedidoLocal!.fechaCreacion),
            ),
          ],
        ],
      ),
    );
  }

  // 🆕 Construir información específica según transportadora
  List<Widget> _buildDatosEspecificos() {
    final datos = _datosRastreo!.datosAdicionales!;
    final widgets = <Widget>[];

    // Remitente
    if (datos['remitente'] != null) {
      final remitente = datos['remitente'] as Map<String, dynamic>;
      if (remitente['nombre']?.toString().isNotEmpty ?? false) {
        widgets.add(
          _buildInfoItem('Remitente', remitente['nombre'].toString()),
        );
      }
      if (remitente['telefono']?.toString().isNotEmpty ?? false) {
        widgets.add(
          _buildInfoItem('Tel. Remitente', remitente['telefono'].toString()),
        );
      }
    }

    // Destinatario
    if (datos['destinatario'] != null) {
      final destinatario = datos['destinatario'] as Map<String, dynamic>;
      if (destinatario['nombre']?.toString().isNotEmpty ?? false) {
        widgets.add(
          _buildInfoItem('Destinatario', destinatario['nombre'].toString()),
        );
      }
      if (destinatario['telefono']?.toString().isNotEmpty ?? false) {
        widgets.add(
          _buildInfoItem(
            'Tel. Destinatario',
            destinatario['telefono'].toString(),
          ),
        );
      }
    }

    // Otros datos
    if (datos['tipo']?.toString().isNotEmpty ?? false) {
      widgets.add(_buildInfoItem('Tipo', datos['tipo'].toString()));
    }
    if (datos['formaPago']?.toString().isNotEmpty ?? false) {
      widgets.add(
        _buildInfoItem('Forma de Pago', datos['formaPago'].toString()),
      );
    }
    if (datos['contiene']?.toString().isNotEmpty ?? false) {
      widgets.add(_buildInfoItem('Contiene', datos['contiene'].toString()));
    }
    if (datos['valorAsegurado']?.toString().isNotEmpty ?? false) {
      widgets.add(
        _buildInfoItem('Valor Asegurado', '\$${datos['valorAsegurado']}'),
      );
    }

    return widgets;
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontSize: 14,
            ),
          ),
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
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontSize: 14,
            ),
          ),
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
