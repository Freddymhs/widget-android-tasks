import '../entities/daily_snapshot.dart';

/// Solo lectura: ninguna implementación escribe en las fuentes.
/// No retorna `Either`: las fallas son parciales y viajan como avisos.
abstract class DailyViewRepository {
  Future<DailySnapshot> load();
}
