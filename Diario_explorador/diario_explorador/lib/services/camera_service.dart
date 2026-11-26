import 'package:image_picker/image_picker.dart';

// Servicio de hardware que abre la cámara nativa del dispositivo con image_picker.
class CameraService {
  final ImagePicker _picker = ImagePicker();

  // Función asíncrona que captura la foto y devuelve su ruta local en el teléfono.
  Future<String?> takePicture() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    return photo?.path;
  }
}
