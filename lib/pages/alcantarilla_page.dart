import 'dart:io';
import 'package:app_alc/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:app_alc/services/alcantarilla_service.dart';
import 'package:app_alc/services/camera_service.dart';
import 'package:app_alc/services/database_helper.dart';
import 'package:geolocator/geolocator.dart';

class AlcantarillaPage extends StatefulWidget {
  const AlcantarillaPage({super.key});

  @override
  State<AlcantarillaPage> createState() => _AlcantarillaPage();
}

class _AlcantarillaPage extends State<AlcantarillaPage> {
  // Camera Service y Archivos
  final CameraService _cameraService = CameraService();
  File? fotoEntrada;
  File? fotoSalida;
  File? fotoPerfil;
  double? latitudCapturada;
  double? longitudCapturada;
  final LocationService _locationService = LocationService();

  final _formKey = GlobalKey<FormState>();

  // Controladores de Texto
  final _progController = TextEditingController();
  final _largoController = TextEditingController();
  final _ancinfeController = TextEditingController();
  final _ancsupController = TextEditingController();
  final _alturaController = TextEditingController();
  final _diamController = TextEditingController();
  final _esviajeController = TextEditingController();
  final _descripController = TextEditingController();
  final _comentarioController = TextEditingController();

  // Variables de Selección (Dropdowns)
  String _estructController = 'Canal';
  String _materController = 'M1: Concreto Simple';
  String _sentidoController = 'Derecha - Izquierda';
  String _seccionController = 'Rectangular';
  String _funcionController = 'DT: DRENAJE TRANSVERSAL';
  String _califController = 'COLAPSO';
  String _condestrucController = 'E1: BUENAS CONDICIONES';
  String _condhidrauController = 'H1: BUEN ESTADO';
  String _estadoController = 'Bueno';

  @override
  void initState() {
    super.initState();
    // Esto se ejecuta al abrir la pantalla
    _obtenerCoordenadas(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('INFRAESTRUCTURA EXISTENTE')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Ubicación y Estructura'),
              _buildTextField(_progController, 'Progresiva / Ubicación', isNumber: true),
              _buildDropdown('Estructura', _estructController, 
                  ['Canal', 'Alcantarilla', 'Cuneta','Puente','Tubería','Pozos'], (val) => setState(() => _estructController = val!)),
              _buildDropdown('Material', _materController, 
                  ['M1: Concreto Simple', 'M2: Concreto Armado', 'M3: Marco de Concreto','M4: Tierra', 'M5: Mampostería','M6: Enchapado','M7: TMC', 'M8: HDP', 'M9: Piedra en seco',
                  'M10: Madera','M11: Otro'], (val) => setState(() => _materController = val!)),
              _buildDropdown('Sentido', _sentidoController, 
                  ['Derecha - Izquierda', 'Izquierda - Derecha'], (val) => setState(() => _sentidoController = val!)),
              _buildDropdown('Sección', _seccionController, 
                  ['Rectangular', 'Triangular', 'Circular'], (val) => setState(() => _seccionController = val!)),

              const Divider(),
              _buildSectionTitle('Dimensiones (m)'),
              Row(
                children: [
                  Expanded(child: _buildTextField(_largoController, 'Largo', isNumber: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(_alturaController, 'Altura', isNumber: true)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _buildTextField(_ancinfeController, 'Ancho Inf.', isNumber: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(_ancsupController, 'Ancho Sup.', isNumber: true)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _buildTextField(_diamController, 'Diámetro', isNumber: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(_esviajeController, 'Esviaje', isNumber: true)),
                ],
              ),

              const Divider(),
              _buildSectionTitle('Estado y Condición'),
              _buildDropdown('Función', _funcionController, 
                  ['DT: DRENAJE TRANSVERSAL', 'DL: DRENAJE LONGITUDINAL','DU: DRENAJE URBANO','R: RIEGO'], (val) => setState(() => _funcionController = val!)),
              _buildDropdown('Calificación', _califController, 
                  ['COLAPSO', 'POSIBLE COLAPSO', 'MALAS CONDICIONES', 'REGULARES CONDICIONES','BUENAS CONDICIONES','NO SE PUEDE CALIFICAR'], (val) => setState(() => _califController = val!)),
              _buildDropdown('Cond. Estructural', _condestrucController, 
                  ['E1: BUENAS CONDICIONES', 'E2: PRESENTA FISURAS', 'E3: PRESENTA GRIETAS','E4: PRESENTA ROTURAS','E5: COLAPSADA/INEXISTENTE'], (val) => setState(() => _condestrucController = val!)),
              _buildDropdown('Condición Hidraulica', _condhidrauController,
                  ['H1: BUEN ESTADO','H2: EROSION','H3: PRESENCIA DE VEGETACIÓN','H4: SEDIMENTACIÓN  O COLMATACIÓN','H5: COLAPSADA'],(val)=> setState(()=>_condhidrauController=val!) ),    
              _buildDropdown('Estado General', _estadoController, 
                  ['Bueno', 'Regular', 'Malo'], (val) => setState(() => _estadoController = val!)),

              const Divider(),
              // SECCIÓN DE FOTOS AÑADIDA AQUÍ
              _sectionFotos(),
              const Divider(),
              _seccionGPS(),

              const Divider(),
              _buildSectionTitle('Notas Adicionales'),
              // Ahora estos campos no mostrarán error si se dejan vacíos:
              _buildTextField(_descripController, 'Descripción', maxLines: 2, obligatorio: false),
              _buildTextField(_comentarioController, 'Comentarios', maxLines: 2, obligatorio: false),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardarDatos,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(15),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white
                  ),
                  child: const Text('GUARDAR REGISTRO', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets de Fotos ---
  Widget _sectionFotos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Fotografías Obligatorias'),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _botonFoto('Entrada (E)', fotoEntrada, 'E'),
            _botonFoto('Salida (S)', fotoSalida, 'S'),
            _botonFoto('Perfil (P)', fotoPerfil, 'P'),
          ],
        ),
      ],
    );
  }

