import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/clima_model.dart';
import '../models/viaje_model.dart';

// Estado global con Provider (ChangeNotifier): maneja SharedPreferences, viajes y la API wttr.in.
class DiarioProvider extends ChangeNotifier {
  static const String _claveModoOscuro = 'modo_oscuro';
  static const String _claveNombre = 'nombre_usuario';
  static const String _claveTotalViajes = 'total_viajes';
  static const String _claveViajes = 'lista_viajes';

  bool _esModoOscuro = false;
  String _nombreUsuario = 'Explorador';
  int _totalViajes = 0;

  // Colección List que guarda todos los viajes registrados y ahora persiste en SharedPreferences.
  List<ViajeModel> _viajes = [];

  // Variables temporales para unir la foto y el GPS capturados en Pantalla 3.
  String? _fotoActual;
  String? _ubicacionActual;

  // Variables de estado para el consumo de la API REST (wttr.in).
  ClimaModel? _clima;
  bool _cargandoClima = false;
  String? _errorClima;
  String _nombreCiudad = '';
  double _latitud = 0.0;
  double _longitud = 0.0;

  // Getters de estado general.
  bool get esModoOscuro => _esModoOscuro;
  String get nombreUsuario => _nombreUsuario;
  int get totalViajes => _totalViajes;
  List<ViajeModel> get viajes => _viajes;
  String? get fotoActual => _fotoActual;
  String? get ubicacionActual => _ubicacionActual;

  // Getters para leer los datos y estado de la API del clima.
  ClimaModel? get clima => _clima;
  bool get cargandoClima => _cargandoClima;
  String? get errorClima => _errorClima;
  String get nombreCiudad => _nombreCiudad;
  double get latitud => _latitud;
  double get longitud => _longitud;

  // Constructor: carga los datos de SharedPreferences al abrir la app.
  DiarioProvider() {
    _cargarPreferencias();
  }

  // Lee el tema, nombre y lista de viajes guardados en SharedPreferences al iniciar la app.
  Future<void> _cargarPreferencias() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      bool? temaGuardado = prefs.getBool(_claveModoOscuro);
      if (temaGuardado != null) {
        _esModoOscuro = temaGuardado;
      } else {
        _esModoOscuro = false;
      }

      String? nombreGuardado = prefs.getString(_claveNombre);
      if (nombreGuardado != null) {
        _nombreUsuario = nombreGuardado;
      } else {
        _nombreUsuario = 'Explorador';
      }

      // Lee la lista de textos JSON y reconstruye cada ViajeModel usando un bucle for.
      List<String>? viajesGuardados = prefs.getStringList(_claveViajes);
      if (viajesGuardados != null) {
        _viajes = [];
        for (int i = 0; i < viajesGuardados.length; i++) {
          Map<String, dynamic> mapaViaje = jsonDecode(viajesGuardados[i]);
          _viajes.add(ViajeModel.fromJson(mapaViaje));
        }
      } else {
        _viajes = [];
      }

      // Sincroniza el contador con la cantidad real de viajes cargados en la lista.
      _totalViajes = _viajes.length;

      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar preferencias: $e');
    }
  }

  // Guarda el modo oscuro en SharedPreferences.
  Future<void> _guardarTema() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_claveModoOscuro, _esModoOscuro);
    } catch (e) {
      debugPrint('Error al guardar tema: $e');
    }
  }

  // Guarda el nombre del usuario en SharedPreferences.
  Future<void> _guardarNombre() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_claveNombre, _nombreUsuario);
    } catch (e) {
      debugPrint('Error al guardar nombre: $e');
    }
  }

  // Guarda el contador total de viajes en SharedPreferences.
  Future<void> _guardarTotalViajes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_claveTotalViajes, _totalViajes);
    } catch (e) {
      debugPrint('Error al guardar total de viajes: $e');
    }
  }

  // Convierte la lista de viajes a textos JSON con un bucle for y la guarda en SharedPreferences.
  Future<void> _guardarViajes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> listaTextos = [];

      for (int i = 0; i < _viajes.length; i++) {
        String viajeJson = jsonEncode(_viajes[i].toJson());
        listaTextos.add(viajeJson);
      }

      await prefs.setStringList(_claveViajes, listaTextos);
    } catch (e) {
      debugPrint('Error al guardar viajes: $e');
    }
  }

  void cambiarTema() {
    _esModoOscuro = !_esModoOscuro;
    notifyListeners();
    _guardarTema();
  }

  void guardarNombre(String nuevoNombre) {
    _nombreUsuario = nuevoNombre;
    notifyListeners();
    _guardarNombre();
  }

  void guardarFotoActual(String ruta) {
    _fotoActual = ruta;
    notifyListeners();
  }

  void guardarUbicacionActual(String ubicacion) {
    _ubicacionActual = ubicacion;
    notifyListeners();
  }

  // Agrega el viaje, actualiza el contador, guarda ambos en SharedPreferences y limpia foto/GPS.
  void agregarViaje(ViajeModel viaje) {
    _viajes.add(viaje);
    _totalViajes = _viajes.length;
    _fotoActual = null;
    _ubicacionActual = null;
    notifyListeners();
    _guardarViajes();
    _guardarTotalViajes();
  }

  // Elimina un viaje de la lista global, actualiza SharedPreferences y avisa con notifyListeners().
  void eliminarViaje(ViajeModel viaje) {
    _viajes.remove(viaje);
    _totalViajes = _viajes.length;
    notifyListeners();
    _guardarViajes();
    _guardarTotalViajes();
  }

  // Consumo de API REST (wttr.in): usa Future, async, await, http.get, jsonDecode y try-catch.
  Future<void> buscarClimaPorCiudad(String nombreCiudad) async {
    _cargandoClima = true;
    _errorClima = null;
    notifyListeners();

    try {
      if (nombreCiudad == '') {
        _errorClima = 'Ciudad no encontrada';
        return;
      }

      // Petición HTTP GET sin registro que devuelve coordenadas y clima en formato JSON.
      final url = Uri.parse('https://wttr.in/$nombreCiudad?format=j1');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['nearest_area'] == null ||
            (data['nearest_area'] as List).isEmpty ||
            data['current_condition'] == null ||
            (data['current_condition'] as List).isEmpty) {
          _errorClima = 'Ciudad no encontrada';
          return;
        }

        // Extrae coordenadas y nombre oficial de la ciudad devuelta por la API.
        final area = data['nearest_area'][0];
        _latitud = double.parse(area['latitude'].toString());
        _longitud = double.parse(area['longitude'].toString());
        _nombreCiudad = area['areaName'][0]['value'];

        // Deserializa temperatura y viento usando ClimaModel.
        _clima = ClimaModel.fromJson(data);
      } else if (response.statusCode == 404) {
        _errorClima = 'Ciudad no encontrada';
      } else {
        _errorClima = 'Error al obtener clima (Código: ${response.statusCode})';
      }
    } catch (e) {
      _errorClima = 'Error de conexión a la red';
    } finally {
      _cargandoClima = false;
      notifyListeners();
    }
  }
}
