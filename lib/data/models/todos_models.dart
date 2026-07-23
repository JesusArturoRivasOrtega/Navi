import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/usuario_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../../domain/entities/perfil_entity.dart';


class UsuarioModel extends UsuarioEntity {
  const UsuarioModel({
    required super.id,
    required super.correo,
    required super.nombreCompleto,
    required super.nombreUsuario,
    super.urlFoto,
    super.biografia,
    super.esAdmin,
    super.totalFotos,
    super.totalSeguidores,
    super.totalSiguiendo,
    super.totalLikes,
    super.idsLugaresVisitados,
    super.idsLugaresGuardados,
    required super.fechaCreacion,
  });

  factory UsuarioModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    return UsuarioModel(
      id: doc.id,
      correo: d['email'] as String? ?? '',
      nombreCompleto: d['fullName'] as String? ?? '',
      nombreUsuario: d['username'] as String? ?? '',
      urlFoto: d['photoUrl'] as String?,
      biografia: d['bio'] as String?,
      esAdmin: d['isAdmin'] as bool? ?? false,
      totalFotos: d['photosCount'] as int? ?? 0,
      totalSeguidores: d['followersCount'] as int? ?? 0,
      totalSiguiendo: d['followingCount'] as int? ?? 0,
      totalLikes: d['likesCount'] as int? ?? 0,
      idsLugaresVisitados: List<String>.from(d['visitedPlaceIds'] ?? []),
      idsLugaresGuardados: List<String>.from(d['savedPlaceIds'] ?? []),
      fechaCreacion:
      (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'email': correo,
    'fullName': nombreCompleto,
    'username': nombreUsuario,
    'photoUrl': urlFoto,
    'bio': biografia,
    'isAdmin': esAdmin,
    'photosCount': totalFotos,
    'followersCount': totalSeguidores,
    'followingCount': totalSiguiendo,
    'likesCount': totalLikes,
    'visitedPlaceIds': idsLugaresVisitados,
    'savedPlaceIds': idsLugaresGuardados,
    'createdAt': Timestamp.fromDate(fechaCreacion),
  };
}


class PublicacionModel extends PublicacionEntity {
  const PublicacionModel({
    required super.id,
    required super.idUsuario,
    required super.nombreUsuario,
    super.urlFotoUsuario,
    required super.idLugar,
    required super.nombreLugar,
    super.categoriaLugar,
    required super.urlImagen,
    super.descripcion,
    super.etiquetas,
    super.totalLikes,
    super.totalComentarios,
    super.meGustaAlUsuario,
    super.guardadaPorUsuario,
    required super.fechaCreacion,
  });

  factory PublicacionModel.fromFirestore(
      DocumentSnapshot doc, {
        String? idUsuarioActual,
      }) {
    final d = doc.data() as Map<String, dynamic>;
    final likeDe = List<String>.from(d['likedBy'] ?? []);
    final guardadaPor = List<String>.from(d['savedBy'] ?? []);

    return PublicacionModel(
      id: doc.id,
      idUsuario: d['userId'] as String? ?? '',
      nombreUsuario: d['username'] as String? ?? '',
      urlFotoUsuario: d['userPhotoUrl'] as String?,
      idLugar: d['placeId'] as String? ?? '',
      nombreLugar: d['placeName'] as String? ?? '',
      categoriaLugar: d['placeCategory'] as String?,
      urlImagen: d['imageUrl'] as String? ?? '',
      descripcion: d['caption'] as String?,
      etiquetas: List<String>.from(d['hashtags'] ?? []),
      totalLikes: d['likesCount'] as int? ?? 0,
      totalComentarios: d['commentsCount'] as int? ?? 0,
      meGustaAlUsuario:
      idUsuarioActual != null && likeDe.contains(idUsuarioActual),
      guardadaPorUsuario:
      idUsuarioActual != null && guardadaPor.contains(idUsuarioActual),
      fechaCreacion:
      (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': idUsuario,
    'username': nombreUsuario,
    'userPhotoUrl': urlFotoUsuario,
    'placeId': idLugar,
    'placeName': nombreLugar,
    'placeCategory': categoriaLugar,
    'imageUrl': urlImagen,
    'caption': descripcion,
    'hashtags': etiquetas,
    'likesCount': 0,
    'commentsCount': 0,
    'likedBy': <String>[],
    'savedBy': <String>[],
    'createdAt': FieldValue.serverTimestamp(),
  };
}


class PerfilModel extends PerfilEntity {
  const PerfilModel({
    required super.id,
    required super.correo,
    required super.nombreCompleto,
    required super.nombreUsuario,
    super.urlFoto,
    super.biografia,
    super.ubicacion,
    super.esAdmin,
    super.totalFotos,
    super.totalSeguidores,
    super.totalSiguiendo,
    super.totalLikes,
    super.idsLugaresVisitados,
    super.idsLugaresGuardados,
    super.logros,
    required super.fechaCreacion,
  });

  factory PerfilModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    return PerfilModel(
      id: doc.id,
      correo: d['email'] as String? ?? '',
      nombreCompleto: d['fullName'] as String? ?? '',
      nombreUsuario: d['username'] as String? ?? '',
      urlFoto: d['photoUrl'] as String?,
      biografia: d['bio'] as String?,
      ubicacion: d['location'] as String?,
      esAdmin: d['isAdmin'] as bool? ?? false,
      totalFotos: d['photosCount'] as int? ?? 0,
      totalSeguidores: d['followersCount'] as int? ?? 0,
      totalSiguiendo: d['followingCount'] as int? ?? 0,
      totalLikes: d['likesCount'] as int? ?? 0,
      idsLugaresVisitados: List<String>.from(d['visitedPlaceIds'] ?? []),
      idsLugaresGuardados: List<String>.from(d['savedPlaceIds'] ?? []),
      fechaCreacion:
      (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toUpdateMap({
    String? nombreCompleto,
    String? nombreUsuario,
    String? biografia,
    String? urlFoto,
  }) =>
      {
        if (nombreCompleto != null) 'fullName': nombreCompleto,
        if (nombreUsuario != null) 'username': nombreUsuario,
        'bio': biografia ?? '',
        if (urlFoto != null) 'photoUrl': urlFoto,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}


class LugarTendenciaModel extends LugarTendenciaEntity {
  const LugarTendenciaModel({
    required super.idLugar,
    required super.nombreLugar,
    required super.urlImagen,
    required super.totalPublicaciones,
    super.categoria,
  });

  factory LugarTendenciaModel.fromMap(Map<String, dynamic> m) =>
      LugarTendenciaModel(
        idLugar: m['placeId'] as String? ?? '',
        nombreLugar: m['placeName'] as String? ?? '',
        urlImagen: m['imageUrl'] as String? ?? '',
        totalPublicaciones: m['postsCount'] as int? ?? 0,
        categoria: m['category'] as String?,
      );
}


class ComentarioModel extends ComentarioEntity {
  const ComentarioModel({
    required super.id,
    required super.idUsuario,
    required super.nombreUsuario,
    super.urlFotoUsuario,
    required super.texto,
    required super.fechaCreacion,
  });

  factory ComentarioModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ComentarioModel(
      id: doc.id,
      idUsuario: d['userId'] as String? ?? '',
      nombreUsuario: d['username'] as String? ?? '',
      urlFotoUsuario: d['userPhotoUrl'] as String?,
      texto: d['text'] as String? ?? '',
      fechaCreacion:
          (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': idUsuario,
        'username': nombreUsuario,
        'userPhotoUrl': urlFotoUsuario,
        'text': texto,
        'createdAt': FieldValue.serverTimestamp(),
      };
}