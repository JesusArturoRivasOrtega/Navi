import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/lugar_entity.dart';

class LugarModel extends LugarEntity {
  const LugarModel({
    required super.id, required super.nombre, required super.categoria,
    required super.descripcion, super.contextoHistorico, required super.urlImagen,
    required super.latitud, required super.longitud, required super.direccion,
    required super.horario, super.calificacion, super.totalResenas, super.etiquetas,
    super.esDestacado, super.estaActivo, super.totalVisitas,
    required super.fechaCreacion, required super.fechaActualizacion,
  });

  factory LugarModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final ubicacion = d['location'] as Map<String, dynamic>?;
    return LugarModel(
      id: doc.id,
      nombre: d['name'] as String? ?? '',
      categoria: d['category'] as String? ?? 'Otros',
      descripcion: d['description'] as String? ?? '',
      contextoHistorico: d['historicalContext'] as String?,
      urlImagen: d['imageUrl'] as String? ?? '',
      latitud: (ubicacion?['lat'] as num?)?.toDouble() ?? 19.4326,
      longitud: (ubicacion?['lng'] as num?)?.toDouble() ?? -99.1332,
      direccion: d['address'] as String? ?? '',
      horario: d['schedule'] as String? ?? '',
      calificacion: (d['rating'] as num?)?.toDouble() ?? 0.0,
      totalResenas: d['reviewsCount'] as int? ?? 0,
      etiquetas: List<String>.from(d['tags'] ?? []),
      esDestacado: d['isHighlighted'] as bool? ?? false,
      estaActivo: d['isActive'] as bool? ?? true,
      totalVisitas: d['visitsCount'] as int? ?? 0,
      fechaCreacion: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fechaActualizacion: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': nombre, 'category': categoria, 'description': descripcion,
    'historicalContext': contextoHistorico, 'imageUrl': urlImagen,
    'location': {'lat': latitud, 'lng': longitud},
    'address': direccion, 'schedule': horario,
    'rating': calificacion, 'reviewsCount': totalResenas,
    'tags': etiquetas, 'isHighlighted': esDestacado,
    'isActive': estaActivo, 'visitsCount': totalVisitas,
    'createdAt': Timestamp.fromDate(fechaCreacion),
    'updatedAt': Timestamp.fromDate(fechaActualizacion),
  };
}
