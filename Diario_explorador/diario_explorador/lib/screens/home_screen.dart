import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/diario_provider.dart';
import '../widgets/portada_widgets.dart';
import 'form_screen.dart';

// Pantalla 1: Portada de bienvenida, preferencias guardadas localmente y navegación.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nombreController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Se usa Provider (context.watch) para leer el tema, nombre y contador de SharedPreferences.
    final diarioProvider = context.watch<DiarioProvider>();
    final esOscuro = diarioProvider.esModoOscuro;

    final colorFondo = esOscuro ? Colors.grey[900] : Colors.white;
    final colorTarjeta = esOscuro ? Colors.grey[800] : Colors.teal[50];
    final colorTexto = esOscuro ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Diario de un Explorador'),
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
      // Se usa SingleChildScrollView para permitir scroll y evitar desbordamientos con el teclado.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En esta tarjeta se muestra el saludo y contador leídos desde SharedPreferences.
            Card(
              color: colorTarjeta,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Bienvenido(a), ${diarioProvider.nombreUsuario}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colorTexto,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lugares registrados en tu diario: ${diarioProvider.totalViajes}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // En este widget se usa TextField, Provider (context.read) y SharedPreferences para guardar el nombre.
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nombreController,
                            style: TextStyle(color: colorTexto),
                            decoration: const InputDecoration(
                              hintText: 'Escribe tu nombre...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (_nombreController.text != '') {
                              context.read<DiarioProvider>().guardarNombre(
                                _nombreController.text,
                              );
                              _nombreController.clear();
                            }
                          },
                          child: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // En este botón se usa Navigator.push con MaterialPageRoute para navegar a la siguiente pantalla.
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FormScreen()),
                );
              },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Nuevo Registro'),
            ),

            const SizedBox(height: 20),

            // Se manda a llamar PortadaWidgets (contiene Stack, GridView y ListView).
            const PortadaWidgets(),
          ],
        ),
      ),
    );
  }
}