  Widget _botonFoto(String label, File? foto, String sufijo) {
    bool tieneFoto = foto != null;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: tieneFoto ? Colors.green : Colors.red, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            icon: Icon(
              tieneFoto ? Icons.check_circle : Icons.camera_alt,
              color: tieneFoto ? Colors.green : Colors.red,
              size: 35,
            ),
            onPressed: () async {
              // Usamos la progresiva como ID para el nombre temporal del archivo
              String idTmp = _progController.text.isEmpty ? "TEMP" : _progController.text.replaceAll('+', '-');
              File? imagen = await _cameraService.tomarYGuardarFoto("IE", idTmp, sufijo);
              
              if (imagen != null) {
                setState(() {
                  if (sufijo == 'E') fotoEntrada = imagen;
                  if (sufijo == 'S') fotoSalida = imagen;
                  if (sufijo == 'P') fotoPerfil = imagen;
                });
              }
            },
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(
          fontSize: 12, 
          color: tieneFoto ? Colors.black : Colors.red,
          fontWeight: tieneFoto ? FontWeight.bold : FontWeight.normal
        )),
      ],
    );
  }

  // --- Widgets Auxiliares ---
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false, int maxLines = 1, bool obligatorio = true}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      // Si obligatorio es false, el validador siempre devuelve null (permite guardar vacío)
      validator: (value) {
        if (obligatorio && (value == null || value.isEmpty)) {
          return 'Este campo es requerido';
        }
        return null;
      },
    ),
  );
}


