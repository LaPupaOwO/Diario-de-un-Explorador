import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/diario_provider.dart';
import '../services/location_service.dart';

// Widget con StatefulWidget y setState para mostrar las coordenadas GPS en tiempo real.
class LocationView extends StatefulWidget {
  const LocationView({super.key});

  @override
  State<LocationView> createState() => _LocationViewState();
}

class _LocationViewState extends State<LocationView> {
  final LocationService _locationService = LocationService();
  String _locationMessage = 'Presiona el botón para obtener tu ubicación';
  bool _isLoading = false;

  // Consulta el GPS de forma asíncrona con try-catch-finally y actualiza la vista.
  Future<void> _fetchLocation() async {
    setState(() {
      _isLoading = true;
      _locationMessage = 'Obteniendo coordenadas exactas...';
    });

    try {
      String coordenadas = await _locationService.obtenerDireccionActual();
      DateTime ahora = DateTime.now();
      String hora = '${ahora.hour}:${ahora.minute}:${ahora.second}';

      // Se usa Provider (context.read) para guardar las coordenadas temporales del viaje.
      context.read<DiarioProvider>().guardarUbicacionActual(coordenadas);

      setState(() {
        _locationMessage = 'Coordenadas:\n$coordenadas\nHora: $hora';
      });
    } catch (e) {
      setState(() {
        _locationMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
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
              'Módulo de GPS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorTexto,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _locationMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: colorTexto),
            ),
            const SizedBox(height: 15),
            // Muestra CircularProgressIndicator mientras consulta el sensor GPS.
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _fetchLocation,
                    icon: const Icon(Icons.location_on),
                    label: const Text('Obtener Ubicación'),
                  ),
          ],
        ),
      ),
    );
  }
}
