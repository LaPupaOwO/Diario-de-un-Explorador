// Modelo de datos para deserializar el JSON de la API wttr.in a un objeto de Dart.
class ClimaModel {
  // Guarda la velocidad del viento y la temperatura como números decimales.
  final double temperatura;
  final double velocidadViento;

  ClimaModel({
    required this.temperatura,
    required this.velocidadViento,
  });

  // Convierte el mapa JSON de wttr.in (etiqueta current_condition) en un ClimaModel.
  factory ClimaModel.fromJson(Map<String, dynamic> json) {
    final current = json['current_condition'][0] as Map<String, dynamic>;

    // Convierte el texto de temperatura y viento a números decimales.
    return ClimaModel(
      temperatura: double.parse(current['temp_C'].toString()),
      velocidadViento: double.parse(current['windspeedKmph'].toString()),
    );
  }
}