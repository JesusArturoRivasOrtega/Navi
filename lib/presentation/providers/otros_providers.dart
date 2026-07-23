import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ml/lugar_classifier_service.dart';
import '../../core/ml/lugar_detector_catalogo.dart';
import '../../data/repositories/todos_repositories_impl.dart';
import '../../data/sources/admin_datasource.dart';
import '../../data/sources/feed_datasource.dart';
import '../../data/sources/perfil_datasource.dart';
import '../../domain/entities/lugar_entity.dart';
import '../../domain/entities/perfil_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../../domain/repositories/otros_repositories.dart';
import '../../domain/usecases/otros_usecases.dart';
import 'auth_provider.dart';
import 'mapa_provider.dart';

final feedDataSourceProvider = Provider<FeedDataSource>((ref) {
  return FeedDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepositoryImpl(ref.watch(feedDataSourceProvider));
});

final observarFeedProvider = Provider<ObservarFeedUseCase>((ref) {
  return ObservarFeedUseCase(ref.watch(feedRepositoryProvider));
});

final observarPublicacionesUsuarioProvider =
    Provider<ObservarPublicacionesDeUsuarioUseCase>((ref) {
  return ObservarPublicacionesDeUsuarioUseCase(
    ref.watch(feedRepositoryProvider),
  );
});

final observarPublicacionesGuardadasProvider =
    Provider<ObservarPublicacionesGuardadasUseCase>((ref) {
  return ObservarPublicacionesGuardadasUseCase(
    ref.watch(feedRepositoryProvider),
  );
});

final obtenerTendenciasProvider = Provider<ObtenerTendenciasUseCase>((ref) {
  return ObtenerTendenciasUseCase(ref.watch(feedRepositoryProvider));
});

final alternarMeGustaProvider = Provider<AlternarMeGustaUseCase>((ref) {
  return AlternarMeGustaUseCase(ref.watch(feedRepositoryProvider));
});

final guardarPublicacionProvider =
    Provider<AlternarGuardarPublicacionUseCase>((ref) {
  return AlternarGuardarPublicacionUseCase(
    ref.watch(feedRepositoryProvider),
  );
});

/// Returns a stream that never emits, keeping the provider in loading state
/// while Firebase Auth is still restoring the session token.
Stream<T> _aguardarAuth<T>() => StreamController<T>().stream;

final feedStreamProvider = StreamProvider<List<PublicacionEntity>>((ref) {
  if (ref.watch(estadoAuthProvider).isLoading) return _aguardarAuth();
  return ref.watch(observarFeedProvider).call();
});

final publicacionesUsuarioProvider =
    StreamProvider.family<List<PublicacionEntity>, String>((ref, userId) {
  if (ref.watch(estadoAuthProvider).isLoading) return _aguardarAuth();
  return ref.watch(observarPublicacionesUsuarioProvider).call(userId);
});

final publicacionesGuardadasProvider =
    StreamProvider.family<List<PublicacionEntity>, String>((ref, userId) {
  if (ref.watch(estadoAuthProvider).isLoading) return _aguardarAuth();
  return ref.watch(observarPublicacionesGuardadasProvider).call(userId);
});

final observarPublicacionesDeLugarProvider =
    Provider<ObservarPublicacionesDeLugarUseCase>((ref) {
  return ObservarPublicacionesDeLugarUseCase(ref.watch(feedRepositoryProvider));
});

final publicacionesLugarProvider =
    StreamProvider.family<List<PublicacionEntity>, String>((ref, placeId) {
  if (ref.watch(estadoAuthProvider).isLoading) return _aguardarAuth();
  return ref.watch(observarPublicacionesDeLugarProvider).call(placeId);
});

final comentariosProvider =
    StreamProvider.family<List<ComentarioEntity>, String>((ref, idPublicacion) {
  if (ref.watch(estadoAuthProvider).isLoading) return _aguardarAuth();
  return ref.watch(feedDataSourceProvider).observarComentarios(idPublicacion);
});

final tendenciasProvider =
    FutureProvider<List<LugarTendenciaEntity>>((ref) async {
  final resultado = await ref.watch(obtenerTendenciasProvider).call();
  return resultado.fold((_) => [], (lista) => lista);
});

