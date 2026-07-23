import 'package:equatable/equatable.dart';
import 'lugar_entity.dart';

class LogroEntity extends Equatable {
  final String id;
  final String titulo;
  final String emoji;
  final String descripcion;
  final int conteo;
  final bool desbloqueado;

  const LogroEntity({
    required this.id, required this.titulo,
    required this.emoji, required this.descripcion,
    this.conteo = 0, this.desbloqueado = false,
  });

  @override
  List<Object?> get props =>
      [id, titulo, emoji, descripcion, conteo, desbloqueado];
}

class PerfilEntity extends Equatable {
  final String id;
  final String correo;
  final String nombreCompleto;
  final String nombreUsuario;
  final String? urlFoto;
  final String? biografia;
  final String? ubicacion;
  final bool esAdmin;
  final int totalFotos;
  final int totalSeguidores;
  final int totalSiguiendo;
  final int totalLikes;
  final List<String> idsLugaresVisitados;
  final List<String> idsLugaresGuardados;
  final List<LogroEntity> logros;
  final DateTime fechaCreacion;

  const PerfilEntity({
    required this.id, required this.correo,
    required this.nombreCompleto, required this.nombreUsuario,
    this.urlFoto, this.biografia, this.ubicacion,
    this.esAdmin = false, this.totalFotos = 0,
    this.totalSeguidores = 0, this.totalSiguiendo = 0, this.totalLikes = 0,
    this.idsLugaresVisitados = const [], this.idsLugaresGuardados = const [],
    this.logros = const [], required this.fechaCreacion,
  });

  PerfilEntity copyWith({
    String? nombreCompleto, String? nombreUsuario, String? urlFoto,
    String? biografia, String? ubicacion, int? totalFotos,
    int? totalSeguidores, int? totalSiguiendo, int? totalLikes,
    List<String>? idsLugaresVisitados, List<String>? idsLugaresGuardados,
    List<LogroEntity>? logros,
  }) {
    return PerfilEntity(
      id: id, correo: correo, esAdmin: esAdmin, fechaCreacion: fechaCreacion,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      urlFoto: urlFoto ?? this.urlFoto,
      biografia: biografia ?? this.biografia,
      ubicacion: ubicacion ?? this.ubicacion,
      totalFotos: totalFotos ?? this.totalFotos,
      totalSeguidores: totalSeguidores ?? this.totalSeguidores,
      totalSiguiendo: totalSiguiendo ?? this.totalSiguiendo,
      totalLikes: totalLikes ?? this.totalLikes,
      idsLugaresVisitados: idsLugaresVisitados ?? this.idsLugaresVisitados,
      idsLugaresGuardados: idsLugaresGuardados ?? this.idsLugaresGuardados,
      logros: logros ?? this.logros,
    );
  }

  @override
  List<Object?> get props => [id, correo, nombreCompleto, nombreUsuario,
    urlFoto, biografia, ubicacion, esAdmin, totalFotos, totalSeguidores,
    totalSiguiendo, totalLikes, idsLugaresVisitados, idsLugaresGuardados,
    logros, fechaCreacion];
}

abstract class CatalogoLogros {
  static const List<LogroEntity> todos = [
    LogroEntity(id: 'explorador',   titulo: 'Explorador',  emoji: '🏛️', descripcion: 'Visita 5 museos'),
    LogroEntity(id: 'playero',      titulo: 'Playero',     emoji: '🏖️', descripcion: 'Visita 3 playas'),
    LogroEntity(id: 'gastronomico', titulo: 'Gourmet',     emoji: '🍽️', descripcion: 'Visita 10 restaurantes'),
    LogroEntity(id: 'fotografo',    titulo: 'Fotógrafo',   emoji: '📸', descripcion: 'Sube 50 fotos'),
    LogroEntity(id: 'popular',      titulo: 'Popular',     emoji: '⭐', descripcion: 'Recibe 1K likes'),
  ];

  static List<LogroEntity> calcularPara(PerfilEntity perfil) {
    return calcularParaConLugares(perfil, []);
  }

  static List<LogroEntity> calcularParaConLugares(
    PerfilEntity perfil,
    List<LugarEntity> todosLugares,
  ) {
    final visitados = todosLugares
        .where((l) => perfil.idsLugaresVisitados.contains(l.id))
        .toList();

    final museosCount = visitados
        .where((l) => l.categoria.toLowerCase() == 'museos')
        .length;
    final playasCount = visitados
        .where((l) => l.categoria.toLowerCase() == 'playas')
        .length;
    final restaurantesCount = visitados
        .where((l) => l.categoria.toLowerCase() == 'restaurantes')
        .length;

    return todos.map((logro) {
      int conteo = 0;
      bool desbloqueado = false;
      switch (logro.id) {
        case 'explorador':
          conteo = museosCount;
          desbloqueado = conteo >= 5;
          break;
        case 'playero':
          conteo = playasCount;
          desbloqueado = conteo >= 3;
          break;
        case 'gastronomico':
          conteo = restaurantesCount;
          desbloqueado = conteo >= 10;
          break;
        case 'fotografo':
          conteo = perfil.totalFotos;
          desbloqueado = conteo >= 50;
          break;
        case 'popular':
          conteo = perfil.totalLikes;
          desbloqueado = conteo >= 1000;
          break;
      }
      return LogroEntity(
        id: logro.id,
        titulo: logro.titulo,
        emoji: logro.emoji,
        descripcion: logro.descripcion,
        conteo: conteo,
        desbloqueado: desbloqueado,
      );
    }).toList();
  }
}
