import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'package:proyectoappmovil/order_detail.dart';

// ==========================================
// PANTALLA DE BÚSQUEDA DE PEDIDOS POR GUÍA
// Permite seleccionar transportadora y rastrear
// ==========================================

class SearchTrackingScreen extends StatefulWidget {
  final Usuario usuario;
  const SearchTrackingScreen({required this.usuario, super.key});

  @override
  State<SearchTrackingScreen> createState() => _SearchTrackingScreenState();
}

class _SearchTrackingScreenState extends State<SearchTrackingScreen> {
  final TextEditingController _guiaController = TextEditingController();
  final FocusNode _guiaFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool _isSearching = false;
  String? _errorMessage;
  Pedido? _ultimoPedido;
  
  // 🆕 Transportadora seleccionada
  String _transportadoraSeleccionada = 'copetran';
  
  // 🆕 Lista de transportadoras disponibles
  final List<Map<String, dynamic>> _transportadoras = [
    {
      'id': 'copetran',
      'nombre': 'Copetran',
      'icon': Icons.local_shipping,
      'color': Colors.blue,
      'formatoEjemplo': '82524xx',
    },
    {
      'id': 'transmoralar',
      'nombre': 'Transmoralar',
      'icon': Icons.airport_shuttle,
      'color': Colors.green,
      'formatoEjemplo': '11001045xx',
    },
    {
      'id': 'cootransmagdalena',
      'nombre': 'Cootrans Magdalena',
      'icon': Icons.commute,
      'color': Colors.orange,
      'formatoEjemplo': 'RBPR-17237xx',
    },
  ];

  @override
  void initState() {
    super.initState();
    _cargarUltimoPedido();
  }

  Future<void> _cargarUltimoPedido() async {
    final apiService = ApiService();
    final pedidos = await apiService.obtenerPedidos();
    if (pedidos.isNotEmpty) {
      setState(() {
        _ultimoPedido = pedidos.first; // El más reciente
      });
    }
  }

  // 🆕 Validación dinámica según transportadora
  String? _validarGuia(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor ingrese un número de guía';
    }

    final guia = value.trim();

    // Validación por transportadora (comportamiento anterior solicitado)
    if (_transportadoraSeleccionada == 'cootransmagdalena') {
      // Formato: RBPR-1723793 (letras, guion, números)
      final regexCootrans = RegExp(r'^[A-Z]+-\d+$', caseSensitive: false);
      if (!regexCootrans.hasMatch(guia)) {
        return 'Formato inválido. Ejemplo: RBPR-1723793';
      }
    } else {
      // Para Copetran, Transmoralar y otras: solo números
      if (!RegExp(r'^\d+$').hasMatch(guia)) {
        return 'Solo se permiten números para esta transportadora';
      }
    }

    return null;
  }

  Future<void> _buscarGuia() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final numeroGuia = _guiaController.text.trim();
    final apiService = ApiService();

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    // Buscar pedidos del usuario
    final pedidos = await apiService.obtenerPedidos();
    final pedidoEncontrado = pedidos.where((p) => p.numeroGuia == numeroGuia).firstOrNull;

    if (pedidoEncontrado != null) {
      // Si existe y pertenece al usuario, navegar al detalle
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(pedidoId: pedidoEncontrado.id),
          ),
        );
      }
    } else {
      //El TextFormField determina el tipo de teclado (numérico o de texto) al momento de construirse, basado en el valor de _transportadoraSeleccionada. Si no existe, buscar en la API directamente con la transportadora seleccionada
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(
              numeroGuia: numeroGuia,
              transportadora: _transportadoraSeleccionada, // 🆕 Pasar transportadora
              esConsultaDirecta: true,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🆕 Obtener formato de ejemplo según transportadora seleccionada
    final transportadoraActual = _transportadoras.firstWhere(
      (t) => t['id'] == _transportadoraSeleccionada,
      orElse: () => _transportadoras.first,
    );
    final formatoEjemplo = transportadoraActual['formatoEjemplo'] as String;
    // Restaurar comportamiento: solo esta id usa teclado alfanumérico
    final esCootrans = _transportadoraSeleccionada == 'cootransmagdalena';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Pedido'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Icon(
                  Icons.local_shipping,
                  size: 80,
                  color: primaryColor,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Rastrear Pedido',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ingresa el número de guía y selecciona la transportadora',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),

                // Mostrar último pedido si existe keyboardType
                if (_ultimoPedido != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.history, color: primaryColor, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Tu último pedido',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Guía: ${_ultimoPedido!.numeroGuia}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _ultimoPedido!.transportadora ?? "Sin asignar",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderDetailScreen(
                                      pedidoId: _ultimoPedido!.id,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Ver',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'o busca otro pedido',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // 🆕 SELECTOR DE TRANSPORTADORA
                const Text(
                  'Transportadora',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: _transportadoras.map((transportadora) {
                      final isSelected = _transportadoraSeleccionada == transportadora['id'];
                      return InkWell(
                        onTap: () {
                          // Si el campo estaba enfocado, lo recordamos para reabrir el teclado
                          final wasFocused = _guiaFocusNode.hasFocus;
                          setState(() {
                            _transportadoraSeleccionada = transportadora['id'];
                            _guiaController.clear(); // 🆕 Limpiar campo al cambiar
                            _errorMessage = null;
                          });
                          // Forzar actualización del teclado: perder foco y (si estaba enfocado) volver a pedir foco
                          _guiaFocusNode.unfocus();
                          if (wasFocused) {
                            Future.delayed(const Duration(milliseconds: 120), () {
                              if (mounted) FocusScope.of(context).requestFocus(_guiaFocusNode);
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? (transportadora['color'] as Color).withValues(alpha: 0.1)
                                : Colors.transparent,
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey[200]!,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                transportadora['icon'] as IconData,
                                color: isSelected 
                                    ? transportadora['color'] as Color
                                    : Colors.grey[600],
                                size: 28,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      transportadora['nombre'],
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: isSelected 
                                            ? FontWeight.w600 
                                            : FontWeight.normal,
                                        color: isSelected 
                                            ? textColor 
                                            : Colors.grey[700],
                                      ),
                                    ),
                                    // 🆕 Mostrar formato de ejemplo
                                    if (isSelected) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Ej: ${transportadora['formatoEjemplo']}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: transportadora['color'] as Color,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 24),
                TextFormField(
                  controller: _guiaController,
                  focusNode: _guiaFocusNode,
                  // Teclado por transportadora: numérico para la mayoría, alfanumérico para Cootrans
                  keyboardType: esCootrans ? TextInputType.text : TextInputType.number,
                  textCapitalization: esCootrans ? TextCapitalization.characters : TextCapitalization.none,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Número de guía o factura',
                    hintText: formatoEjemplo, // 🆕 Mostrar ejemplo dinámico
                    prefixIcon: const Icon(Icons.qr_code_2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor),
                    ),
                  ),
                  validator: _validarGuia, // 🆕 Usar validación dinámica
                  onChanged: (value) {
                    // 🆕 Limpiar errores previos al escribir
                    if (_errorMessage != null) {
                      setState(() {
                        _errorMessage = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSearching ? null : _buscarGuia,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isSearching
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Buscar Pedido',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _guiaController.dispose();
    _guiaFocusNode.dispose();
    super.dispose();
  }
}
