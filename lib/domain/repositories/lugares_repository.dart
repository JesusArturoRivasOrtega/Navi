import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/lugar_entity.dart';

abstract class LugaresRepository {
  Stream<List<LugarEntity>> observarLugares();
  Stream<List<LugarEntity>> observarLugaresPorCategoria(String? categoria);
  Future<Either<Failure, LugarEntity>> obtenerLugarPorId(String id);
  Future<Either<Failure, List<LugarEntity>>> buscarLugares(String consulta);
  Future<Either<Failure, List<LugarEntity>>> obtenerLugares();
  Future<Either<Failure, List<LugarEntity>>> obtenerLugaresDestacados();
  Future<Either<Failure, Unit>> alternarGuardarLugar(String idLugar);
  Future<Either<Failure, Unit>> marcarComoVisitado(String idLugar);
  Future<Either<Failure, Unit>> desmarcarVisitado(String idLugar);
  Future<Either<Failure, Unit>> calificarLugar(String idLugar, double calificacion);
  Future<double?> obtenerMiCalificacion(String idLugar);
}
