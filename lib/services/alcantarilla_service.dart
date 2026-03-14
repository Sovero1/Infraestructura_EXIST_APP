class AlcantarillaService {
  final int? id;
  String estructura;
  String material;
  int progresiva;
  double latitud;
  double longitud;
  double largo;
  double anchoinfe;
  double anchosup;
  double altura;
  double diametro;
  double esviaje;
  String sentido;
  String seccion;
  DateTime fechaalta;
  String funcion;
  String calificacion;
  String condestructural;
  String condhidraulica;
  String descripcion;
  String estado;
  String comentario;
  final String fotoEntrada;
  final String fotoSalida;
  final String fotoPerfil;

  AlcantarillaService({
    this.id,required this.estructura, required this.material, required this.progresiva,required this.latitud, required this.longitud,
    required this.largo,required this.anchoinfe,required this.anchosup, required this.altura, required this.diametro, required this.esviaje,
    required this.sentido, required this.seccion, required this.fechaalta, required this.funcion,required this.calificacion,
    required this.condestructural,required this.condhidraulica, required this.descripcion, required this.estado,required this.comentario,
    required this.fotoEntrada, required this.fotoPerfil, required this.fotoSalida
  });

  // Para convertir de Map (SQLite) a Objeto Dart
  // En tu archivo alcantarilla_service.dart

factory AlcantarillaService.fromMap(Map<String, dynamic> json) => AlcantarillaService(
  id: json['id'],
  estructura: json['ESTRUCTURA'], 
  material: json['MATERIAL'], 
  progresiva: json['PROG_UBICACION'], 
  latitud: (json['UBICACION_LATITUD'] as num).toDouble(), 
  longitud: (json['UBICACION_LONGITUD'] as num).toDouble(), 
  largo: (json['LONGITUD'] as num).toDouble(), 
  anchoinfe: (json['ANCHO_INFERIOR'] as num).toDouble(), 
  anchosup: (json['ANCHO_SUPERIOR'] as num).toDouble(), 
  altura: (json['ALTURA'] as num).toDouble(), 
  diametro: (json['DIAMETRO'] as num).toDouble(), 
  esviaje: (json['ESVIAJE'] as num).toDouble(), 
  sentido: json['SENTIDO'], 
  seccion: json['SECCION'], 
  fechaalta: DateTime.parse(json['FECHA_ALTA']), 
  funcion: json['FUNCION'], 
  calificacion: json['CALIFICACION'], 
  condestructural: json['CONDICION_ESTRUCTURAL'], 
  condhidraulica: json['CONDICION_HIDRAULICA'], 
  descripcion: json['DESCRIPCION'], 
  estado: json['ESTADO'], 
  comentario: json['COMENTARIO'],
  fotoEntrada: json['FOTO_ENTRADA'],
  fotoSalida: json['FOTO_SALIDA'],
  fotoPerfil: json['FOTO_PERFIL'],
);

Map<String, dynamic> toMap() => {
  'id': id,
  'ESTRUCTURA': estructura,
  'MATERIAL': material,
  'PROG_UBICACION': progresiva,
  'UBICACION_LATITUD': latitud,
  'UBICACION_LONGITUD': longitud,
  'LONGITUD': largo,
  'ANCHO_INFERIOR': anchoinfe,
  'ANCHO_SUPERIOR': anchosup,
  'ALTURA': altura,
  'DIAMETRO': diametro,
  'ESVIAJE': esviaje,
  'SENTIDO': sentido,
  'SECCION': seccion,
  'FECHA_ALTA': fechaalta.toIso8601String(),
  'FUNCION': funcion,
  'CALIFICACION': calificacion,
  'CONDICION_ESTRUCTURAL': condestructural,
  'CONDICION_HIDRAULICA': condhidraulica,
  'DESCRIPCION': descripcion,
  'ESTADO': estado,
  'COMENTARIO': comentario,
  'FOTO_ENTRADA': fotoEntrada,
  'FOTO_SALIDA': fotoSalida,
  'FOTO_PERFIL': fotoPerfil,
};
  

}
