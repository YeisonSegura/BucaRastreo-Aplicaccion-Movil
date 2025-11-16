import 'package:flutter/material.dart';
import 'constants.dart';
import 'api_service.dart';
import 'models.dart';

// ------------------------------------------
// CLIENTE: CONFIRMACIÓN DE ENTREGA CON QR (QRConfirmationScreen)
// (Basado en la imagen 'salida/Entregado')
// ------------------------------------------
class QRConfirmationScreen extends StatefulWidget {
  final int pedidoId;
  const QRConfirmationScreen({required this.pedidoId, super.key});

  @override
  State<QRConfirmationScreen> createState() => _QRConfirmationScreenState();
}

class _QRConfirmationScreenState extends State<QRConfirmationScreen> {
  Pedido? _pedido;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedido();
  }

  Future<void> _cargarPedido() async {
    final apiService = ApiService();
    final pedido = await apiService.obtenerPedidoPorId(widget.pedidoId);
    setState(() {
      _pedido = pedido;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Confirmación de Entrega')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final pedido = _pedido;

    if (pedido == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Pedido no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación de Entrega'),
        centerTitle: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Escanea el QR de tu pedido para confirmar la entrega.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: textColor),
              ),
              const SizedBox(height: 30),

              // Área de escaneo QR (Simulación)
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: primaryColor, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_2_outlined, size: 180, color: primaryColor.withValues(alpha: 0.8)),
                      const SizedBox(height: 10),
                      Text(
                        'Código QR:\n${pedido.codigoQR ?? "N/A"}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Botón de confirmación (Simulado, para demostrar el flujo post-escaneo)
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: successColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.check, color: Colors.white, size: 30),
                  onPressed: () async {
                    // Actualizar el estado del pedido a "Entregado"
                    final apiService = ApiService();
                    final exito = await apiService.actualizarEstadoPedido(
                      pedidoId: widget.pedidoId,
                      nuevoEstado: 'Entregado',
                    );

                    if (exito) {
                      // Simular la confirmación de entrega
                      _showPostConfirmationDialog(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Error al confirmar la entrega'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPostConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: const Icon(Icons.thumb_up_alt_outlined, color: successColor, size: 40),
          title: const Text('¡Gracias por tu Confianza!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hemos registrado la entrega de tu pedido. ¿Quieres hacer una encuesta de satisfacción?'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Cierra el modal
                  // Navegar a la pantalla de calificación/encuesta
                  // Esto podría ser un nuevo widget, pero lo simplificamos aquí
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Navegando a Encuesta de Satisfacción...')),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white),
                child: const Text('Sí, calificar mi experiencia'),
              ),
              TextButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), // Volver al inicio
                child: const Text('Ahora no'),
              ),
            ],
          ),
        );
      },
    );
  }
}
