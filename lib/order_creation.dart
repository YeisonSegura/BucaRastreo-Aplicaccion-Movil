import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';
import 'api_service.dart';

// ------------------------------------------
// ADMIN/VENDEDOR: CREACIÓN DE PEDIDOS (OrderCreationScreen)
// (Nueva, para la gestión de pedidos)
// ------------------------------------------
class OrderCreationScreen extends StatefulWidget {
  final Usuario usuario;
  const OrderCreationScreen({required this.usuario, super.key});

  @override
  State<OrderCreationScreen> createState() => _OrderCreationScreenState();
}

class _OrderCreationScreenState extends State<OrderCreationScreen> {
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _linkPedidoController = TextEditingController();

  Usuario? _clienteSeleccionado;
  List<Usuario> _clientes = [];

  @override
  void initState() {
    super.initState();
    _cargarClientes();
  }

  Future<void> _cargarClientes() async {
    final apiService = ApiService();
    final clientes = await apiService.obtenerClientesVendedor(widget.usuario.id);
    setState(() {
      _clientes = clientes;
      if (_clientes.isNotEmpty) {
        _clienteSeleccionado = _clientes[0];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Nuevo Pedido'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Datos del Cliente',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
            ),
            const Divider(),

            // Dropdown de selección de cliente
            if (_clientes.isEmpty)
              const Text('No hay clientes disponibles', style: TextStyle(color: Colors.red))
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Usuario>(
                    isExpanded: true,
                    value: _clienteSeleccionado,
                    hint: const Text('Seleccionar Cliente'),
                    items: _clientes.map<DropdownMenuItem<Usuario>>((Usuario cliente) {
                      return DropdownMenuItem<Usuario>(
                        value: cliente,
                        child: Text('${cliente.nombres} - ${cliente.correo ?? cliente.email ?? 'Sin correo'}'),
                      );
                    }).toList(),
                    onChanged: (Usuario? newValue) {
                      setState(() {
                        _clienteSeleccionado = newValue;
                      });
                    },
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Mostrar información del cliente seleccionado
            if (_clienteSeleccionado != null) ...[
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cliente: ${_clienteSeleccionado!.nombres}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Ciudad: ${_clienteSeleccionado!.ciudad ?? 'No especificada'}'),
                      Text('Documento: ${_clienteSeleccionado!.numeroDocumento ?? 'No registrado'}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección de Entrega',
                border: OutlineInputBorder(),
                hintText: 'Ingrese la dirección de entrega',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 30),

            const Text(
              'Detalles del Pedido',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
            ),
            const Divider(),

            TextField(
              controller: _linkPedidoController,
              decoration: const InputDecoration(
                labelText: 'Link del Pedido (PDF en Drive)',
                border: OutlineInputBorder(),
                hintText: 'https://drive.google.com/file/d/...',
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Nota: Por el momento no se manejan productos individuales. El link del pedido debe contener el detalle completo.',
              style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 40),

            // Botón de Confirmación
            ElevatedButton(
              onPressed: _clienteSeleccionado == null ? null : () async {
                if (_direccionController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor ingrese la dirección de entrega')),
                  );
                  return;
                }

                final apiService = ApiService();
                final nuevoPedidoId = await apiService.crearPedido(
                  clienteId: _clienteSeleccionado!.id,
                  numeroGuia: '',
                  transportadora: 'Copetran',
                  linkPedido: _linkPedidoController.text.trim().isEmpty ? null : _linkPedidoController.text.trim(),
                );

                if (nuevoPedidoId != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Pedido #$nuevoPedidoId creado con éxito'),
                      backgroundColor: successColor,
                    ),
                  );
                  // Volver a la pantalla anterior
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error al crear el pedido'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Crear Pedido', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
