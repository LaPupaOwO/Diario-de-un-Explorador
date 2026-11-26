// Fundamentos de Dart: clase modelo con toJson y fromJson para guardarla en SharedPreferences.
class ViajeModel {
  final String lugar;
  final String ciudad;
  final String categoria;
  final String resena;
  final int calificacion;
  final bool recomendado;
  final String? rutaFoto;
  final String? coordenadas;

  ViajeModel({
    required this.lugar,
    required this.ciudad,
    this.categoria = 'Restaurantes',
    required this.resena,
    required this.calificacion,
    required this.recomendado,
    this.rutaFoto,
    this.coordenadas,
  });

  // Convierte el viaje a Map (JSON) para guardarlo como texto.
  Map<String, dynamic> toJson() {
    return {
      'lugar': lugar,
      'ciudad': ciudad,
      'categoria': categoria,
      'resena': resena,
      'calificacion': calificacion,
      'recomendado': recomendado,
      'rutaFoto': rutaFoto,
      'coordenadas': coordenadas,
    };
  }

  // Reconstruye el viaje desde el Map leído de SharedPreferences.
  factory ViajeModel.fromJson(Map<String, dynamic> json) {
    String categoriaGuardada = 'Restaurantes';
    if (json['categoria'] != null) {
      categoriaGuardada = json['categoria'];
    }

    return ViajeModel(
      lugar: json['lugar'],
      ciudad: json['ciudad'],
      categoria: categoriaGuardada,
      resena: json['resena'],
      calificacion: json['calificacion'],
      recomendado: json['recomendado'],
      rutaFoto: json['rutaFoto'],
      coordenadas: json['coordenadas'],
    );
  }
}
