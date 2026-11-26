import 'package:geolocator/geolocator.dart';

// Servicio de hardware que valida permisos y consulta el sensor GPS con geolocator.
class LocationService {
  // Función asíncrona (Future / async / await) que obtiene las coordenadas en tiempo real.
  Future<String> obtenerDireccionActual() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Los servicios de ubicación están desactivados.';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Los permisos de ubicación fueron denegados.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Los permisos están denegados permanentemente.';
    }

    // Se invoca el sensor GPS para obtener latitud y longitud con alta precisión.
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    return 'Latitud: ${position.latitude}\nLongitud: ${position.longitude}';
  }
}
