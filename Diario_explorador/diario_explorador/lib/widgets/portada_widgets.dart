import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/viaje_model.dart';
import '../providers/diario_provider.dart';

// Widgets complejos de la Pantalla 1 (Stack, GridView con filtro y ListView desplegable).
// Se usa StatefulWidget para manejar con setState la categoría elegida y el botón Ver más/Ver menos.
class PortadaWidgets extends StatefulWidget {
  const PortadaWidgets({super.key});

  @override
  State<PortadaWidgets> createState() => _PortadaWidgetsState();
}

class _PortadaWidgetsState extends State<PortadaWidgets> {
  // Variables de estado local: inicia vacío para no mostrar viajes hasta tocar una categoría.
  String _categoriaSeleccionada = '';
  int _indiceAbierto = -1;

  @override
  Widget build(BuildContext context) {
    // Se usa Provider (context.watch) para escuchar el modo oscuro y la lista de viajes.
    final diarioProvider = context.watch<DiarioProvider>();
    final esOscuro = diarioProvider.esModoOscuro;

    final colorTexto = esOscuro ? Colors.white : Colors.black;
    final colorTarjeta = esOscuro ? Colors.grey[800] : Colors.teal[50];

    // Colecciones (List) con las 4 categorías e íconos para el GridView.
    final List<String> categorias = [
      'Restaurantes',
      'Museos',
      'Naturaleza',
      'Ciudades',
    ];
    final List<IconData> iconosCategorias = [
      Icons.restaurant,
      Icons.museum,
      Icons.park,
      Icons.location_city,
    ];

    // Bucle for (Fundamentos de Dart) para filtrar únicamente los viajes de la categoría elegida.
    List<ViajeModel> viajesFiltrados = [];
    for (int i = 0; i < diarioProvider.viajes.length; i++) {
      if (diarioProvider.viajes[i].categoria == _categoriaSeleccionada) {
        viajesFiltrados.add(diarioProvider.viajes[i]);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En este widget se usa Stack y Positioned para superponer título e ícono sobre la imagen.
        Stack(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.teal.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.network(
                'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=800',
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Mis Aventuras y Recuerdos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 12,
              right: 12,
              child: Icon(Icons.explore, color: Colors.white, size: 32),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Text(
          'Categorías de Viaje',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colorTexto,
          ),
        ),
        const SizedBox(height: 10),

        // GridView.builder con botones interactivos que filtran la lista de abajo con setState.
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.3,
          ),
          itemCount: categorias.length,
          itemBuilder: (context, index) {
            Color? colorBoton = colorTarjeta;
            Color colorContenido = colorTexto;

            if (_categoriaSeleccionada == categorias[index]) {
              colorBoton = Colors.teal;
              colorContenido = Colors.white;
            }

            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorBoton,
                foregroundColor: colorContenido,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () {
                setState(() {
                  // Si presiona la misma categoría la oculta; si presiona otra la selecciona.
                  if (_categoriaSeleccionada == categorias[index]) {
                    _categoriaSeleccionada = '';
                  } else {
                    _categoriaSeleccionada = categorias[index];
                  }
                  _indiceAbierto = -1;
                });
              },
              icon: Icon(iconosCategorias[index]),
              label: Text(categorias[index]),
            );
          },
        ),

        const SizedBox(height: 20),

        Text(
          'Mis Reseñas Guardadas',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colorTexto,
          ),
        ),
        const SizedBox(height: 10),

        // Condicionales if / else para mostrar aviso inicial, categoría vacía o la lista filtrada.
        if (_categoriaSeleccionada == '')
          Card(
            color: colorTarjeta,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.touch_app, color: Colors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Presiona una categoría arriba para ver tus viajes guardados.',
                      style: TextStyle(color: colorTexto),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (viajesFiltrados.length == 0)
          Card(
            color: colorTarjeta,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Colors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Aún no tienes viajes registrados en $_categoriaSeleccionada.',
                      style: TextStyle(color: colorTexto),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          // ListView.builder conectado a Provider con botón de eliminar y vista Ver más / Ver menos.
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: viajesFiltrados.length,
            itemBuilder: (context, index) {
              final viaje = viajesFiltrados[index];
              final bool estaAbierto = _indiceAbierto == index;

              String textoRecomendado = '';
              Color colorRecomendado = Colors.black;
              if (viaje.recomendado == true) {
                textoRecomendado = 'Recomendado';
                colorRecomendado = Colors.green;
              } else {
                textoRecomendado = 'No recomendado';
                colorRecomendado = Colors.red;
              }

              return Card(
                color: colorTarjeta,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado compacto con título, calificación y botón de eliminar.
                      Row(
                        children: [
                          const Icon(Icons.place, color: Colors.teal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${viaje.lugar} (${viaje.ciudad})',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colorTexto,
                              ),
                            ),
                          ),
                          Text(
                            '${viaje.calificacion}/10',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                          // En este IconButton se usa Provider (context.read) para eliminar el viaje.
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              context.read<DiarioProvider>().eliminarViaje(
                                viaje,
                              );
                              setState(() {
                                _indiceAbierto = -1;
                              });
                            },
                          ),
                        ],
                      ),

                      // Botón con setState para desplegar u ocultar los detalles completos.
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            if (estaAbierto == true) {
                              _indiceAbierto = -1;
                            } else {
                              _indiceAbierto = index;
                            }
                          });
                        },
                        child: Text(estaAbierto ? 'Ver menos' : 'Ver más'),
                      ),

                      // Sección desplegable: muestra reseña, recomendación, GPS y fotografía.
                      if (estaAbierto == true)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 20),
                            Text(
                              'Reseña: ${viaje.resena}',
                              style: TextStyle(color: colorTexto),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              textoRecomendado,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorRecomendado,
                              ),
                            ),
                            if (viaje.coordenadas != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Text(
                                  'Ubicación GPS:\n${viaje.coordenadas}',
                                  style: TextStyle(color: colorTexto),
                                ),
                              ),
                            if (viaje.rutaFoto != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Image.file(
                                  File(viaje.rutaFoto!),
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
