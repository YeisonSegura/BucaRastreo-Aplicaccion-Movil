import 'package:flutter/material.dart';
import 'constants.dart';
import 'api_service.dart';

// ============================================================================
// BODEGUERO: ASIGNAR NÚMERO DE GUÍA A UN PEDIDO
// ============================================================================

class AssignGuideScreen extends StatefulWidget {
  final int pedidoId;
  final String numeroPedido;
  final String? numeroGuiaActual;

  const AssignGuideScreen({
    required this.pedidoId,
    required this.numeroPedido,
    this.numeroGuiaActual,
    super.key,
  });

  @override
  State<AssignGuideScreen> createState() => _AssignGuideScreenState();
}

class _AssignGuideScreenState extends State<AssignGuideScreen> {
  final TextEditingController _guiaController = TextEditingController();
  String? _transportadoraSeleccionada;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _transportadoras = [
    {'nombre': 'Copetran', 'id': 1},
    {'nombre': 'Cotrasmagdalena', 'id': 2},
    {'nombre': 'Trasmoralar', 'id': 3},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.numeroGuiaActual != null &&
        widget.numeroGuiaActual!.isNotEmpty) {
      _guiaController.text = widget.numeroGuiaActual!;
    }
  }

  @override
  void dispose() {
    _guiaController.dispose();
    super.dispose();
  }

  Future<void> _guardarGuia() async {
    if (_guiaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa el número de guía'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_transportadoraSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona la transportadora'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final transportadoraId =
          _transportadoras.firstWhere(
                (t) => t['nombre'] == _transportadoraSeleccionada,
              )['id']
              as int;

      final success = await ApiService().asignarNumeroGuia(
        pedidoId: widget.pedidoId,
        numeroGuia: _guiaController.text.trim(),
        transportadoraId: transportadoraId,
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Guía ${_guiaController.text.trim()} asignada exitosamente',
            ),
            backgroundColor: successColor,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al asignar la guía. Intenta nuevamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asignar Número de Guía'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info del pedido
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory_2_outlined, color: primaryColor),
                  const SizedBox(width: 12),
                  Text(
                    'Pedido ${widget.numeroPedido}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Número de Guía',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _guiaController,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                hintText: 'Ej: 12345678',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.qr_code_scanner),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Transportadora',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _transportadoraSeleccionada,
                  hint: const Text('Seleccionar transportadora'),
                  items: _transportadoras.map((t) {
                    return DropdownMenuItem<String>(
                      value: t['nombre'] as String,
                      child: Text(t['nombre'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _transportadoraSeleccionada = value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _guardarGuia,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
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
                          Text('Guardando...', style: TextStyle(fontSize: 16)),
                        ],
                      )
                    : const Text(
                        'Guardar Guía',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
