import '../../domain/entities/vehicle_type.dart';
import '../../domain/repositories/vehicle_type_repository.dart';

/// Patrón Decorator: añade una caché en memoria al catálogo de tipos.
///
/// El catálogo cambia muy poco y se consulta en casi todas las pantallas, así
/// que mantenerlo en memoria elimina la mayoría de lecturas a SQLite. Toda
/// escritura invalida la caché para no servir datos obsoletos.
class CachedVehicleTypeRepository implements VehicleTypeRepository {
  CachedVehicleTypeRepository(this._inner);

  final VehicleTypeRepository _inner;
  List<VehicleType>? _cache;

  @override
  Future<List<VehicleType>> getAll() async {
    final cached = _cache;
    if (cached != null) return cached;

    final types = await _inner.getAll();
    final immutable = List<VehicleType>.unmodifiable(types);
    _cache = immutable;
    return immutable;
  }

  @override
  Future<int> add(VehicleType type) async {
    final id = await _inner.add(type);
    _invalidate();
    return id;
  }

  @override
  Future<void> update(VehicleType type) async {
    await _inner.update(type);
    _invalidate();
  }

  @override
  Future<void> delete(int id) async {
    await _inner.delete(id);
    _invalidate();
  }

  @override
  Future<List<int>> addAll(List<VehicleType> types) async {
    final ids = await _inner.addAll(types);
    _invalidate();
    return ids;
  }

  void _invalidate() => _cache = null;
}
