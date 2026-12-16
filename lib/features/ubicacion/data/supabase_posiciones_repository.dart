import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/inserciones_en_tiempo_real.dart';
import '../domain/entities/posicion.dart';
import '../domain/repositories/posiciones_repository.dart';

class SupabasePosicionesRepository implements PosicionesRepository {
  SupabasePosicionesRepository(this._db, this._vehiculoId);

  final SupabaseClient _db;
  final String _vehiculoId;

  @override
  Future<void> guardar(Posicion posicion) => _db.from('posiciones').insert({
    'vehiculo_id': _vehiculoId,
    'latitud': posicion.latitud,
    'longitud': posicion.longitud,
  });

  @override
  Future<Posicion?> ultima() async {
    final fila = await _db
        .from('posiciones')
        .select()
        .eq('vehiculo_id', _vehiculoId)
        .order('creado_en', ascending: false)
        .limit(1)
        .maybeSingle();
    return fila == null ? null : _desdeFila(fila);
  }

  @override
  Stream<Posicion> nuevas() => insercionesEnTiempoReal(
    _db,
    canal: 'posiciones-$_vehiculoId',
    tabla: 'posiciones',
    filtro: PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'vehiculo_id',
      value: _vehiculoId,
    ),
  ).map(_desdeFila);

  Posicion _desdeFila(Map<String, dynamic> fila) => Posicion(
    latitud: (fila['latitud'] as num).toDouble(),
    longitud: (fila['longitud'] as num).toDouble(),
    instante: DateTime.parse(fila['creado_en'] as String).toLocal(),
  );
}
