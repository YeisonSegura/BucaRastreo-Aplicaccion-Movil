import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';
import 'order_detail.dart';
import 'user_avatar.dart';

// ==========================================
// PANTALLAS ESPECÍFICAS DE CLIENTE
// ==========================================

// ------------------------------------------
// CLIENTE: INICIO / HISTORIAL DE PEDIDOS (ClientHomeScreen)
// (Basado en la imagen 'Inicio')
// ------------------------------------------
class ClientHomeScreen2 extends StatefulWidget {
  final Usuario usuario;
  const ClientHomeScreen2({required this.usuario, super.key});

  @override
  State<ClientHomeScreen2> createState() => _ClientHomeScreen2State();
}

class _ClientHomeScreen2State extends State<ClientHomeScreen2> {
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          UserAvatar(usuario: widget.usuario, mostrarRol: false), // Cliente no muestra rol
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Hola, ${widget.usuario.nombres.split(' ')[0]}',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            const SizedBox(height: 24),

            // Botón de Realizar un Pedido (Mock, basado en la imagen)
            _ActionButton(
              text: 'Realizar un pedido',
              color: successColor,
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            _ActionButton(
              text: 'Rastrear mi pedido ',
              color: primaryColor,
              onPressed: () {
                // Redirige a la ruta con el nombre '/search_tracking'
                Navigator.pushNamed(context, '/search_tracking');
              },
            ),
            const SizedBox(height: 40),
            Text(
              'Historial pedidos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            const Divider(height: 20),

            // Lista dinámica de pedidos
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (pedidos.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'No tienes pedidos registrados',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              )
            else
              ...pedidos.map((pedido) {
                final diferencia = DateTime.now().difference(pedido.fechaCreacion);
                String fechaTexto;

                if (diferencia.inDays == 0) {
                  fechaTexto = 'Hoy';
                } else if (diferencia.inDays == 1) {
                  fechaTexto = 'Hace 1 día';
                } else if (diferencia.inDays < 7) {
                  fechaTexto = 'Hace ${diferencia.inDays} días';
                } else {
                  fechaTexto = DateFormat('MMM dd').format(pedido.fechaCreacion);
                }

                return _OrderTile(
                  orderId: '#${pedido.id}',
                  status: pedido.estado,
                  date: fechaTexto,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => OrderDetailScreen(pedidoId: pedido.id)),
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

  const _ActionButton({required this.text, required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Sub-widget: Tile de Pedido
class _OrderTile extends StatelessWidget {
  final String orderId;
  final String status;
  final String date;
  final VoidCallback onTap;

  const _OrderTile({required this.orderId, required this.status, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(Icons.shopping_cart_outlined, color: primaryColor.withValues(alpha: 0.7)),
        title: Text('Pedido $orderId', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(status),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
