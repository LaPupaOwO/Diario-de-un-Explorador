import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/diario_provider.dart';
import 'capture_screen.dart';

// Pantalla 2: Formulario de experiencia usando StatefulWidget para manejar estado local (setState).
class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  // Llave global (Form) para validar que ningún campo de texto quede vacío.
  final _formKey = GlobalKey<FormState>();

  // Controladores para capturar los textos del formulario y enviarlos a la Pantalla 3.
  final TextEditingController _lugarController = TextEditingController();
  final TextEditingController _ciudadController = TextEditingController();
  final TextEditingController _resenaController = TextEditingController();

  // Variables de estado local que se actualizan con setState (Slider y Switch).
  double _calificacion = 8;
  bool _recomendado = true;

  // Estado local para elegir la categoría del viaje con setState.
  String _categoria = 'Restaurantes';
  final List<String> _categorias = [
    'Restaurantes',
    'Museos',
    'Naturaleza',
    'Ciudades',
  ];

  @override
  Widget build(BuildContext context) {
    // Se usa Provider (context.watch) para escuchar el modo oscuro guardado en SharedPreferences.
    final diarioProvider = context.watch<DiarioProvider>();
    final esOscuro = diarioProvider.esModoOscuro;

    final colorFondo = esOscuro ? Colors.grey[900] : Colors.white;
    final colorTexto = esOscuro ? Colors.white : Colors.black;

    // Estructura if / else para definir texto y colores del AnimatedContainer según el Switch.
    String textoEstadoSwitch = '';
    Color colorCajaAnimada = Colors.teal.shade50;
    Color colorBordeAnimado = Colors.teal;

    if (_recomendado == true) {
      textoEstadoSwitch = 'Sí, recomiendo este lugar';
      if (esOscuro == true) {
        colorCajaAnimada = Colors.teal.shade900;
      } else {
        colorCajaAnimada = Colors.teal.shade50;
      }
      colorBordeAnimado = Colors.teal;
    } else {
      textoEstadoSwitch = 'No recomiendo este lugar';
      if (esOscuro == true) {
        colorCajaAnimada = Colors.red.shade900;
      } else {
        colorCajaAnimada = Colors.red.shade50;
      }
      colorBordeAnimado = Colors.red;
    }

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text('Registrar Experiencia'),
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
      // Se usa SingleChildScrollView para evitar desbordamientos al abrir el teclado.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        // En este widget se usa Form con GlobalKey para agrupar y validar los campos.
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cuéntanos sobre tu viaje',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
              ),
              const SizedBox(height: 16),

              // En estos widgets se usa TextFormField con validator para evitar campos vacíos.
              TextFormField(
                controller: _lugarController,
                style: TextStyle(color: colorTexto),
                decoration: const InputDecoration(
                  labelText: 'Nombre del lugar o restaurante',
                  hintText: 'Ej. Restaurante Ichiran',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value == '') {
                    return 'El nombre del lugar no puede estar vacío';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _ciudadController,
                style: TextStyle(color: colorTexto),
                decoration: const InputDecoration(
                  labelText: 'Ciudad visitada',
                  hintText: 'Ej. Tokio',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value == '') {
                    return 'La ciudad no puede estar vacía';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Selector de categoría usando GridView.builder, ElevatedButton y setState.
              Text(
                'Categoría del lugar:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 3,
                ),
                itemCount: _categorias.length,
                itemBuilder: (context, index) {
                  Color colorBoton = Colors.grey.shade300;
                  Color colorLetra = Colors.black;

                  if (_categoria == _categorias[index]) {
                    colorBoton = Colors.teal;
                    colorLetra = Colors.white;
                  }

                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorBoton,
                      foregroundColor: colorLetra,
                    ),
                    onPressed: () {
                      setState(() {
                        _categoria = _categorias[index];
                      });
                    },
                    child: Text(_categorias[index]),
                  );
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _resenaController,
                maxLines: 3,
                style: TextStyle(color: colorTexto),
                decoration: const InputDecoration(
                  labelText: 'Reseña de tu experiencia',
                  hintText: 'Describe qué tal estuvo el lugar...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value == '') {
                    return 'La reseña no puede estar vacía';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // En este widget se usa Slider y setState para elegir y mostrar una calificación del 1 al 10.
              Text(
                'Calificación del lugar: ${_calificacion.round()} / 10',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
              ),
              Slider(
                value: _calificacion,
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: Colors.teal,
                onChanged: (double nuevoValor) {
                  setState(() {
                    _calificacion = nuevoValor;
                  });
                },
              ),

              const SizedBox(height: 16),

              // En este widget se usa AnimatedContainer (animación sencilla) junto con Switch y setState.
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorCajaAnimada,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorBordeAnimado, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        textoEstadoSwitch,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colorTexto,
                        ),
                      ),
                    ),
                    Switch(
                      value: _recomendado,
                      activeColor: Colors.teal,
                      onChanged: (bool valor) {
                        setState(() {
                          _recomendado = valor;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // En este botón se valida el formulario y se usa Navigator.push (MaterialPageRoute) para pasar datos a Pantalla 3.
              ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    print('Formulario validado correctamente');

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CaptureScreen(
                          lugar: _lugarController.text,
                          ciudad: _ciudadController.text,
                          categoria: _categoria,
                          resena: _resenaController.text,
                          calificacion: _calificacion.round(),
                          recomendado: _recomendado,
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Continuar a Foto y Clima'),
              ),

              const SizedBox(height: 12),

              // En este botón se usa Navigator.pop para regresar a la Pantalla 1.
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Cancelar y volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