enum FeedTab { paraTi, tendencias }

final feedTabProvider = StateProvider<FeedTab>((_) => FeedTab.paraTi);


class InteraccionPublicacion {
  final bool meGusta;
  final bool guardada;
  final int totalLikes;

  const InteraccionPublicacion({
    required this.meGusta,
    required this.guardada,
    required this.totalLikes,
  });

  InteraccionPublicacion copyWith({
    bool? meGusta,
    bool? guardada,
    int? totalLikes,
  }) {
    return InteraccionPublicacion(
      meGusta: meGusta ?? this.meGusta,
      guardada: guardada ?? this.guardada,
      totalLikes: totalLikes ?? this.totalLikes,
    );
  }
}

class FeedActionsNotifier
    extends StateNotifier<Map<String, InteraccionPublicacion>> {
  final AlternarMeGustaUseCase _meGusta;
  final AlternarGuardarPublicacionUseCase _guardar;

  FeedActionsNotifier({
    required AlternarMeGustaUseCase meGusta,
    required AlternarGuardarPublicacionUseCase guardar,
  })  : _meGusta = meGusta,
        _guardar = guardar,
        super({});

  InteraccionPublicacion obtenerInteraccion(PublicacionEntity pub) {
    return state[pub.id] ??
        InteraccionPublicacion(
          meGusta: pub.meGustaAlUsuario,
          guardada: pub.guardadaPorUsuario,
          totalLikes: pub.totalLikes,
        );
  }

  Future<void> alternarMeGusta(PublicacionEntity pub) async {
    final actual = obtenerInteraccion(pub);

    state = {
      ...state,
      pub.id: actual.copyWith(
        meGusta: !actual.meGusta,
        totalLikes:
            actual.meGusta ? actual.totalLikes - 1 : actual.totalLikes + 1,
      ),
    };

    final resultado = await _meGusta(pub.id);

    resultado.fold(
      (_) {
        state = {
          ...state,
          pub.id: actual,
        };
      },
      (nuevoTotal) {
        final interaccionActual = state[pub.id] ?? actual;
        state = {
          ...state,
          pub.id: interaccionActual.copyWith(totalLikes: nuevoTotal),
        };
      },
    );
  }

  Future<void> alternarGuardado(PublicacionEntity pub) async {
    final actual = obtenerInteraccion(pub);

    state = {
      ...state,
      pub.id: actual.copyWith(guardada: !actual.guardada),
    };

    final resultado = await _guardar(pub.id);

    resultado.fold(
      (_) {
        state = {
          ...state,
          pub.id: actual,
        };
      },
      (_) {},
    );
  }
}

final feedActionsProvider = StateNotifierProvider<FeedActionsNotifier,
    Map<String, InteraccionPublicacion>>((ref) {
  return FeedActionsNotifier(
    meGusta: ref.watch(alternarMeGustaProvider),
    guardar: ref.watch(guardarPublicacionProvider),
  );
});


enum EstadoCamara {
  lista,
  escaneando,
  detectado,
  sinResultado,
}

class CamaraState {
  final bool linternaPrendida;
  final bool camaraFrontal;
  final bool estaEscaneando;
  final EstadoCamara estado;
  final LugarEntity? lugarDetectado;
  final double confianza;
  final String? etiquetaDetectada;
  final String? mensaje;

  const CamaraState({
    this.linternaPrendida = false,
    this.camaraFrontal = false,
    this.estaEscaneando = false,
    this.estado = EstadoCamara.lista,
    this.lugarDetectado,
    this.confianza = 0,
    this.etiquetaDetectada,
    this.mensaje,
  });

  bool get detecto =>
      estado == EstadoCamara.detectado && lugarDetectado != null;

  String? get mensajeError => mensaje;

