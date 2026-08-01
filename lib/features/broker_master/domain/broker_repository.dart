import '../../../core/models/active_status_filter.dart';
import 'broker.dart';

abstract interface class BrokerRepository {
  Future<List<Broker>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  });

  Future<List<Broker>> listAllForDuplicateCheck();

  Future<Broker?> getById(int id);

  Future<Broker> add(BrokerDetails details);

  Future<Broker> update(int id, BrokerDetails details);

  Future<void> setActive(int id, bool isActive);
}
