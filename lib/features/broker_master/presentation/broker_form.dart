import 'package:flutter/material.dart';

import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/broker.dart';

class BrokerFormController extends ChangeNotifier {
  BrokerFormController({BrokerDetails? initial}) {
    if (initial != null) _load(initial);
    for (final controller in _controllers) {
      controller.addListener(_markDirty);
    }
  }

  final brokerName = TextEditingController();
  final contactPersonName = TextEditingController();
  final mobileNumber = TextEditingController();
  final alternateMobileNumber = TextEditingController();
  final email = TextEditingController();
  final addressLine1 = TextEditingController();
  final addressLine2 = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pinCode = TextEditingController();
  final notes = TextEditingController();
  bool isDirty = false;

  List<TextEditingController> get _controllers => [
    brokerName,
    contactPersonName,
    mobileNumber,
    alternateMobileNumber,
    email,
    addressLine1,
    addressLine2,
    city,
    state,
    pinCode,
    notes,
  ];

  BrokerDetails get details => BrokerDetails(
    brokerName: brokerName.text,
    contactPersonName: contactPersonName.text,
    mobileNumber: mobileNumber.text,
    alternateMobileNumber: alternateMobileNumber.text,
    email: email.text,
    addressLine1: addressLine1.text,
    addressLine2: addressLine2.text,
    city: city.text,
    state: state.text,
    pinCode: pinCode.text,
    notes: notes.text,
  );

  void markSaved() {
    isDirty = false;
    notifyListeners();
  }

  void _markDirty() {
    isDirty = true;
    notifyListeners();
  }

  void _load(BrokerDetails value) {
    brokerName.text = value.brokerName;
    contactPersonName.text = value.contactPersonName ?? '';
    mobileNumber.text = value.mobileNumber ?? '';
    alternateMobileNumber.text = value.alternateMobileNumber ?? '';
    email.text = value.email ?? '';
    addressLine1.text = value.addressLine1 ?? '';
    addressLine2.text = value.addressLine2 ?? '';
    city.text = value.city ?? '';
    state.text = value.state ?? '';
    pinCode.text = value.pinCode ?? '';
    notes.text = value.notes ?? '';
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_markDirty);
      controller.dispose();
    }
    super.dispose();
  }
}

class BrokerForm extends StatelessWidget {
  const BrokerForm({required this.controller, required this.errors, super.key});

  final BrokerFormController controller;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SpeedySection(
          title: 'Identity and contact',
          subtitle:
              'Broker name is required. Mobile remains optional in the current product rules.',
          child: _FieldGrid(
            children: [
              _field(controller.brokerName, 'Broker name *', 'brokerName'),
              _field(
                controller.contactPersonName,
                'Contact person (optional)',
                'contactPersonName',
              ),
              _field(
                controller.mobileNumber,
                'Mobile number (optional)',
                'mobileNumber',
              ),
              _field(
                controller.alternateMobileNumber,
                'Alternate mobile (optional)',
                'alternateMobileNumber',
              ),
              _field(controller.email, 'Email (optional)', 'email'),
            ],
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        SpeedySection(
          title: 'Address',
          subtitle: 'Optional contact address.',
          child: _FieldGrid(
            children: [
              _field(controller.addressLine1, 'Address line 1', 'addressLine1'),
              _field(controller.addressLine2, 'Address line 2', 'addressLine2'),
              _field(controller.city, 'City', 'city'),
              _field(controller.state, 'State', 'state'),
              _field(controller.pinCode, 'PIN code', 'pinCode'),
            ],
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        SpeedySection(
          title: 'Notes',
          subtitle: 'Optional internal notes.',
          child: _field(
            controller.notes,
            'Notes (optional)',
            'notes',
            maxLines: 4,
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String key, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      decoration: InputDecoration(labelText: label, errorText: errors[key]),
    );
  }
}

class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth >= 680
          ? (constraints.maxWidth - SpeedySpacing.sm) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: SpeedySpacing.sm,
        runSpacing: SpeedySpacing.sm,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
