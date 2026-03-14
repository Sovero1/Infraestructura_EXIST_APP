import 'dart:io';
import 'package:external_path/external_path.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class CameraService {
  final ImagePicker _picker = ImagePicker();

  /// Captura una foto con sufijo específico (E, S o P)
  /// Ejemplo: prefix="ALC", id="1", sufijo="E" -> ALC_1_E.jpg
  Future<File?> tomarYGuardarFoto(String prefix, String id, String sufijo) async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (photo == null) return null;

    final Directory directory = await getApplicationDocumentsDirectory();
    
    // Construimos el nombre con el sufijo (E, S, P)
    final String fileName = "${prefix}_${id}_$sufijo.jpg";
    final String pathFinal = p.join(directory.path, fileName);

    return await File(photo.path).copy(pathFinal);
  }

  Future<void> exportarFotoADescargas(File fotoOriginal, String nombreArchivo, String nombreCarpeta) async {
    try {
      final String pathDescargas = await ExternalPath.getExternalStoragePublicDirectory(
          ExternalPath.DIRECTORY_DOWNLOAD);
      
      final String rutaCompleta = p.join(pathDescargas, 'Infraestructura_Existente', nombreCarpeta);
      final Directory directorioDestino = Directory(rutaCompleta);
      
      if (!(await directorioDestino.exists())) {
        await directorioDestino.create(recursive: true);
      }

      final String rutaFinal = p.join(directorioDestino.path, "$nombreArchivo.jpg");
      await fotoOriginal.copy(rutaFinal);
    } catch (e) {
      print("Error al exportar foto: $e");
    }
  }
}