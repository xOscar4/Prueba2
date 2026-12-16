import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/inserciones_en_tiempo_real.dart';
import '../../sensor/domain/entities/frenazo.dart';
import '../../ubicacion/domain/entities/posicion.dart';
import '../domain/entities/alerta_conduccion.dart';
import '../domain/repositories/eventos_repository.dart';

class SupabaseEventosRepository implements EventosRepository {
  SupabaseEventosRepository(this._db, this._vehiculoId);

  final SupabaseClient _db;
  final String _vehiculoId;

  static const _frenazo = 'frenazo';
  static const _conduccionBrusca = 'conduccion_brusca';

  @override
  Future<DateTime?> ultimoFrenazo() async {
    final fila = await _db
        .from('eventos')
        .select('ocurrido_en')
        .eq('vehiculo_id', _vehiculoId)
        .eq('tipo', _frenazo)
        .order('ocurrido_en', ascending: false)
        .limit(1)
        .maybeSingle();
    return fila == null ? null : DateTime.parse(fila['ocurrido_en'] as String);
  }

  @override
  Future<void> guardarFrenazo(Frenazo frenazo, Posicion? posicion) =>
      _guardar(_frenazo, frenazo, posicion);

  @override
  Future<void> guardarConduccionBrusca(Frenazo frenazo, Posicion? posicion) =>
      _guardar(_conduccionBrusca, frenazo, posicion);

  Future<void> _guardar(String tipo, Frenazo frenazo, Posicion? posicion) {
    return _db.from('eventos').insert({
      'vehiculo_id': _vehiculoId,
      'tipo': tipo,
      'lectura': frenazo.lecturaPico,
      'latitud': posicion?.latitud,
      'longitud': posicion?.longitud,
      'fuente': frenazo.fuente.name,
      'ocurrido_en': frenazo.instante.toUtc().toIso8601String(),
    });
  }

  @override
  Stream<AlertaConduccion> alertas() =>
      insercionesEnTiempoReal(
            _db,
            canal: 'alertas-$_vehiculoId',
            tabla: 'eventos',
            filtro: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'tipo',
              value: _conduccionBrusca,
            ),
          )
          .where((fila) => fila['vehiculo_id'] == _vehiculoId)
          .map(
            (fila) => AlertaConduccion(
              instante: DateTime.parse(fila['ocurrido_en'] as String).toLocal(),
              latitud: (fila['latitud'] as num?)?.toDouble(),
              longitud: (fila['longitud'] as num?)?.toDouble(),
            ),
          );
}