  CamaraState copyWith({
    bool? linternaPrendida,
    bool? camaraFrontal,
    bool? estaEscaneando,
    EstadoCamara? estado,
    LugarEntity? lugarDetectado,
    bool clearLugarDetectado = false,
    double? confianza,
    String? etiquetaDetectada,
    bool clearEtiqueta = false,
    String? mensaje,
    bool clearMensaje = false,
  }) {
    return CamaraState(
      linternaPrendida: linternaPrendida ?? this.linternaPrendida,
      camaraFrontal: camaraFrontal ?? this.camaraFrontal,
      estaEscaneando: estaEscaneando ?? this.estaEscaneando,
      estado: estado ?? this.estado,
      lugarDetectado:
          clearLugarDetectado ? null : (lugarDetectado ?? this.lugarDetectado),
      confianza: confianza ?? this.confianza,
      etiquetaDetectada:
          clearEtiqueta ? null : (etiquetaDetectada ?? this.etiquetaDetectada),
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
    );
  }
}

final lugarClassifierServiceProvider = Provider<LugarClassifierService>((ref) {
  final service = LugarClassifierService();
  ref.onDispose(service.dispose);
  return service;
});

final camaraNotifierProvider =
    StateNotifierProvider<CamaraNotifier, CamaraState>((ref) {
  return CamaraNotifier(ref.read(lugarClassifierServiceProvider));
});

class CamaraNotifier extends StateNotifier<CamaraState> {
  final LugarClassifierService _classifier;

  CamaraNotifier(this._classifier) : super(const CamaraState());

  void alternarLinterna() {
    state = state.copyWith(linternaPrendida: !state.linternaPrendida);
  }

  void alternarCamara() {
    state = state.copyWith(camaraFrontal: !state.camaraFrontal);
  }

  void reiniciar() {
    state = state.copyWith(
      estado: EstadoCamara.lista,
      estaEscaneando: false,
      confianza: 0,
      clearLugarDetectado: true,
      clearEtiqueta: true,
      clearMensaje: true,
    );
  }

  void setError(String msg) {
    state = state.copyWith(
      estado: EstadoCamara.sinResultado,
      estaEscaneando: false,
      mensaje: msg,
    );
  }

  Future<void> escanearDesdeImagen({
    required String imagePath,
    required List<LugarEntity> places,
  }) async {
    if (state.estaEscaneando) return;

    state = state.copyWith(
      estado: EstadoCamara.escaneando,
      estaEscaneando: true,
      confianza: 0,
      clearLugarDetectado: true,
      clearEtiqueta: true,
      clearMensaje: true,
    );

    try {
      final result = await _classifier.classifyImage(imagePath);

      if (result == null) {
        state = state.copyWith(
          estado: EstadoCamara.sinResultado,
          estaEscaneando: false,
          mensaje: 'No se pudo analizar la imagen.',
        );
        return;
      }

      final bool isNoDetectionClass =
          LugarDetectorCatalogo.isNoDetectionLabel(result.label);

      final bool lowConfidence = result.confidence < 0.70;
      final bool ambiguous =
          (result.confidence - result.secondConfidence) < 0.15;

      if (isNoDetectionClass || lowConfidence || ambiguous) {
        state = state.copyWith(
          estado: EstadoCamara.sinResultado,
          estaEscaneando: false,
          confianza: result.confidence,
          etiquetaDetectada: result.label,
          mensaje:
              'No pude identificar uno de los 5 lugares con suficiente seguridad. Toma otra foto.',
        );
        return;
      }

      final detectedPlace =
          LugarDetectorCatalogo.findOrCreate(result.label, places);

      if (detectedPlace == null) {
        state = state.copyWith(
          estado: EstadoCamara.sinResultado,
          estaEscaneando: false,
          confianza: result.confidence,
          etiquetaDetectada: result.label,
          mensaje:
              'Se detectó una clase, pero no pude mapearla a un lugar válido. Toma otra foto.',
        );
        return;
      }

      state = state.copyWith(
        estado: EstadoCamara.detectado,
        estaEscaneando: false,
        lugarDetectado: detectedPlace,
        confianza: result.confidence,
        etiquetaDetectada: result.label,
        clearMensaje: true,
      );
    } catch (e) {
      state = state.copyWith(
        estado: EstadoCamara.sinResultado,
        estaEscaneando: false,
        mensaje: 'Error al analizar la foto: $e',
      );
    }
  }
}


