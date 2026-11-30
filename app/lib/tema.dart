// Tema y componentes visuales de la app.
// Fuente: design/theme.dart (valores y razones en design/README.md).

import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// 0. Nombre de la app
// ---------------------------------------------------------------------------

/// Título = nombre del proyecto (repo road-damage-detection). Va también en MaterialApp.title.
const String appTitulo = 'Road Damage Detection';

/// Subtítulo en español, secundario (segunda línea del AppBar).
const String appSubtitulo = 'Detección de daños en vías';

/// Título de dos líneas para `AppBar(title: const TituloApp())`.
class TituloApp extends StatelessWidget {
  const TituloApp({super.key});

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        Text(appTitulo, style: texto.titleLarge?.copyWith(fontSize: 20, color: const Color(0xFFFFFFFF))),
        Text(appSubtitulo, style: texto.bodySmall?.copyWith(color: AppColors.azulVialClaro)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Colores
// ---------------------------------------------------------------------------

/// Paleta base "señalización vial": azul informativo + grises de asfalto.
abstract final class AppColors {
  // Marca / UI
  static const Color azulVial = Color(0xFF1F4E79); // primary
  static const Color azulVialClaro = Color(0xFFD3E3F3); // primaryContainer
  static const Color azulVialOscuro = Color(0xFF0B2540); // onPrimaryContainer
  static const Color grisSenal = Color(0xFF4A6072); // secondary
  static const Color grisSenalClaro = Color(0xFFDCE3EA); // secondaryContainer
  static const Color grisSenalOscuro = Color(0xFF1C2A36); // onSecondaryContainer

  // Superficies y texto
  static const Color fondo = Color(0xFFF5F6F8); // surface (fondo de pantalla)
  static const Color tarjeta = Color(0xFFFFFFFF); // surfaceContainerLowest (cards)
  static const Color texto = Color(0xFF1A1F25); // onSurface
  static const Color textoSecundario = Color(0xFF4A5560); // onSurfaceVariant
  static const Color borde = Color(0xFF76818C); // outline (campos)
  static const Color bordeSuave = Color(0xFFD5DBE1); // outlineVariant (cards)

  // Error de conexión / API (M3 estándar)
  static const Color error = Color(0xFFB3261E);
  static const Color errorClaro = Color(0xFFF9DEDC);
  static const Color errorOscuro = Color(0xFF410E0B);

  // Marco de la imagen anotada (asfalto) y leyenda
  static const Color asfalto = Color(0xFF1E252C);
  static const Color textoSobreAsfalto = Color(0xFFC9D1D9);

  // Colores que dibuja la API (torchvision "yellow" / "red"). No cambiarlos aquí:
  // solo se usan para la leyenda del marco de imagen.
  static const Color overlayLeve = Color(0xFFFFFF00);
  static const Color overlaySevero = Color(0xFFFF0000);

  // Modo prueba (naranja "señal de obra")
  static const Color pruebaFondo = Color(0xFFFFE6CC);
  static const Color pruebaTexto = Color(0xFF5A2800);
  static const Color pruebaAcento = Color(0xFFC25400);
}

/// Estilo visual de cada diagnóstico (y de cada clase de detección).
class EstiloDiagnostico {
  const EstiloDiagnostico({
    required this.nombre,
    required this.icono,
    required this.fondo,
    required this.texto,
    required this.acento,
    required this.sobreAcento,
  });

  final String nombre; // texto visible
  final IconData icono;
  final Color fondo; // color de la tarjeta
  final Color texto; // texto sobre `fondo`
  final Color acento; // círculo del icono / barra de confianza
  final Color sobreAcento; // icono sobre `acento`
}

const Map<String, EstiloDiagnostico> estilosDiagnostico = {
  'buena': EstiloDiagnostico(
    nombre: 'Calle en buen estado',
    icono: Icons.check_circle_rounded,
    fondo: Color(0xFFE2F3E7),
    texto: Color(0xFF0D4A22),
    acento: Color(0xFF1E7D3A),
    sobreAcento: Color(0xFFFFFFFF),
  ),
  'bache_leve': EstiloDiagnostico(
    nombre: 'Bache leve',
    icono: Icons.warning_amber_rounded,
    fondo: Color(0xFFFFF2C6),
    texto: Color(0xFF4D3800),
    acento: Color(0xFFF2B400),
    sobreAcento: Color(0xFF4D3800),
  ),
  'bache_severo': EstiloDiagnostico(
    nombre: 'Bache severo',
    icono: Icons.dangerous_rounded,
    fondo: Color(0xFFFDE2DF),
    texto: Color(0xFF6A110C),
    acento: Color(0xFFC62828),
    sobreAcento: Color(0xFFFFFFFF),
  ),
};

/// Para claves desconocidas que devuelva la API.
const EstiloDiagnostico estiloDesconocido = EstiloDiagnostico(
  nombre: 'Sin diagnóstico',
  icono: Icons.help_outline_rounded,
  fondo: Color(0xFFEEF1F4),
  texto: Color(0xFF1A1F25),
  acento: Color(0xFF76818C),
  sobreAcento: Color(0xFFFFFFFF),
);

EstiloDiagnostico estiloDe(String clave) => estilosDiagnostico[clave] ?? estiloDesconocido;

// ---------------------------------------------------------------------------
// 2. Espaciado y radios (rejilla de 4 dp)
// ---------------------------------------------------------------------------

abstract final class Espacio {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16; // margen lateral de pantalla
  static const double xl = 24; // separación entre secciones
  static const double xxl = 32;
}

abstract final class Redondeo {
  static const double s = 8; // chips, cuadrito de icono
  static const double m = 12; // botones, campo de modelo
  static const double l = 16; // cards, marco de imagen
}

// ---------------------------------------------------------------------------
// 3. ColorScheme + ThemeData (Material 3, tema claro)
// ---------------------------------------------------------------------------

const ColorScheme esquemaClaro = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.azulVial,
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: AppColors.azulVialClaro,
  onPrimaryContainer: AppColors.azulVialOscuro,
  secondary: AppColors.grisSenal,
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: AppColors.grisSenalClaro,
  onSecondaryContainer: AppColors.grisSenalOscuro,
  tertiary: AppColors.pruebaAcento,
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: AppColors.pruebaFondo,
  onTertiaryContainer: AppColors.pruebaTexto,
  error: AppColors.error,
  onError: Color(0xFFFFFFFF),
  errorContainer: AppColors.errorClaro,
  onErrorContainer: AppColors.errorOscuro,
  surface: AppColors.fondo,
  onSurface: AppColors.texto,
  onSurfaceVariant: AppColors.textoSecundario,
  surfaceContainerLowest: AppColors.tarjeta,
  surfaceContainerLow: Color(0xFFF9FAFB),
  surfaceContainer: Color(0xFFEEF1F4),
  surfaceContainerHigh: Color(0xFFE7EBEF),
  surfaceContainerHighest: Color(0xFFDFE4E9),
  outline: AppColors.borde,
  outlineVariant: AppColors.bordeSuave,
  inverseSurface: AppColors.asfalto,
  onInverseSurface: Color(0xFFEFF2F5),
  inversePrimary: Color(0xFFA3C8EE),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  surfaceTint: Colors.transparent, // sin tinte azul en superficies elevadas
);

ThemeData temaClaro() {
  const esquema = esquemaClaro;
  final bordeCampo = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Redondeo.m),
    borderSide: const BorderSide(color: AppColors.borde),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: esquema.surface,
    // Se fusiona con la tipografía M3 por defecto (Roboto en Android).
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2), // 24: diagnóstico
      titleLarge: TextStyle(fontWeight: FontWeight.w600), // 22 (20 en el AppBar)
      titleMedium: TextStyle(fontWeight: FontWeight.w600), // 16: títulos de tarjeta
      labelLarge: TextStyle(fontWeight: FontWeight.w600), // 14: botones
      labelSmall: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1.0), // 11: rótulos "PASO 1"
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: AppColors.azulVial,
      foregroundColor: Color(0xFFFFFFFF),
      elevation: 0,
      scrolledUnderElevation: 2,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: esquema.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Redondeo.l),
        side: const BorderSide(color: AppColors.bordeSuave),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.tarjeta,
      contentPadding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.l),
      border: bordeCampo,
      enabledBorder: bordeCampo,
      focusedBorder: bordeCampo.copyWith(
        borderSide: const BorderSide(color: AppColors.azulVial, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Redondeo.m)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Redondeo.m)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: Espacio.l),
      minVerticalPadding: Espacio.m,
      iconColor: AppColors.textoSecundario,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.azulVial,
      linearTrackColor: Color(0xFFE7EBEF),
      circularTrackColor: Color(0xFFE7EBEF),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.bordeSuave, space: 1, thickness: 1),
  );
}

