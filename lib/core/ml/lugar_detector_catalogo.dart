import '../../domain/entities/lugar_entity.dart';


class LugarDetectorCatalogo {
  static final Map<String, _LugarSeed> _local = {
    _kParroquia: _LugarSeed(
      id: 'parroquia_santa_maria_asuncion',
      nombre: 'Parroquia Santa María de La Asunción',
      categoria: 'Religioso / Histórico',
      descripcion:
      'Uno de los sitios más representativos de Misantla y un referente religioso e histórico del municipio.',
      contextoHistorico:
      'Su origen se ubica en el siglo XVI. Algunas referencias hablan de 1564–1565 y otras de 1579. También es reconocido como edificio histórico protegido y sigue funcionando como parroquia en el centro de la ciudad.',
      direccion: 'Centro, Misantla, Veracruz',
      horario: 'Horario parroquial / consultar en sitio',
      etiquetas: const ['iglesia', 'parroquia', 'historia', 'misantla'],
    ),
    _kCalvario: _LugarSeed(
      id: 'casa_cultura_calvario',
      nombre: 'Casa de Cultura "El Calvario"',
      categoria: 'Cultural / Histórico',
      descripcion:
      'Uno de los espacios culturales más importantes de Misantla, ubicado en el histórico Cerro del Calvario.',
      contextoHistorico:
      'Fuentes locales señalan que el edificio actual data de 1935 y fue levantado sobre un basamento prehispánico; después se consolidó como Casa de Cultura en 1993 y fue remodelado en 1997.',
      direccion: 'Av. Manuel Ávila Camacho 100, Centro, Misantla, Veracruz',
      horario: 'Horario cultural / consultar en sitio',
      etiquetas: const ['cultura', 'calvario', 'talleres', 'misantla'],
    ),
    _kPocito: _LugarSeed(
      id: 'pocito_nacaquinia',
      nombre: 'Pocito de Nacaquinia',
      categoria: 'Natural / Tradicional',
      descripcion:
      'Manantial muy famoso en Misantla, rodeado de tradición y leyenda popular.',
      contextoHistorico:
      'Una fuente local afirma que nunca se ha secado y que incluso abasteció de agua a la población durante la tromba de 1995. Cada 3 de mayo se celebra ahí el Día de los Pocitos.',
      direccion: 'Misantla, Veracruz',
      horario: 'Visita diurna recomendada',
      etiquetas: const ['manantial', 'tradicion', 'leyenda', 'misantla'],
    ),
    _kPalacio: _LugarSeed(
      id: 'palacio_municipal_misantla',
      nombre: 'Palacio Municipal',
      categoria: 'Cívico / Histórico',
      descripcion: 'Sede del Ayuntamiento de Misantla ubicada en la zona centro.',
      contextoHistorico:
      'Una fuente local vincula el inicio de los trabajos del actual palacio con 1906, durante la gestión de Francisco Cánovas y Pasquel.',
      direccion: 'Centro, Misantla, Veracruz',
      horario: 'Lunes a viernes, de 8:00 a.m. a 4:00 p.m.',
      etiquetas: const ['ayuntamiento', 'gobierno', 'centro', 'misantla'],
    ),
    _kIdolos: _LugarSeed(
      id: 'jardin_los_idolos',
      nombre: 'Jardín Los Ídolos',
      categoria: 'Arqueológico / Cultural',
      descripcion:
      'Pequeño jardín-museo de sitio en el centro de Misantla donde se exhiben esculturas prehispánicas de piedra.',
      contextoHistorico:
      'Las piezas se relacionan con la antigua zona de Tochpan / Los Ídolos y corresponden al periodo posclásico (900–1521 d.C.). Fue inaugurado como jardín el 20 de enero de 1977.',
      direccion: 'Centro, Misantla, Veracruz',
      horario: 'Visita diurna recomendada',
      etiquetas: const ['arqueologia', 'idolos', 'prehispanico', 'misantla'],
    ),
  };

  static const String _kParroquia = 'parroquia santa maria de la asuncion';
  static const String _kCalvario = 'casa de la cultura el calvario';
  static const String _kPocito = 'pocito de nacaquinia';
  static const String _kPalacio = 'palacio municipal';
  static const String _kIdolos = 'el jardin los idolos';
  static const String _kNada = 'no se detecta nada';



  static const Map<String, List<String>> _aliases = {
    _kParroquia: [
      'parroquia santa maria de la asuncion',
      'parroquia santa maria',
      'santa maria de la asuncion',
      'parroquia de la asuncion',
      'parroquia asuncion',
      'iglesia asuncion',
      'santa maria asuncion',
      'parroquia misantla',
    ],
    _kCalvario: [
      'casa de la cultura el calvario',
      'casa de cultura el calvario',
      'el calvario',
      'casa de cultura',
      'calvario misantla',
      'cultura calvario',
    ],
    _kPocito: [
      'pocito de nacaquinia',
      'nacaquinia',
      'pocito',
      'pocito nacaquinia',
    ],
    _kPalacio: [
      'palacio municipal',
      'ayuntamiento',
      'palacio',
      'palacio misantla',
      'ayuntamiento misantla',
    ],
    _kIdolos: [
      'el jardin los idolos',
      'jardin los idolos',
      'los idolos',
      'jardin de los idolos',
      'idolos misantla',
      'jardin idolos',
    ],
  };

