import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/diario_provider.dart';
import '../services/camera_service.dart';

// Widget con StatefulWidget y setState para capturar y mostrar la foto en la UI.
class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  final CameraService _cameraService = CameraService();
  String? _imagePath;

  // Abre la cámara con CameraService y actualiza la ruta de la imagen con setState.
  Future<void> _capturePhoto() async {
    String? path = await _cameraService.takePicture();
    if (path != null) {
      // Se usa Provider (context.read) para guardar la ruta temporal de la foto.
      context.read<DiarioProvider>().guardarFotoActual(path);

      setState(() {
        _imagePath = path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = context.watch<DiarioProvider>().esModoOscuro;
    final colorTarjeta = esOscuro ? Colors.grey[800] : Colors.teal[50];
    final colorTexto = esOscuro ? Colors.white : Colors.black;

    return Card(
      color: colorTarjeta,
      elevation: 3,
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Módulo de Cámara',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorTexto,
              ),
            ),
            const SizedBox(height: 10),
            // Muestra la foto capturada usando Image.file o un cuadro gris si aún no hay foto.
            _imagePath != null
                ? Image.file(
                    File(_imagePath!),
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 150,
                    width: 150,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.camera_alt,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _capturePhoto,
              icon: const Icon(Icons.camera),
              label: const Text('Tomar Fotografía'),
            ),
          ],
        ),
      ),
    );
  }
}