// ---------------------------------------------------------------------------
// 4. Componentes de referencia (widgets simples, sin estado)
// ---------------------------------------------------------------------------

/// Rótulo de sección: "PASO 1 · ELIGE EL MODELO".
class RotuloSeccion extends StatelessWidget {
  const RotuloSeccion(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.s),
      child: Text(
        texto.toUpperCase(),
        style: tema.textTheme.labelSmall?.copyWith(color: tema.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// Estado inicial: invita a tomar o elegir una foto.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Espacio.xl, vertical: Espacio.xxl),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Redondeo.l),
        border: Border.all(color: AppColors.bordeSuave),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.azulVialClaro,
            child: Icon(Icons.add_road, size: 32, color: AppColors.azulVial),
          ),
          const SizedBox(height: Espacio.l),
          Text('Analiza una vía', style: tema.textTheme.titleMedium),
          const SizedBox(height: Espacio.xs),
          Text(
            'Toma una foto o elige una de la galería. El modelo marcará los baches '
            'en amarillo (leve) o rojo (severo).',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Cargando: reemplaza el área de resultados mientras la API responde.
class TarjetaCargando extends StatelessWidget {
  const TarjetaCargando({super.key, required this.modelo});
  final String modelo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espacio.xl, vertical: Espacio.xxl),
        child: Column(
          children: [
            const SizedBox(width: 48, height: 48, child: CircularProgressIndicator(strokeWidth: 4)),
            const SizedBox(height: Espacio.l),
            Text('Analizando con $modelo…', style: tema.textTheme.titleMedium),
            const SizedBox(height: Espacio.xs),
            Text(
              'Esto puede tardar unos segundos.',
              style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aviso naranja cuando el modelo no tiene pesos entrenados.
class TarjetaModoPrueba extends StatelessWidget {
  const TarjetaModoPrueba({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      color: AppColors.pruebaFondo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Redondeo.l),
        side: const BorderSide(color: AppColors.pruebaAcento),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Row(
          crossAxisAlignment: .start,
          children: [
            const Icon(Icons.construction_rounded, color: AppColors.pruebaAcento),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Modo prueba\n',
                      style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: 'Este modelo no tiene pesos entrenados. El resultado no es real.'),
                  ],
                ),
                style: tema.textTheme.bodyMedium?.copyWith(color: AppColors.pruebaTexto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Número decimal con coma, como se escribe en español: 0.45 -> "0,45".
String decimalEs(num valor, {int decimales = 2}) => valor.toStringAsFixed(decimales).replaceAll('.', ',');

/// "1 bache detectado" / "3 baches detectados" / "Sin baches detectados".
String textoTotalBaches(int total) => switch (total) {
      0 => 'Sin baches detectados',
      1 => '1 bache detectado',
      _ => '$total baches detectados',
    };

/// "1 leve" / "2 leves" / "1 severo" / "2 severos".
String textoConteoClase(String clase, int n) {
  final nombre = clase == 'bache_severo' ? 'severo' : 'leve';
  return n == 1 ? '1 $nombre' : '$n ${nombre}s';
}

/// Pastilla con el número de baches de una clase: cuadrito de color + "2 leves".
class ChipConteo extends StatelessWidget {
  const ChipConteo({super.key, required this.clase, required this.cantidad});
  final String clase; // 'bache_leve' | 'bache_severo'
  final int cantidad;

  @override
  Widget build(BuildContext context) {
    final e = estiloDe(clase);
    return Container(
      padding: const EdgeInsets.fromLTRB(Espacio.xs, Espacio.xs, Espacio.s + 2, Espacio.xs),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(Redondeo.s),
        border: Border.all(color: e.acento),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: e.acento, borderRadius: BorderRadius.circular(Redondeo.s - 2)),
            child: Icon(e.icono, size: 16, color: e.sobreAcento),
          ),
          const SizedBox(width: Espacio.s - 2),
          Text(
            textoConteoClase(clase, cantidad),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: e.texto,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta principal del resultado: cuántos baches hay y de qué clase (uno por detección).
/// El color y el icono son los de la clase más grave presente (solo visual); el texto son los conteos.
class TarjetaResumen extends StatelessWidget {
  const TarjetaResumen({
    super.key,
    required this.leves,
    required this.severos,
    required this.modelo,
    required this.tiempoMs,
    required this.umbral,
  });

  final int leves;
  final int severos;
  final String modelo;
  final int tiempoMs;
  final double umbral;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final total = leves + severos;
    final e = estiloDe(severos > 0 ? 'bache_severo' : (leves > 0 ? 'bache_leve' : 'buena'));
    return Semantics(
      liveRegion: true,
      child: Card(
        color: e.fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Redondeo.l),
          side: BorderSide(color: e.acento),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: e.acento,
                child: Icon(e.icono, size: 32, color: e.sobreAcento),
              ),
              const SizedBox(width: Espacio.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text('RESULTADO', style: tema.textTheme.labelSmall?.copyWith(color: e.texto)),
                    Text(textoTotalBaches(total), style: tema.textTheme.headlineSmall?.copyWith(color: e.texto)),
                    if (total > 0) ...[
                      const SizedBox(height: Espacio.s),
                      Wrap(
                        spacing: Espacio.s,
                        runSpacing: Espacio.s,
                        children: [
                          if (leves > 0) ChipConteo(clase: 'bache_leve', cantidad: leves),
                          if (severos > 0) ChipConteo(clase: 'bache_severo', cantidad: severos),
                        ],
                      ),
                    ],
                    const SizedBox(height: Espacio.s),
                    Text(
                      '$modelo · $tiempoMs ms · umbral ${decimalEs(umbral)}',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: e.texto,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marco oscuro ("asfalto") para la imagen anotada, con leyenda de colores.
class MarcoImagen extends StatelessWidget {
  const MarcoImagen({super.key, required this.imagen});
  final Widget imagen; // p. ej. Image.memory(bytes, fit: BoxFit.contain)

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textoSobreAsfalto);
    Widget item(Color c, String t) => Row(
          mainAxisSize: .min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(border: Border.all(color: c, width: 2.5)),
            ),
            const SizedBox(width: Espacio.xs + 2),
            Text(t, style: estilo),
          ],
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(Redondeo.l),
      child: ColoredBox(
        color: AppColors.asfalto,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 160, maxHeight: 420),
              child: Center(child: imagen),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Espacio.m, vertical: Espacio.s + 2),
              child: Row(
                children: [
                  item(AppColors.overlayLeve, 'Leve'),
                  const SizedBox(width: Espacio.l),
                  item(AppColors.overlaySevero, 'Severo'),
                  const SizedBox(width: Espacio.l),
                  Expanded(
                    child: Text(
                      'Imagen anotada',
                      style: estilo,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una fila de la lista de detecciones (dentro de una Card con Dividers).
class FilaDeteccion extends StatelessWidget {
  const FilaDeteccion({super.key, required this.clase, required this.confianza});
  final String clase; // 'bache_leve' | 'bache_severo'
  final double confianza; // 0..1

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final e = estiloDe(clase);
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: e.acento, borderRadius: BorderRadius.circular(Redondeo.s)),
        child: Icon(e.icono, size: 22, color: e.sobreAcento),
      ),
      title: Text(e.nombre, style: tema.textTheme.titleSmall),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: Espacio.s),
        child: LinearProgressIndicator(
          value: confianza,
          minHeight: 6,
          color: e.acento,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      trailing: Text(
        '${(confianza * 100).round()} %',
        style: tema.textTheme.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

/// Error de red o de la API, con botón opcional "Reintentar".
class TarjetaError extends StatelessWidget {
  const TarjetaError({
    super.key,
    required this.titulo,
    required this.mensaje,
    this.alReintentar,
  });

  final String titulo; // p. ej. 'Sin conexión con la API'
  final String mensaje;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      color: AppColors.errorClaro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Redondeo.l),
        side: const BorderSide(color: AppColors.error),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_off_rounded, color: AppColors.error),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Text(
                    titulo,
                    style: tema.textTheme.titleMedium?.copyWith(color: AppColors.errorOscuro),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.s),
            Text(mensaje, style: tema.textTheme.bodyMedium?.copyWith(color: AppColors.errorOscuro)),
            if (alReintentar != null) ...[
              const SizedBox(height: Espacio.l),
              FilledButton.icon(
                onPressed: alReintentar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: const Color(0xFFFFFFFF),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
