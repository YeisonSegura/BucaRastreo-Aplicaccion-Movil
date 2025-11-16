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

      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/api/qr/validar'),
        headers: authService.getAuthHeaders(),
        body: jsonEncode({'codigo': codigo}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && data['success'] == true) {
        // QR válido, confirmación exitosa
        _mostrarResultado(
          true,
          '¡Entrega confirmada!',
          'Tu pedido ${data['pedido']['numero_pedido']} ha sido confirmado exitosamente.',
        );
      } else {
        // Error al validar QR
        _mostrarResultado(
          false,
          'Error',
          data['error'] ?? 'No se pudo validar el código QR',
        );
      }
    } catch (e) {
      if (!mounted) return;
      _mostrarResultado(
        false,
        'Error de conexión',
        'No se pudo conectar con el servidor. Intenta nuevamente.',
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
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.qr_code_scanner,
                    size: 48,
                    color: primaryColor,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Coloca el código QR dentro del marco',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'El código QR debe estar pegado en tu paquete',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
