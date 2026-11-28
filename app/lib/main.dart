import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Desde el emulador Android el PC es 10.0.2.2; en el respaldo web (Chrome en el PC) es 127.0.0.1.
const String apiBase = kIsWeb ? 'http://127.0.0.1:8000' : 'http://10.0.2.2:8000';

void main() {
  runApp(const RoadDamageApp());
}

class RoadDamageApp extends StatelessWidget {
  const RoadDamageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitulo,
      debugShowCheckedModeBanner: false,
      theme: temaClaro(),
      home: const PantallaPrincipal(),
    );
  }
}

class Modelo {
  Modelo({required this.clave, required this.nombre, required this.pesosEntrenados});

  final String clave;
  final String nombre;
  final bool pesosEntrenados;

  factory Modelo.fromJson(Map<String, dynamic> j) =>
      Modelo(clave: j['clave'], nombre: j['nombre'], pesosEntrenados: j['pesos_entrenados']);
}

class Resultado {
  Resultado(this.json) : imagen = base64Decode(json['imagen_anotada']);

  final Map<String, dynamic> json;
  final Uint8List imagen;

  String get modelo => json['modelo'];
  bool get pesosEntrenados => json['pesos_entrenados'];
  String get diagnostico => json['diagnostico'];
  List<dynamic> get detecciones => json['detecciones'];
  num get tiempoMs => json['tiempo_ms'];
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final ImagePicker _picker = ImagePicker();

  List<Modelo> _modelos = [];
  String? _modeloElegido;
  Uint8List? _foto; // última foto elegida: se reanaliza al cambiar de modelo
  String _nombreFoto = 'foto.jpg';
  Resultado? _resultado;
  String? _error;
  bool _cargando = false;

  String get _nombreModeloElegido =>
      _modelos.where((m) => m.clave == _modeloElegido).map((m) => m.nombre).firstOrNull ?? '';

  @override
  void initState() {
    super.initState();
    _cargarModelos();
  }

  Future<void> _cargarModelos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final r = await http.get(Uri.parse('$apiBase/modelos')).timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
      final lista = (jsonDecode(r.body) as List).map((j) => Modelo.fromJson(j)).toList();
      setState(() {
        _modelos = lista;
        _modeloElegido ??= lista.isNotEmpty ? lista.first.clave : null;
      });
    } catch (e) {
      setState(() => _error = 'Verifica que la API esté corriendo en $apiBase.\n($e)');
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _elegirFoto(ImageSource fuente) async {
    final foto = await _picker.pickImage(source: fuente, maxWidth: 1280, imageQuality: 90);
    if (foto == null) return;
    _foto = await foto.readAsBytes();
    _nombreFoto = foto.name;
    await _analizar();
  }

  void _cambiarModelo(String? clave) {
    if (clave == null || clave == _modeloElegido) return;
    setState(() => _modeloElegido = clave);
    if (_foto != null) _analizar(); // misma foto, nuevo modelo
  }

  Future<void> _analizar() async {
    final modelo = _modeloElegido;
    final foto = _foto;
    if (modelo == null || foto == null) return;

    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final peticion = http.MultipartRequest('POST', Uri.parse('$apiBase/predecir'))
        ..fields['modelo'] = modelo
        ..files.add(http.MultipartFile.fromBytes('archivo', foto, filename: _nombreFoto));
      final r = await http.Response.fromStream(await peticion.send().timeout(const Duration(seconds: 60)));
      final cuerpo = jsonDecode(utf8.decode(r.bodyBytes));
      if (r.statusCode != 200) throw Exception(cuerpo['detail'] ?? 'HTTP ${r.statusCode}');
      setState(() => _resultado = Resultado(cuerpo));
    } catch (e) {
      setState(() {
        _resultado = null;
        _error = '$e';
      });
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sinModelos = _modeloElegido == null;
    return Scaffold(
      appBar: AppBar(title: const TituloApp()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Espacio.l),
          children: [
            const RotuloSeccion('Paso 1 · Elige el modelo'),
            _selectorModelo(),
            const SizedBox(height: Espacio.xl),
            const RotuloSeccion('Paso 2 · Analiza una foto'),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _cargando || sinModelos ? null : () => _elegirFoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_rounded),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _cargando || sinModelos ? null : () => _elegirFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.xl),
            if (_cargando && _foto != null) TarjetaCargando(modelo: _nombreModeloElegido),
            if (_cargando && _foto == null) const Center(child: CircularProgressIndicator()),
            if (!_cargando && _error != null)
              TarjetaError(
                titulo: _modelos.isEmpty ? 'Sin conexión con la API' : 'No se pudo analizar la foto',
                mensaje: _error!,
                alReintentar: _modelos.isEmpty ? _cargarModelos : _analizar,
              ),
            if (!_cargando && _error == null && _resultado == null) const EstadoVacio(),
            if (!_cargando && _resultado != null) _vistaResultado(_resultado!),
          ],
        ),
      ),
    );
  }

  Widget _selectorModelo() {
    return DropdownButtonFormField<String>(
      key: ValueKey(_modelos.length),
      initialValue: _modeloElegido,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Modelo', prefixIcon: Icon(Icons.memory_rounded)),
      hint: const Text('Sin modelos disponibles'),
      disabledHint: const Text('Sin modelos disponibles'),
      items: [
        for (final m in _modelos)
          DropdownMenuItem(
            value: m.clave,
            child: Text.rich(
              TextSpan(
                text: m.nombre,
                children: [
                  if (!m.pesosEntrenados)
                    const TextSpan(
                      text: '  (sin entrenar)',
                      style: TextStyle(fontSize: 14, color: AppColors.textoSecundario),
                    ),
                ],
              ),
            ),
          ),
      ],
      onChanged: _cargando || _modelos.isEmpty ? null : _cambiarModelo,
    );
  }

  Widget _vistaResultado(Resultado r) {
    final n = r.detecciones.length;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        if (!r.pesosEntrenados) ...[const TarjetaModoPrueba(), const SizedBox(height: Espacio.m)],
        TarjetaDiagnostico(
          diagnostico: r.diagnostico,
          modelo: r.modelo,
          detecciones: n,
          tiempoMs: r.tiempoMs.round(),
        ),
        const SizedBox(height: Espacio.m),
        MarcoImagen(imagen: Image.memory(r.imagen, fit: BoxFit.contain)),
        const SizedBox(height: Espacio.xl),
        RotuloSeccion('Detecciones · $n'),
        Card(
          child: Column(
            children: [
              if (n == 0)
                const ListTile(
                  leading: Icon(Icons.check_circle_rounded, color: Color(0xFF1E7D3A)),
                  title: Text('No se detectaron baches.'),
                ),
              for (var i = 0; i < n; i++) ...[
                if (i > 0) const Divider(),
                FilaDeteccion(
                  clase: r.detecciones[i]['clase'],
                  confianza: (r.detecciones[i]['confianza'] as num).toDouble(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
