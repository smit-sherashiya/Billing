import '../../../core/models/active_status_filter.dart';
import 'quality.dart';

class LastActiveQualityException implements Exception {
  const LastActiveQualityException();

  String get message =>
      'At least one Quality must remain active. Activate or add another '
      'Quality before deactivating this one.';

  @override
  String toString() => message;
}

abstract interface class QualityRepository {
  Future<void> ensureDefaultSeeded();

  Future<List<Quality>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  });

  Future<Quality?> getById(int id);

  Future<Quality> add(QualityDetails details);

  Future<Quality> update(int id, QualityDetails details);

  Future<void> setActive(int id, bool isActive);
}
