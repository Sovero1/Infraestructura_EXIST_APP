import 'dart:io';

import 'package:app_alc/services/alcantarilla_service.dart';
import 'package:external_path/external_path.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('InfraestructuraEXIST.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // IMPORTANTE: Si ya instalaste la app, para que se cree la nueva tabla 
    // debes subir la versión a 2 o desinstalar la app de la tablet.
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }


Future _createDB(Database db, int version) async {
  await db.execute('''
    CREATE TABLE Registro_Inf_Existe (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      ESTRUCTURA TEXT,
      MATERIAL TEXT,
      PROG_UBICACION INTEGER,
      UBICACION_LATITUD REAL,
      UBICACION_LONGITUD REAL,
      LONGITUD REAL,
      ANCHO_INFERIOR REAL,
      ANCHO_SUPERIOR REAL,
      ALTURA REAL,
      DIAMETRO REAL,
      ESVIAJE REAL,
      SENTIDO TEXT,
      SECCION TEXT,
      FECHA_ALTA TEXT,
      FUNCION TEXT,
      CALIFICACION TEXT,
      CONDICION_ESTRUCTURAL TEXT,
      CONDICION_HIDRAULICA TEXT,
      DESCRIPCION TEXT,
      ESTADO TEXT,
      COMENTARIO TEXT,
      FOTO_ENTRADA TEXT,
      FOTO_SALIDA TEXT,
      FOTO_PERFIL TEXT
    )
  ''');
}
  //----------------------EXPORTAR BASE DE DATOS-------------------
  //................................................................
  Future<void> exportarBaseDeDatos() async {
  try {
    // 1. Obtener la ruta de la DB privada (donde vive la app)
    final dbPath = await getDatabasesPath();
    final sourcePath = join(dbPath, 'InfraestructuraEXIST.db');
    File sourceFile = File(sourcePath);

    if (await sourceFile.exists()) {
      // 2. Obtener la ruta REAL de la carpeta de Descargas del dispositivo
      final String publicDownloadsPath = await ExternalPath.getExternalStoragePublicDirectory(
          ExternalPath.DIRECTORY_DOWNLOAD);
      
      // 3. Definir el nombre del archivo en Descargas
      final String destinationPath = join(publicDownloadsPath, 'InfraestructuraEXIST.db');

      // 4. Copiar el archivo
      await sourceFile.copy(destinationPath);
      
      print("¡ÉXITO! El archivo está en la carpeta Descargas: $destinationPath");
    } else {
      print("Error: El archivo de base de datos no existe aún. ¿Ya guardaste algún registro?");
    }
  } catch (e) {
    print("Error al exportar: $e");
  }
  }

//INSERTAR REGISTRO DE ALCANTARILLA
Future<int> insertarAlcantarilla(AlcantarillaService alcant) async{
  final db=await instance.database;
  return await db.insert('Registro_Inf_Existe', alcant.toMap());
}

Future<int> obtenerConteoPorRuta(String nombreRuta) async {
  final db = await instance.database;
  // Contamos cuántos registros tienen esa misma ruta
  final result = await db.rawQuery(
    'SELECT COUNT(*) as total FROM Registro_Fisuras WHERE Ruta = ?', 
    [nombreRuta]
  );
  return Sqflite.firstIntValue(result) ?? 0;
}



}