final perfilDataSourceProvider = Provider<PerfilDataSource>((ref) {
  return PerfilDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
});

final perfilRepositoryProvider = Provider<PerfilRepository>((ref) {
  return PerfilRepositoryImpl(ref.watch(perfilDataSourceProvider));
});

final observarPerfilProvider = Provider<ObservarPerfilActualUseCase>((ref) {
  return ObservarPerfilActualUseCase(ref.watch(perfilRepositoryProvider));
});

final actualizarPerfilProvider = Provider<ActualizarPerfilUseCase>((ref) {
  return ActualizarPerfilUseCase(ref.watch(perfilRepositoryProvider));
});

final subirFotoPerfilProvider = Provider<SubirFotoPerfilUseCase>((ref) {
  return SubirFotoPerfilUseCase(ref.watch(perfilRepositoryProvider));
});

final observarPerfilPorIdProvider = Provider<ObservarPerfilPorIdUseCase>((ref) {
  return ObservarPerfilPorIdUseCase(ref.watch(perfilRepositoryProvider));
});

final seguirUsuarioProvider = Provider<SeguirUsuarioUseCase>((ref) {
  return SeguirUsuarioUseCase(ref.watch(perfilRepositoryProvider));
});

final dejarDeSeguirProvider = Provider<DejarDeSeguirUseCase>((ref) {
  return DejarDeSeguirUseCase(ref.watch(perfilRepositoryProvider));
});

final estaSiguiendoProvider = Provider<EstaSiguiendoUseCase>((ref) {
  return EstaSiguiendoUseCase(ref.watch(perfilRepositoryProvider));
});

final perfilPublicoStreamProvider =
    StreamProvider.family<PerfilEntity?, String>((ref, idUsuario) {
  final lugares = ref.watch(lugaresDisponiblesStreamProvider).valueOrNull ?? [];
  return ref.watch(observarPerfilPorIdProvider).call(idUsuario).map((perfil) {
    if (perfil == null) return null;
    // Calculate achievements using place category data
    return perfil.copyWith(
      logros: CatalogoLogros.calcularParaConLugares(perfil, lugares),
    );
  });
});

final perfilStreamProvider = StreamProvider<PerfilEntity?>((ref) {
  final usuario = ref.watch(usuarioActualProvider);
  if (usuario == null) return Stream.value(null);
  return ref.watch(observarPerfilProvider).call();
});

final perfilConLogrosProvider = Provider<PerfilEntity?>((ref) {
  final perfil = ref.watch(perfilStreamProvider).valueOrNull;
  if (perfil == null) return null;
  final lugares = ref.watch(lugaresDisponiblesStreamProvider).valueOrNull ?? [];
  return perfil.copyWith(
    logros: CatalogoLogros.calcularParaConLugares(perfil, lugares),
  );
});


class EditarPerfilState {
  final bool estaCargando;
  final bool subiendoFoto;
  final bool exitoso;
  final String? mensajeError;

  const EditarPerfilState({
    this.estaCargando = false,
    this.subiendoFoto = false,
    this.exitoso = false,
    this.mensajeError,
  });

  EditarPerfilState copyWith({
    bool? estaCargando,
    bool? subiendoFoto,
    bool? exitoso,
    String? mensajeError,
    bool limpiarError = false,
  }) {
    return EditarPerfilState(
      estaCargando: estaCargando ?? this.estaCargando,
      subiendoFoto: subiendoFoto ?? this.subiendoFoto,
      exitoso: exitoso ?? this.exitoso,
      mensajeError: limpiarError ? null : mensajeError ?? this.mensajeError,
    );
  }
}

class EditarPerfilNotifier extends StateNotifier<EditarPerfilState> {
  final ActualizarPerfilUseCase _actualizar;
  final SubirFotoPerfilUseCase _subirFoto;

  EditarPerfilNotifier({
    required ActualizarPerfilUseCase actualizar,
    required SubirFotoPerfilUseCase subirFoto,
  })  : _actualizar = actualizar,
        _subirFoto = subirFoto,
        super(const EditarPerfilState());

