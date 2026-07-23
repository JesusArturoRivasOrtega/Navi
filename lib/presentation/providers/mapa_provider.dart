import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../data/sources/lugares_datasource.dart';
import '../../data/repositories/todos_repositories_impl.dart';
import '../../domain/entities/lugar_entity.dart';
import '../../domain/repositories/lugares_repository.dart';
import '../../domain/usecases/lugares_usecases.dart';
import 'auth_provider.dart';



final lugaresDataSourceProvider = Provider<LugaresDataSource>((ref) {
  return LugaresDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final lugaresRepositoryProvider = Provider<LugaresRepository>((ref) {
  return LugaresRepositoryImpl(ref.watch(lugaresDataSourceProvider));
});


final observarLugaresProvider =
Provider((ref) => ObservarLugaresUseCase(ref.watch(lugaresRepositoryProvider)));
final observarPorCategoriaProvider =
Provider((ref) => ObservarLugaresPorCategoriaUseCase(ref.watch(lugaresRepositoryProvider)));
final buscarLugaresProvider =
Provider((ref) => BuscarLugaresUseCase(ref.watch(lugaresRepositoryProvider)));
final obtenerLugarPorIdProvider =
Provider((ref) => ObtenerLugarPorIdUseCase(ref.watch(lugaresRepositoryProvider)));
final guardarLugarProvider =
Provider((ref) => AlternarGuardarLugarUseCase(ref.watch(lugaresRepositoryProvider)));
final marcarVisitadoProvider =
Provider((ref) => MarcarVisitadoUseCase(ref.watch(lugaresRepositoryProvider)));
final desmarcarVisitadoProvider =
Provider((ref) => DesmarcarVisitadoUseCase(ref.watch(lugaresRepositoryProvider)));
final calificarLugarProvider =
Provider((ref) => CalificarLugarUseCase(ref.watch(lugaresRepositoryProvider)));
final obtenerMiCalificacionProvider =
Provider((ref) => ObtenerMiCalificacionUseCase(ref.watch(lugaresRepositoryProvider)));


final lugaresStreamProvider = StreamProvider<List<LugarEntity>>((ref) {
  final categoria = ref.watch(
    mapaNotifierProvider.select((s) => s.categoriaSeleccionada),
  );
  return ref.watch(observarPorCategoriaProvider).call(
    categoria == 'Todos' ? null : categoria,
  );
});

final lugaresDisponiblesStreamProvider = StreamProvider<List<LugarEntity>>((ref) {
  return ref.watch(observarLugaresProvider).call();
});

final resultadosBusquedaProvider =
FutureProvider.family<List<LugarEntity>, String>((ref, consulta) async {
  if (consulta.trim().isEmpty) return [];
  final resultado =
  await ref.watch(buscarLugaresProvider).call(consulta.trim());
  return resultado.fold((_) => [], (lista) => lista);
});


class MapaState {
  final String categoriaSeleccionada;
  final String consulta;
  final LugarEntity? lugarSeleccionado;
  final bool buscando;
  final bool procesandoAccion;

  final LugarEntity? destinoNavegacion;
  final List<LatLng> rutaActiva;
  final bool cargandoRuta;
  final double? distanciaMetros;   // distancia total de la ruta en metros
  final double? duracionSegundos;  // duración estimada en segundos

  const MapaState({
    this.categoriaSeleccionada = 'Todos',
    this.consulta = '',
    this.lugarSeleccionado,
    this.buscando = false,
    this.procesandoAccion = false,
    this.destinoNavegacion,
    this.rutaActiva = const [],
    this.cargandoRuta = false,
    this.distanciaMetros,
    this.duracionSegundos,
  });

  bool get navegando => destinoNavegacion != null;

  MapaState copyWith({
    String? categoriaSeleccionada,
    String? consulta,
    LugarEntity? lugarSeleccionado,
    bool limpiarLugar = false,
    bool? buscando,
    bool? procesandoAccion,
    LugarEntity? destinoNavegacion,
    bool limpiarDestino = false,
    List<LatLng>? rutaActiva,
    bool? cargandoRuta,
    double? distanciaMetros,
    double? duracionSegundos,
  }) =>
      MapaState(
        categoriaSeleccionada:
            categoriaSeleccionada ?? this.categoriaSeleccionada,
        consulta: consulta ?? this.consulta,
        lugarSeleccionado:
            limpiarLugar ? null : lugarSeleccionado ?? this.lugarSeleccionado,
        buscando: buscando ?? this.buscando,
        procesandoAccion: procesandoAccion ?? this.procesandoAccion,
        destinoNavegacion:
            limpiarDestino ? null : destinoNavegacion ?? this.destinoNavegacion,
        rutaActiva: rutaActiva ?? this.rutaActiva,
        cargandoRuta: cargandoRuta ?? this.cargandoRuta,
        distanciaMetros: distanciaMetros ?? this.distanciaMetros,
        duracionSegundos: duracionSegundos ?? this.duracionSegundos,
      );
}


class MapaNotifier extends StateNotifier<MapaState> {
  final AlternarGuardarLugarUseCase _guardar;
  final MarcarVisitadoUseCase _marcarVisitado;
  final DesmarcarVisitadoUseCase _desmarcarVisitado;
  final CalificarLugarUseCase _calificar;

  MapaNotifier({
    required AlternarGuardarLugarUseCase guardar,
    required MarcarVisitadoUseCase marcarVisitado,
    required DesmarcarVisitadoUseCase desmarcarVisitado,
    required CalificarLugarUseCase calificar,
  })  : _guardar = guardar,
        _marcarVisitado = marcarVisitado,
        _desmarcarVisitado = desmarcarVisitado,
        _calificar = calificar,
        super(const MapaState());

  void seleccionarCategoria(String categoria) =>
      state = state.copyWith(categoriaSeleccionada: categoria, limpiarLugar: true);

  void seleccionarLugar(LugarEntity lugar) =>
      state = state.copyWith(lugarSeleccionado: lugar);

  void limpiarLugarSeleccionado() =>
      state = state.copyWith(limpiarLugar: true);

  void actualizarConsulta(String consulta) =>
      state = state.copyWith(consulta: consulta, buscando: consulta.isNotEmpty);

  void limpiarBusqueda() =>
      state = state.copyWith(consulta: '', buscando: false);

  Future<void> guardarLugar(String idLugar) async {
    state = state.copyWith(procesandoAccion: true);
    await _guardar(idLugar);
    state = state.copyWith(procesandoAccion: false);
  }

  Future<void> registrarVisita(String idLugar) async {
    state = state.copyWith(procesandoAccion: true);
    await _marcarVisitado(idLugar);
    state = state.copyWith(procesandoAccion: false);
  }

  Future<void> quitarVisita(String idLugar) async {
    state = state.copyWith(procesandoAccion: true);
    await _desmarcarVisitado(idLugar);
    state = state.copyWith(procesandoAccion: false);
  }

  Future<void> calificarLugar(String idLugar, double calificacion) async {
    state = state.copyWith(procesandoAccion: true);
    await _calificar(idLugar, calificacion);
    state = state.copyWith(procesandoAccion: false);
  }


  Future<void> iniciarNavegacion(LugarEntity destino) async {
    state = state.copyWith(
      destinoNavegacion: destino,
      cargandoRuta: true,
      rutaActiva: [],
    );
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final origen = LatLng(pos.latitude, pos.longitude);
      final resultado = await _calcularRutaOSRM(
        origen,
        LatLng(destino.latitud, destino.longitud),
      );
      state = state.copyWith(
        rutaActiva: resultado.puntos,
        distanciaMetros: resultado.distancia,
        duracionSegundos: resultado.duracion,
        cargandoRuta: false,
      );
    } catch (_) {
      state = state.copyWith(cargandoRuta: false);
    }
  }

  Future<void> recalcularDesde(LatLng origen) async {
    final destino = state.destinoNavegacion;
    if (destino == null) return;
    try {
      final resultado = await _calcularRutaOSRM(
        origen,
        LatLng(destino.latitud, destino.longitud),
      );
      state = state.copyWith(
        rutaActiva: resultado.puntos,
        distanciaMetros: resultado.distancia,
        duracionSegundos: resultado.duracion,
      );
    } catch (_) {}
  }

  void cancelarNavegacion() {
    state = state.copyWith(
      limpiarDestino: true,
      rutaActiva: [],
      cargandoRuta: false,
      distanciaMetros: null,
      duracionSegundos: null,
    );
  }

  static Future<_RutaResult> _calcularRutaOSRM(
      LatLng origen, LatLng destino) async {
    final url =
        'https://router.project-osrm.org/route/v1/driving/'
        '${origen.longitude},${origen.latitude};'
        '${destino.longitude},${destino.latitude}'
        '?overview=full&geometries=geojson';

    final client = HttpClient();
    try {
      final req = await client.getUrl(Uri.parse(url))
        ..headers.set('User-Agent', 'NaviApp/1.0');
      final res = await req.close();
      if (res.statusCode != 200) return _RutaResult.empty();
      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final routes = json['routes'] as List?;
      if (routes == null || routes.isEmpty) return _RutaResult.empty();
      final route = routes[0] as Map<String, dynamic>;
      final coords =
          (route['geometry']['coordinates'] as List).cast<List<dynamic>>();
      final puntos = coords
          .map((c) => LatLng(
                (c[1] as num).toDouble(),
                (c[0] as num).toDouble(),
              ))
          .toList();
      return _RutaResult(
        puntos: puntos,
        distancia: (route['distance'] as num?)?.toDouble(),
        duracion: (route['duration'] as num?)?.toDouble(),
      );
    } finally {
      client.close();
    }
  }
}

class _RutaResult {
  final List<LatLng> puntos;
  final double? distancia;
  final double? duracion;
  const _RutaResult({required this.puntos, this.distancia, this.duracion});
  factory _RutaResult.empty() =>
      const _RutaResult(puntos: [], distancia: null, duracion: null);
}

final mapaNotifierProvider =
StateNotifierProvider<MapaNotifier, MapaState>((ref) {
  return MapaNotifier(
    guardar: ref.watch(guardarLugarProvider),
    marcarVisitado: ref.watch(marcarVisitadoProvider),
    desmarcarVisitado: ref.watch(desmarcarVisitadoProvider),
    calificar: ref.watch(calificarLugarProvider),
  );
});