import 'package:flutter/material.dart';
import 'constants.dart';
import 'api_service.dart';

// ============================================================================
// CLIENTE: CONFIRMAR RECEPCIÓN DEL PEDIDO
// ============================================================================

class DeliveryConfirmationScreen extends StatefulWidget {
  final int pedidoId;
  final String numeroPedido;
  final String? numeroGuia;
  final String? transportadora;

  const DeliveryConfirmationScreen({
    required this.pedidoId,
    required this.numeroPedido,
    this.numeroGuia,
    this.transportadora,
    super.key,
  });

  @override
  State<DeliveryConfirmationScreen> createState() =>
      _DeliveryConfirmationScreenState();
}

class _DeliveryConfirmationScreenState
    extends State<DeliveryConfirmationScreen> {
  bool _isConfirming = false;
  bool _confirmed = false;

  Future<void> _confirmarEntrega() async {
    setState(() => _isConfirming = true);

    try {
      final success = await ApiService().confirmarEntrega(widget.pedidoId);

      if (!mounted) return;

      if (success) {
        setState(() {
          _isConfirming = false;
          _confirmed = true;
        });
      } else {
        setState(() => _isConfirming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al confirmar la entrega. Intenta nuevamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isConfirming = false);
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
        title: const Text('Confirmar Recepción'),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _confirmed ? _buildSuccessView(theme) : _buildConfirmView(theme),
      ),
    );
  }

  Widget _buildConfirmView(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),

        // Ícono
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_shipping_outlined,
              size: 64,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Info del pedido
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  icon: Icons.receipt_long_outlined,
                  label: 'Pedido',
                  value: widget.numeroPedido,
                ),
                if (widget.numeroGuia != null &&
                    widget.numeroGuia!.isNotEmpty) ...[
                  const Divider(height: 16),
                  _InfoRow(
                    icon: Icons.pin_outlined,
                    label: 'Número de guía',
                    value: widget.numeroGuia!,
                  ),
                ],
                if (widget.transportadora != null &&
                    widget.transportadora!.isNotEmpty) ...[
                  const Divider(height: 16),
                  _InfoRow(
                    icon: Icons.business_outlined,
                    label: 'Transportadora',
                    value: widget.transportadora!,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        Text(
          '¿Confirmás que recibiste este pedido?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Esta acción no se puede deshacer. Al confirmar, quedará registrado que recibiste tu pedido.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        const Spacer(),

        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _isConfirming ? null : _confirmarEntrega,
            icon: _isConfirming
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(
              _isConfirming ? 'Confirmando...' : 'Sí, confirmar recepción',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: successColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isConfirming ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Cancelar',
            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSuccessView(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: successColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 80,
              color: successColor,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '¡Entrega confirmada!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: successColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Has confirmado la recepción del pedido ${widget.numeroPedido}.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 40),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: successColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Volver',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: primaryColor),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
