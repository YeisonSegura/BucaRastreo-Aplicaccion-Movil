import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'package:proyectoappmovil/order_detail.dart';
// ==========================================
// PANTALLA DE BÚSQUEDA DE PEDIDOS POR GUÍA
// Solo permite rastrear pedidos propios del usuario
// ==========================================

class SearchTrackingScreen extends StatefulWidget {
  final Usuario usuario;
  const SearchTrackingScreen({required this.usuario, super.key});

  @override
  State<SearchTrackingScreen> createState() => _SearchTrackingScreenState();
}

class _SearchTrackingScreenState extends State<SearchTrackingScreen> {
  final TextEditingController _guiaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSearching = false;
  String? _errorMessage;
  Pedido? _ultimoPedido;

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
      // Si no existe, buscar en la API directamente
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(
              numeroGuia: numeroGuia,
              esConsultaDirecta: true,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'Ingresa el número de guía para rastrear tu pedido',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),

                // Mostrar último pedido si existe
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

                const SizedBox(height: 16),
                TextFormField(
                  controller: _guiaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Número de guía o factura',
                    prefixIcon: const Icon(Icons.qr_code_2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingrese un número de guía';
                    }
                    return null;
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
    super.dispose();
  }
}