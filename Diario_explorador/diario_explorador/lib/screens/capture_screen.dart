import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/viaje_model.dart';
import '../providers/diario_provider.dart';
import '../widgets/camera_view.dart';
import '../widgets/location_view.dart';

// Pantalla 3: Muestra resumen del viaje, consume la API wttr.in e integra GPS y Cámara.
class CaptureScreen extends StatefulWidget {
  final String lugar;
  final String ciudad;
  final String resena;
  final int calificacion;
  final bool recomendado;
  final String categoria;

  const CaptureScreen({
    super.key,
    this.lugar = 'Restaurante Ichiran',
    this.ciudad = 'Tokio',
    this.categoria = 'Restaurantes',
    this.resena = 'Excelente experiencia y comida deliciosa.',
    this.calificacion = 9,
    this.recomendado = true,
  });

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final TextEditingController _ciudadController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Al iniciar la pantalla se consulta la API wttr.in con la ciudad recibida desde Pantalla 2.
    Future.microtask(
      () => context.read<DiarioProvider>().buscarClimaPorCiudad(widget.ciudad),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se usa Provider (context.watch) para escuchar el modo oscuro y los datos de la API.
    final diarioProvider = context.watch<DiarioProvider>();
    final esOscuro = diarioProvider.esModoOscuro;

    final colorFondo = esOscuro ? Colors.grey[900] : Colors.white;
    final colorTarjeta = esOscuro ? Colors.grey[800] : Colors.teal[50];
    final colorTexto = esOscuro ? Colors.white : Colors.black;

    // Estructura if / else para mostrar si el lugar fue recomendado o no.
    String textoRecomendado = '';
    Color colorRecomendado = Colors.black;

    if (widget.recomendado == true) {
      textoRecomendado = 'Recomendado';
      colorRecomendado = Colors.green;
    } else {
      textoRecomendado = 'No recomendado';
      colorRecomendado = Colors.red;
    }

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Evidencia y Clima'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        // En este widget se usa Provider y SharedPreferences para cambiar y guardar el modo oscuro.
        actions: [
          IconButton(
            icon: Icon(esOscuro ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              context.read<DiarioProvider>().cambiarTema();
            },
            tooltip: 'Cambiar Tema',
          ),
        ],
      ),
      // Se usa SingleChildScrollView para evitar desbordamientos al deslizar o abrir el teclado.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjeta con los datos recibidos desde la Pantalla 2 mediante navegación.
            Card(
              color: colorTarjeta,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.place, color: Colors.teal),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.lugar,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ciudad: ${widget.ciudad}',
                      style: TextStyle(fontSize: 16, color: colorTexto),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Categoría: ${widget.categoria}',
                      style: TextStyle(fontSize: 15, color: colorTexto),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Reseña: ${widget.resena}',
                      style: TextStyle(fontSize: 15, color: colorTexto),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Calificación: ${widget.calificacion} / 10',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
                          ),
                        ),
                        Text(
                          textoRecomendado,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorRecomendado,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // En este Card se muestran los resultados de la API REST (wttr.in) y su buscador.
            Card(
              color: colorTarjeta,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Clima Actual en ${diarioProvider.nombreCiudad}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorTexto,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),

                    // Evalúa los estados de la petición HTTP (cargando, error o éxito).
                    if (diarioProvider.cargandoClima)
                      const CircularProgressIndicator()
                    else if (diarioProvider.errorClima != null)
                      Text(
                        diarioProvider.errorClima!,
                        style: const TextStyle(color: Colors.red),
                      )
                    else if (diarioProvider.clima != null)
                      Column(
                        children: [
                          Text(
                            'Coordenadas destino: ${diarioProvider.latitud}, ${diarioProvider.longitud}',
                            style: TextStyle(fontSize: 14, color: colorTexto),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Temperatura: ${diarioProvider.clima!.temperatura} °C',
                            style: TextStyle(fontSize: 16, color: colorTexto),
                          ),
                          Text(
                            'Viento: ${diarioProvider.clima!.velocidadViento} km/h',
                            style: TextStyle(fontSize: 16, color: colorTexto),
                          ),
                        ],
                      ),

                    const SizedBox(height: 12),

                    // Buscador dinámico con TextField e IconButton para consultar otra ciudad.
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ciudadController,
                            style: TextStyle(color: colorTexto),
                            decoration: const InputDecoration(
                              hintText: 'Buscar otra ciudad...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.search),
                          color: colorTexto,
                          onPressed: () {
                            context.read<DiarioProvider>().buscarClimaPorCiudad(
                              _ciudadController.text,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Se mandan a llamar los widgets separados de GPS y Cámara (lib/widgets/).
            const LocationView(),
            const SizedBox(height: 16),
            const CameraView(),

            const SizedBox(height: 24),

            // En este botón se guarda el viaje completo con Provider y se regresa al inicio con Navigator.pop.
            ElevatedButton.icon(
              onPressed: () {
                final provider = context.read<DiarioProvider>();

                final nuevoViaje = ViajeModel(
                  lugar: widget.lugar,
                  ciudad: widget.ciudad,
                  categoria: widget.categoria,
                  resena: widget.resena,
                  calificacion: widget.calificacion,
                  recomendado: widget.recomendado,
                  rutaFoto: provider.fotoActual,
                  coordenadas: provider.ubicacionActual,
                );

                provider.agregarViaje(nuevoViaje);
                print('Viaje guardado en el diario');

                // Cierra Pantalla 3 y Pantalla 2 para volver a la portada (Pantalla 1).
                Navigator.pop(context);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: const Text('Guardar en Diario'),
            ),

            const SizedBox(height: 12),

            // En este botón se usa Navigator.pop para regresar únicamente al formulario (Pantalla 2).
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver al formulario'),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
