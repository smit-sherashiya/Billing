import 'package:flutter/foundation.dart';

import '../../../core/models/active_status_filter.dart';
import '../domain/broker.dart';
import '../domain/broker_repository.dart';

class BrokerListController extends ChangeNotifier {
  BrokerListController(this._repository);

  final BrokerRepository _repository;

  List<Broker> brokers = const [];
  ActiveStatusFilter status = ActiveStatusFilter.active;
  String query = '';
  bool loading = false;
  bool initialized = false;
  String? errorMessage;

  Future<void> load() async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      brokers = await _repository.list(query: query, status: status);
    } catch (_) {
      errorMessage = 'Brokers could not be loaded from local storage.';
    } finally {
      loading = false;
      initialized = true;
      notifyListeners();
    }
  }

  Future<void> setQuery(String value) async {
    query = value.trim();
    await load();
  }

  Future<void> setStatus(ActiveStatusFilter value) async {
    status = value;
    await load();
  }

  Future<void> setActive(Broker broker, bool value) async {
    await _repository.setActive(broker.id, value);
    await load();
  }
}
