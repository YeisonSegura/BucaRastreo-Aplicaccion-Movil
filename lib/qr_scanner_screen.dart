import 'dart:io';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:proyectoappmovil/auth_service.dart';
import 'package:proyectoappmovil/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ============================================================================
// PANTALLA DE ESCANEO DE QR
// Para confirmar entregas escaneando el código QR
// ============================================================================

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String? scannedCode;
  bool isProcessing = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    }
    controller?.resumeCamera();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
    });

    controller.scannedDataStream.listen((scanData) {
      if (!isProcessing && scanData.code != null) {
        setState(() {
          scannedCode = scanData.code;
          isProcessing = true;
        });
        _validarQR(scanData.code!);
      }
    });
  }

  Future<void> _validarQR(String codigo) async {
    final authService = AuthService();

    try {
      // Pausar la cámara mientras procesamos
      await controller?.pauseCamera();

      // Validar formato del código QR antes de enviarlo
      if (codigo.isEmpty || codigo.length < 5) {
        if (!mounted) return;
        _mostrarResultado(
          false,
          'Código inválido',
          'El código QR escaneado no tiene un formato válido. Por favor, intenta de nuevo.',
        );
        return;
      }

      print('🔍 Validando código QR: $codigo');

      final headers = authService.getAuthHeaders();
      headers['Content-Type'] = 'application/json';

      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/api/qr/validar'),
        headers: headers,
        body: jsonEncode({'codigo': codigo}), // Backend espera 'codigo'
      ).timeout(const Duration(seconds: 15));

      print('📥 Respuesta del servidor: ${response.statusCode}');
      print('📄 Cuerpo de respuesta: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          // QR válido, confirmación exitosa
          final pedidoInfo = data['pedido'];
          _mostrarResultado(
            true,
            '¡Entrega confirmada!',
            'Tu pedido #${pedidoInfo['id']} ha sido confirmado exitosamente.\n\n'
                'Guía: ${pedidoInfo['numero_guia'] ?? 'N/A'}',
          );
        } else {
          // Error devuelto por el backend
          _mostrarResultado(
            false,
            'Error de validación',
            data['error'] ?? data['message'] ?? 'No se pudo validar el código QR',
          );
        }
      } else if (response.statusCode == 404) {
        _mostrarResultado(
          false,
          'Código no encontrado',
          'El código QR escaneado no corresponde a ningún pedido activo.',
        );
      } else {
        final data = jsonDecode(response.body);
        _mostrarResultado(
          false,
          'Error del servidor',
          data['error'] ?? data['message'] ?? 'Error al validar el código QR. Intenta nuevamente.',
        );
      }
    } on FormatException {
      if (!mounted) return;
      _mostrarResultado(
        false,
        'Error de formato',
        'La respuesta del servidor no es válida. Por favor, contacta a soporte.',
      );
    } catch (e) {
      print('❌ Error al validar QR: $e');
      if (!mounted) return;
      _mostrarResultado(
        false,
        'Error de conexión',
        'No se pudo conectar con el servidor. Verifica tu conexión a internet e intenta nuevamente.',
      );
    }
  }

  void _mostrarResultado(bool exito, String titulo, String mensaje) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                exito ? Icons.check_circle : Icons.error,
                color: exito ? Colors.green : Colors.red,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titulo,
                  style: TextStyle(
                    color: exito ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar dialog
                if (exito) {
                  // Si fue exitoso, volver a la pantalla anterior
                  Navigator.of(context).pop(true);
                } else {
                  // Si hubo error, permitir escanear de nuevo
                  setState(() {
                    isProcessing = false;
                    scannedCode = null;
                  });
                  controller?.resumeCamera();
                }
              },
              child: Text(exito ? 'Aceptar' : 'Reintentar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear código QR'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () async {
              await controller?.toggleFlash();
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () async {
              await controller?.flipCamera();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: primaryColor,
                    borderRadius: 10,
                    borderLength: 30,
                    borderWidth: 10,
                    cutOutSize: 250,
                  ),
                ),
                if (isProcessing)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Validando código...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.qr_code_scanner,
                      size: 40,
                      color: primaryColor,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Coloca el código QR dentro del marco',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'El código QR debe estar pegado en tu paquete',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