// 3. En la UI (dentro del Column), añade un indicador visual
Widget _seccionGPS() {
  return Row(
    children: [
      const Icon(Icons.location_on, color: Colors.red),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          latitudCapturada == null 
            ? "GPS: Esperando señal..." 
            : "Lat: $latitudCapturada\nLon: $longitudCapturada",
          style: const TextStyle(fontSize: 13),
        ),
      ),
      ElevatedButton.icon(
        onPressed: _obtenerCoordenadas,
        icon: const Icon(Icons.refresh),
        label: const Text("GPS"),
      )
    ],
  );
}


  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
  // --- Lógica de Guardado ---
  void _guardarDatos() async {
    if (!_formKey.currentState!.validate()) return;

    if (fotoEntrada == null || fotoSalida == null || fotoPerfil == null) {
      _mostrarMensaje("Error: Debe capturar las 3 fotos obligatorias", isError: true);
      return;
    }

    try {
      String idParaFoto = _progController.text.replaceAll('+', '-');

      final nuevaAlcantarilla = AlcantarillaService(
        estructura: _estructController,
        material: _materController,
        progresiva: int.tryParse(_progController.text) ?? 0,
        latitud: latitudCapturada ?? 0.0,
        longitud: longitudCapturada ?? 0.0,
        largo: double.tryParse(_largoController.text) ?? 0.0,
        anchoinfe: double.tryParse(_ancinfeController.text) ?? 0.0,
        anchosup: double.tryParse(_ancsupController.text) ?? 0.0,
        altura: double.tryParse(_alturaController.text) ?? 0.0,
        diametro: double.tryParse(_diamController.text) ?? 0.0,
        esviaje: double.tryParse(_esviajeController.text) ?? 0.0,
        sentido: _sentidoController,
        seccion: _seccionController,
        fechaalta: DateTime.now(),
        funcion: _funcionController,
        calificacion: _califController,
        condestructural: _condestrucController,
        condhidraulica: _condhidrauController,
        descripcion: _descripController.text,
        estado: _estadoController,
        comentario: _comentarioController.text,
        fotoEntrada: fotoEntrada!.path,
        fotoSalida: fotoSalida!.path,
        fotoPerfil: fotoPerfil!.path,
      );

      await DatabaseHelper.instance.insertarAlcantarilla(nuevaAlcantarilla);

      String carpetaDestino = "Inf_Existente$idParaFoto";
      await _cameraService.exportarFotoADescargas(fotoEntrada!, "IE_${idParaFoto}_E", carpetaDestino);
      await _cameraService.exportarFotoADescargas(fotoSalida!, "IE_${idParaFoto}_S", carpetaDestino);
      await _cameraService.exportarFotoADescargas(fotoPerfil!, "IE_${idParaFoto}_P", carpetaDestino);

      await DatabaseHelper.instance.exportarBaseDeDatos();

      _mostrarMensaje("Registro y fotos guardados correctamente");
      
      // Limpiar campos tras guardar exitosamente
      // 1. Limpiar todos los controladores de texto
      // 1. Limpiar Controllers de texto
      _progController.clear();
      _largoController.clear();
      _ancinfeController.clear();
      _ancsupController.clear();
      _alturaController.clear();
      _diamController.clear();
      _esviajeController.clear();
      _descripController.clear();
      _comentarioController.clear();
      setState(() {
        fotoEntrada = null;
        fotoSalida = null;
        fotoPerfil = null;
        latitudCapturada = null;
        longitudCapturada = null;
        // 3. Opcional: Resetear Dropdowns a valores por defecto
        _estructController = 'Canal';
        _materController = 'M1: Concreto Simple';
        _sentidoController = 'Derecha - Izquierda';
        _seccionController = 'Rectangular';
        _califController = 'COLAPSO';
        _estadoController = 'Bueno';
      });

      _formKey.currentState?.reset();
      _obtenerCoordenadas();

    } catch (e) {
      _mostrarMensaje("Error al procesar el registro: $e", isError: true);
    }
  }

  void _mostrarMensaje(String mensaje, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }


  // 2.función para obtener el GPS
void _obtenerCoordenadas() async {
  Position? position = await _locationService.determinarPosicion();
  if (position != null) {
    setState(() {
      latitudCapturada = position.latitude;
      longitudCapturada = position.longitude;
    });
  } else {
    _mostrarMensaje("No se pudo obtener el GPS. Verifique permisos.", isError: true);
  }
}
}