  Future<void> guardar({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  }) async {
    state = state.copyWith(
      estaCargando: true,
      limpiarError: true,
      exitoso: false,
    );

    final resultado = await _actualizar(
      idUsuario: idUsuario,
      nombreCompleto: nombreCompleto,
      nombreUsuario: nombreUsuario,
      biografia: biografia,
    );

    resultado.fold(
      (fallo) {
        state = state.copyWith(
          estaCargando: false,
          mensajeError: fallo.message,
        );
      },
      (_) {
        state = state.copyWith(
          estaCargando: false,
          exitoso: true,
        );
      },
    );
  }

  Future<bool> subirFoto({
    required String idUsuario,
    required File archivoImagen,
  }) async {
    state = state.copyWith(
      subiendoFoto: true,
      limpiarError: true,
    );

    final resultado = await _subirFoto(
      idUsuario: idUsuario,
      archivoImagen: archivoImagen,
    );

    resultado.fold(
      (fallo) {
        state = state.copyWith(
          subiendoFoto: false,
          mensajeError: fallo.message,
        );
      },
      (_) {
        state = state.copyWith(
          subiendoFoto: false,
        );
      },
    );

    return resultado.isRight();
  }

  void reiniciar() => state = const EditarPerfilState();
}

final editarPerfilNotifierProvider =
    StateNotifierProvider<EditarPerfilNotifier, EditarPerfilState>((ref) {
  return EditarPerfilNotifier(
    actualizar: ref.watch(actualizarPerfilProvider),
    subirFoto: ref.watch(subirFotoPerfilProvider),
  );
});


final adminDataSourceProvider = Provider<AdminDataSource>((ref) {
  return AdminDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
  );
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepositoryImpl(ref.watch(adminDataSourceProvider));
});

final obtenerEstadisticasProvider = Provider<ObtenerEstadisticasUseCase>((ref) {
  return ObtenerEstadisticasUseCase(ref.watch(adminRepositoryProvider));
});

final observarTodosLugaresAdminProvider =
    Provider<ObservarTodosLosLugaresUseCase>((ref) {
  return ObservarTodosLosLugaresUseCase(ref.watch(adminRepositoryProvider));
});

final agregarLugarProvider = Provider<AgregarLugarUseCase>((ref) {
  return AgregarLugarUseCase(ref.watch(adminRepositoryProvider));
});

final actualizarLugarProvider = Provider<ActualizarLugarUseCase>((ref) {
  return ActualizarLugarUseCase(ref.watch(adminRepositoryProvider));
});

final eliminarLugarProvider = Provider<EliminarLugarUseCase>((ref) {
  return EliminarLugarUseCase(ref.watch(adminRepositoryProvider));
});

final activarLugarProvider = Provider<AlternarActivoLugarUseCase>((ref) {
  return AlternarActivoLugarUseCase(ref.watch(adminRepositoryProvider));
});

final destacarLugarProvider = Provider<AlternarDestacadoLugarUseCase>((ref) {
  return AlternarDestacadoLugarUseCase(ref.watch(adminRepositoryProvider));
});

final estadisticasProvider = FutureProvider<EstadisticasAdmin>((ref) async {
  final resultado = await ref.watch(obtenerEstadisticasProvider).call();
  return resultado.fold(
    (f) => throw Exception(f.message),
    (stats) => stats,
  );
});

final lugaresAdminStreamProvider = StreamProvider<List<LugarEntity>>((ref) {
  return ref.watch(observarTodosLugaresAdminProvider).call();
});

final consultaAdminProvider = StateProvider<String>((_) => '');
final categoriaAdminProvider = StateProvider<String>((_) => 'Todos');

final lugaresAdminFiltradosProvider = Provider<List<LugarEntity>>((ref) {
  final lugares = ref.watch(lugaresAdminStreamProvider).valueOrNull ?? [];
  final consulta = ref.watch(consultaAdminProvider).toLowerCase();
  final categoria = ref.watch(categoriaAdminProvider);

  return lugares.where((l) {
    final coincideConsulta =
        consulta.isEmpty || l.nombre.toLowerCase().contains(consulta);
    final coincideCategoria = categoria == 'Todos' || l.categoria == categoria;
    return coincideConsulta && coincideCategoria;
  }).toList();
});