  static bool isNoDetectionLabel(String label) {
    return _normalize(label) == _kNada ||
        _normalize(label).contains('no se detecta') ||
        _normalize(label).contains('nada');
  }

  static LugarEntity? findOrCreate(
      String detectedLabel,
      List<LugarEntity> remotePlaces,
      ) {
    final normalizedLabel = _normalize(detectedLabel);

    if (isNoDetectionLabel(detectedLabel)) return null;

    final canonical = _resolveCanonicalLabel(normalizedLabel);
    if (canonical == null) return null;

    final aliases = _aliases[canonical] ?? const [];

    for (final place in remotePlaces) {
      final remoteName = _normalize(place.nombre);
      final matched = aliases.any(
            (alias) {
          final nAlias = _normalize(alias);
          return remoteName.contains(nAlias) ||
              nAlias.contains(remoteName) ||
              _similarityMatch(remoteName, nAlias);
        },
      );

      if (matched) {
        final localSeed = _local[canonical];
        if (localSeed == null) return place;
        return _merge(place, localSeed);
      }
    }

    final seed = _local[canonical];
    if (seed == null) return null;
    return seed.toEntity();
  }

  static bool _similarityMatch(String a, String b) {
    final wordsA = a.split(' ').where((w) => w.length > 3).toSet();
    final wordsB = b.split(' ').where((w) => w.length > 3).toSet();
    if (wordsA.isEmpty || wordsB.isEmpty) return false;
    final common = wordsA.intersection(wordsB);
    final minLen = wordsA.length < wordsB.length ? wordsA.length : wordsB.length;
    return common.length >= (minLen * 0.5).ceil();
  }

  static String? _resolveCanonicalLabel(String label) {
    if (_aliases.containsKey(label)) return label;

    for (final entry in _aliases.entries) {
      for (final alias in entry.value) {
        final nAlias = _normalize(alias);
        if (label == nAlias ||
            label.contains(nAlias) ||
            nAlias.contains(label) ||
            _similarityMatch(label, nAlias)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  static LugarEntity _merge(LugarEntity remote, _LugarSeed local) {
    return LugarEntity(
      id: remote.id,
      nombre: remote.nombre.isNotEmpty ? remote.nombre : local.nombre,
      categoria:
      remote.categoria.isNotEmpty ? remote.categoria : local.categoria,
      descripcion:
      remote.descripcion.isNotEmpty ? remote.descripcion : local.descripcion,
      contextoHistorico:
      (remote.contextoHistorico != null &&
          remote.contextoHistorico!.trim().isNotEmpty)
          ? remote.contextoHistorico
          : local.contextoHistorico,
      urlImagen: remote.urlImagen,
      latitud: remote.latitud,
      longitud: remote.longitud,
      direccion:
      remote.direccion.isNotEmpty ? remote.direccion : local.direccion,
      horario: remote.horario.isNotEmpty ? remote.horario : local.horario,
      calificacion: remote.calificacion,
      totalResenas: remote.totalResenas,
      etiquetas: (remote.etiquetas != null && remote.etiquetas!.isNotEmpty)
          ? remote.etiquetas
          : local.etiquetas,
      esDestacado: remote.esDestacado,
      estaActivo: remote.estaActivo,
      totalVisitas: remote.totalVisitas,
      fechaCreacion: remote.fechaCreacion,
      fechaActualizacion: remote.fechaActualizacion,
    );
  }

  static String _normalize(String value) {
    var s = value.toLowerCase().trim();

    const replacements = {
      'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a',
      'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
      'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
      'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
      'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
      'ñ': 'n',
    };

    replacements.forEach((k, v) {
      s = s.replaceAll(k, v);
    });

    s = s.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }
}

class _LugarSeed {
  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final String contextoHistorico;
  final String direccion;
  final String horario;
  final List<String> etiquetas;

  const _LugarSeed({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.contextoHistorico,
    required this.direccion,
    required this.horario,
    required this.etiquetas,
  });

  LugarEntity toEntity() {
    final now = DateTime.now();
    return LugarEntity(
      id: id,
      nombre: nombre,
      categoria: categoria,
      descripcion: descripcion,
      contextoHistorico: contextoHistorico,
      urlImagen: '',
      latitud: 0,
      longitud: 0,
      direccion: direccion,
      horario: horario,
      calificacion: 0,
      totalResenas: 0,
      etiquetas: etiquetas,
      esDestacado: true,
      estaActivo: true,
      totalVisitas: 0,
      fechaCreacion: now,
      fechaActualizacion: now,
    );
  }
}