import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../application/broker_list_controller.dart';
import '../domain/broker.dart';

class BrokerListScreen extends ConsumerStatefulWidget {
  const BrokerListScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<BrokerListScreen> createState() => _BrokerListScreenState();
}

class _BrokerListScreenState extends ConsumerState<BrokerListScreen> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(brokerListControllerProvider);
    final initialQuery = widget.initialQuery?.isNotEmpty == true
        ? widget.initialQuery!
        : controller.query;
    _searchController = TextEditingController(text: initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery?.isNotEmpty == true) {
        controller.setQuery(widget.initialQuery!);
      } else {
        controller.load();
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      ref.read(brokerListControllerProvider).setQuery(value);
    });
  }

  Future<void> _open(String location) async {
    await context.push<Object?>(location);
    if (mounted) {
      await ref.read(brokerListControllerProvider).load();
    }
  }

  Future<void> _changeActiveState(Broker broker) async {
    final next = !broker.isActive;
    if (!next) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate broker?'),
          content: Text(
            '${broker.details.brokerName} will remain stored locally and can '
            'be reactivated later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await ref.read(brokerListControllerProvider).setActive(broker, next);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(brokerListControllerProvider);
    return DesktopShell(
      selectedIndex: 2,
      title: 'Broker Master',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
          return Padding(
            padding: EdgeInsets.all(gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title: 'Broker Master',
                  subtitle:
                      'Maintain broker contact details for Challan selection.',
                  actions: [
                    SpeedyButton.primary(
                      key: const Key('add-broker-action'),
                      label: 'Add Broker',
                      icon: Icons.add,
                      onPressed: () => _open('/brokers/new'),
                    ),
                  ],
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(
                  padding: const EdgeInsets.all(SpeedySpacing.sm),
                  child: LayoutBuilder(
                    builder: (context, toolbarConstraints) => Wrap(
                      spacing: SpeedySpacing.xs,
                      runSpacing: SpeedySpacing.xs,
                      children: [
                        SizedBox(
                          key: const Key('broker-search'),
                          width: toolbarConstraints.maxWidth < 720
                              ? toolbarConstraints.maxWidth
                              : 340,
                          child: SpeedySearchField(
                            controller: _searchController,
                            hintText: 'Search Broker, contact, or mobile',
                            semanticLabel: 'Search brokers',
                            onChanged: _search,
                          ),
                        ),
                        SizedBox(
                          width: 176,
                          child: DropdownButtonFormField<ActiveStatusFilter>(
                            key: ValueKey(
                              'broker-status-${controller.status.name}',
                            ),
                            initialValue: controller.status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: ActiveStatusFilter.active,
                                child: Text('Active'),
                              ),
                              DropdownMenuItem(
                                value: ActiveStatusFilter.inactive,
                                child: Text('Inactive'),
                              ),
                              DropdownMenuItem(
                                value: ActiveStatusFilter.all,
                                child: Text('All'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(brokerListControllerProvider)
                                    .setStatus(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: SpeedySpacing.md),
                Expanded(child: _content(controller)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content(BrokerListController controller) {
    if (controller.loading) {
      return const SpeedyLoadingState(message: 'Loading brokers…');
    }
    if (controller.errorMessage case final message?) {
      return SpeedyErrorState(
        title: 'Brokers could not be loaded',
        message: message,
        onAction: controller.load,
      );
    }
    if (controller.brokers.isEmpty) {
      final filtered = controller.query.isNotEmpty;
      return SpeedyEmptyState(
        key: const Key('broker-empty-state'),
        icon: filtered ? Icons.search_off_outlined : Icons.handshake_outlined,
        title: filtered
            ? 'No matching brokers'
            : 'No ${_statusLabel(controller.status)} brokers',
        message: filtered
            ? 'Try a different broker name, contact, or mobile number.'
            : 'Add a Broker to begin maintaining the Broker Master.',
        actionLabel: filtered ? 'Clear search' : 'Add Broker',
        onAction: filtered
            ? () {
                _searchController.clear();
                ref.read(brokerListControllerProvider).setQuery('');
              }
            : () => _open('/brokers/new'),
      );
    }
    return Column(
      children: [
        const _MasterListHeader(),
        Expanded(
          child: KeyedSubtree(
            key: const Key('broker-list'),
            child: ListView.builder(
              key: const PageStorageKey('broker-list-scroll'),
              itemCount: controller.brokers.length,
              itemBuilder: (context, index) {
                final broker = controller.brokers[index];
                final details = broker.details;
                return SpeedyMasterRecordRow(
                  key: ValueKey('broker-row-${broker.id}'),
                  moreMenuKey: ValueKey('broker-more-${broker.id}'),
                  title: details.brokerName,
                  metadata:
                      [
                            details.contactPersonName,
                            details.mobileNumber,
                            details.city,
                          ]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .toList(),
                  wideColumns: [
                    SpeedyMasterRecordColumn(
                      value: details.contactPersonName,
                      width: 140,
                    ),
                    SpeedyMasterRecordColumn(
                      value: details.mobileNumber,
                      width: 116,
                    ),
                    SpeedyMasterRecordColumn(value: details.city, width: 116),
                  ],
                  isActive: broker.isActive,
                  onView: () => _open('/brokers/${broker.id}'),
                  onEdit: () => _open('/brokers/${broker.id}/edit'),
                  onToggleActive: () => _changeActiveState(broker),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  String _statusLabel(ActiveStatusFilter status) => switch (status) {
    ActiveStatusFilter.active => 'active',
    ActiveStatusFilter.inactive => 'inactive',
    ActiveStatusFilter.all => 'saved',
  };
}

class _MasterListHeader extends StatelessWidget {
  const _MasterListHeader();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          Expanded(
            child: Text(
              'BROKER',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          if (constraints.maxWidth >= 820) ...[
            const _HeaderCell(label: 'CONTACT', width: 140),
            const _HeaderCell(label: 'MOBILE', width: 116),
            const _HeaderCell(label: 'CITY', width: 116),
          ],
          const SizedBox(width: SpeedySpacing.md),
          Text(
            'STATUS / ACTIONS',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.label, required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: SpeedySpacing.md),
    child: SizedBox(
      width: width,
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    ),
  );
}