class FormularioLugarState {
  final bool estaCargando;
  final bool exitoso;
  final String? mensajeError;

  const FormularioLugarState({
    this.estaCargando = false,
    this.exitoso = false,
    this.mensajeError,
  });

  FormularioLugarState copyWith({
    bool? estaCargando,
    bool? exitoso,
    String? mensajeError,
    bool limpiarError = false,
  }) {
    return FormularioLugarState(
      estaCargando: estaCargando ?? this.estaCargando,
      exitoso: exitoso ?? this.exitoso,
      mensajeError: limpiarError ? null : mensajeError ?? this.mensajeError,
    );
  }
}

class FormularioLugarNotifier extends StateNotifier<FormularioLugarState> {
  final AgregarLugarUseCase _agregar;
  final ActualizarLugarUseCase _actualizar;
  final EliminarLugarUseCase _eliminar;
  final AlternarActivoLugarUseCase _activar;
  final AlternarDestacadoLugarUseCase _destacar;

  FormularioLugarNotifier({
    required AgregarLugarUseCase agregar,
    required ActualizarLugarUseCase actualizar,
    required EliminarLugarUseCase eliminar,
    required AlternarActivoLugarUseCase activar,
    required AlternarDestacadoLugarUseCase destacar,
  })  : _agregar = agregar,
        _actualizar = actualizar,
        _eliminar = eliminar,
        _activar = activar,
        _destacar = destacar,
        super(const FormularioLugarState());

  Future<void> agregar({
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  }) async {
    state = state.copyWith(
      estaCargando: true,
      limpiarError: true,
      exitoso: false,
    );

    final r = await _agregar(
      nombre: nombre,
      categoria: categoria,
      descripcion: descripcion,
      contextoHistorico: contextoHistorico,
      urlImagen: urlImagen,
      latitud: latitud,
      longitud: longitud,
      direccion: direccion,
      horario: horario,
    );

    r.fold(
      (f) {
        state = state.copyWith(
          estaCargando: false,
          mensajeError: f.message,
        );
      },
      (_) {
        state = state.copyWith(
          estaCargando: false,
          exitoso: true,
        );
      },
    );
  }

  Future<void> actualizar({
    required String idLugar,
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  }) async {
    state = state.copyWith(
      estaCargando: true,
      limpiarError: true,
      exitoso: false,
    );

    final r = await _actualizar(
      idLugar: idLugar,
      nombre: nombre,
      categoria: categoria,
      descripcion: descripcion,
      contextoHistorico: contextoHistorico,
      urlImagen: urlImagen,
      latitud: latitud,
      longitud: longitud,
      direccion: direccion,
      horario: horario,
    );

    r.fold(
      (f) {
        state = state.copyWith(
          estaCargando: false,
          mensajeError: f.message,
        );
      },
      (_) {
        state = state.copyWith(
          estaCargando: false,
          exitoso: true,
        );
      },
    );
  }

  Future<bool> eliminar(String idLugar) async {
    state = state.copyWith(
      estaCargando: true,
      limpiarError: true,
    );

    final r = await _eliminar(idLugar);

    state = state.copyWith(estaCargando: false);
    return r.isRight();
  }

  Future<void> cambiarActivo(String idLugar, bool estaActivo) async {
    await _activar(idLugar, estaActivo);
  }

  Future<void> cambiarDestacado(String idLugar, bool esDestacado) async {
    await _destacar(idLugar, esDestacado);
  }

  void reiniciar() => state = const FormularioLugarState();
}

final formularioLugarNotifierProvider =
    StateNotifierProvider<FormularioLugarNotifier, FormularioLugarState>((ref) {
  return FormularioLugarNotifier(
    agregar: ref.watch(agregarLugarProvider),
    actualizar: ref.watch(actualizarLugarProvider),
    eliminar: ref.watch(eliminarLugarProvider),
    activar: ref.watch(activarLugarProvider),
    destacar: ref.watch(destacarLugarProvider),
  );
});
