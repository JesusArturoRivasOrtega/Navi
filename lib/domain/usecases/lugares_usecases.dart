import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/lugar_entity.dart';
import '../repositories/lugares_repository.dart';

class ObservarLugaresUseCase {
  final LugaresRepository _r;
  const ObservarLugaresUseCase(this._r);
  Stream<List<LugarEntity>> call() => _r.observarLugares();
}

class ObservarLugaresPorCategoriaUseCase {
  final LugaresRepository _r;
  const ObservarLugaresPorCategoriaUseCase(this._r);
  Stream<List<LugarEntity>> call(String? categoria) =>
      _r.observarLugaresPorCategoria(categoria);
}

class ObtenerLugarPorIdUseCase {
  final LugaresRepository _r;
  const ObtenerLugarPorIdUseCase(this._r);
  Future<Either<Failure, LugarEntity>> call(String id) => _r.obtenerLugarPorId(id);
}

class BuscarLugaresUseCase {
  final LugaresRepository _r;
  const BuscarLugaresUseCase(this._r);
  Future<Either<Failure, List<LugarEntity>>> call(String consulta) =>
      _r.buscarLugares(consulta);
}

class AlternarGuardarLugarUseCase {
  final LugaresRepository _r;
  const AlternarGuardarLugarUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar) => _r.alternarGuardarLugar(idLugar);
}

class MarcarVisitadoUseCase {
  final LugaresRepository _r;
  const MarcarVisitadoUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar) => _r.marcarComoVisitado(idLugar);
}

class DesmarcarVisitadoUseCase {
  final LugaresRepository _r;
  const DesmarcarVisitadoUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar) => _r.desmarcarVisitado(idLugar);
}

class CalificarLugarUseCase {
  final LugaresRepository _r;
  const CalificarLugarUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar, double calificacion) =>
      _r.calificarLugar(idLugar, calificacion);
}

class ObtenerMiCalificacionUseCase {
  final LugaresRepository _r;
  const ObtenerMiCalificacionUseCase(this._r);
  Future<double?> call(String idLugar) => _r.obtenerMiCalificacion(idLugar);
}
