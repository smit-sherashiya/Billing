import '../../../core/models/active_status_filter.dart';
import 'party.dart';

abstract interface class PartyRepository {
  Future<List<Party>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  });

  Future<List<Party>> listAllForDuplicateCheck();

  Future<Party?> getById(int id);

  Future<Party> add(PartyDetails details);

  Future<Party> update(int id, PartyDetails details);

  Future<void> setActive(int id, bool isActive);
}
