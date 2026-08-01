import 'package:flutter/material.dart';

import '../domain/party.dart';

class PartyFormController extends ChangeNotifier {
  PartyFormController({PartyDetails? initial}) {
    if (initial != null) {
      _load(initial);
    }
    for (final controller in _textControllers) {
      controller.addListener(_markDirty);
    }
  }

  final partyName = TextEditingController();
  final contactPersonName = TextEditingController();
  final mobileNumber = TextEditingController();
  final alternateMobileNumber = TextEditingController();
  final email = TextEditingController();
  final billingAddressLine1 = TextEditingController();
  final billingAddressLine2 = TextEditingController();
  final billingCity = TextEditingController();
  final billingState = TextEditingController();
  final billingStateCode = TextEditingController();
  final billingPinCode = TextEditingController();
  final shippingAddressLine1 = TextEditingController();
  final shippingAddressLine2 = TextEditingController();
  final shippingCity = TextEditingController();
  final shippingState = TextEditingController();
  final shippingStateCode = TextEditingController();
  final shippingPinCode = TextEditingController();
  final gstin = TextEditingController();
  final pan = TextEditingController();
  final notes = TextEditingController();

  bool shippingSameAsBilling = true;
  bool gstRegistered = false;
  bool isDirty = false;

  List<TextEditingController> get _textControllers => [
    partyName,
    contactPersonName,
    mobileNumber,
    alternateMobileNumber,
    email,
    billingAddressLine1,
    billingAddressLine2,
    billingCity,
    billingState,
    billingStateCode,
    billingPinCode,
    shippingAddressLine1,
    shippingAddressLine2,
    shippingCity,
    shippingState,
    shippingStateCode,
    shippingPinCode,
    gstin,
    pan,
    notes,
  ];

  PartyDetails get details => PartyDetails(
    partyName: partyName.text,
    contactPersonName: contactPersonName.text,
    mobileNumber: mobileNumber.text,
    alternateMobileNumber: alternateMobileNumber.text,
    email: email.text,
    billingAddressLine1: billingAddressLine1.text,
    billingAddressLine2: billingAddressLine2.text,
    billingCity: billingCity.text,
    billingState: billingState.text,
    billingStateCode: billingStateCode.text,
    billingPinCode: billingPinCode.text,
    shippingSameAsBilling: shippingSameAsBilling,
    shippingAddressLine1: shippingAddressLine1.text,
    shippingAddressLine2: shippingAddressLine2.text,
    shippingCity: shippingCity.text,
    shippingState: shippingState.text,
    shippingStateCode: shippingStateCode.text,
    shippingPinCode: shippingPinCode.text,
    gstRegistered: gstRegistered,
    gstin: gstin.text,
    pan: pan.text,
    notes: notes.text,
  );

  void setShippingSameAsBilling(bool value) {
    if (shippingSameAsBilling == value) return;
    shippingSameAsBilling = value;
    _markDirty();
  }

  void setGstRegistered(bool value) {
    if (gstRegistered == value) return;
    gstRegistered = value;
    _markDirty();
  }

  void markSaved() {
    isDirty = false;
    notifyListeners();
  }

  void _markDirty() {
    isDirty = true;
    notifyListeners();
  }

  void _load(PartyDetails value) {
    partyName.text = value.partyName;
    contactPersonName.text = value.contactPersonName ?? '';
    mobileNumber.text = value.mobileNumber ?? '';
    alternateMobileNumber.text = value.alternateMobileNumber ?? '';
    email.text = value.email ?? '';
    billingAddressLine1.text = value.billingAddressLine1 ?? '';
    billingAddressLine2.text = value.billingAddressLine2 ?? '';
    billingCity.text = value.billingCity ?? '';
    billingState.text = value.billingState ?? '';
    billingStateCode.text = value.billingStateCode ?? '';
    billingPinCode.text = value.billingPinCode ?? '';
    shippingSameAsBilling = value.shippingSameAsBilling;
    shippingAddressLine1.text = value.shippingAddressLine1 ?? '';
    shippingAddressLine2.text = value.shippingAddressLine2 ?? '';
    shippingCity.text = value.shippingCity ?? '';
    shippingState.text = value.shippingState ?? '';
    shippingStateCode.text = value.shippingStateCode ?? '';
    shippingPinCode.text = value.shippingPinCode ?? '';
    gstRegistered = value.gstRegistered;
    gstin.text = value.gstin ?? '';
    pan.text = value.pan ?? '';
    notes.text = value.notes ?? '';
  }

  @override
  void dispose() {
    for (final controller in _textControllers) {
      controller.removeListener(_markDirty);
      controller.dispose();
    }
    super.dispose();
  }
}

class PartyForm extends StatelessWidget {
  const PartyForm({required this.controller, required this.errors, super.key});

  final PartyFormController controller;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Section(
            title: 'Identity and contact',
            children: [
              _field(controller.partyName, 'Party/legal name', 'partyName'),
              _field(
                controller.contactPersonName,
                'Contact-person name',
                'contactPersonName',
              ),
              _field(controller.mobileNumber, 'Mobile number', 'mobileNumber'),
              _field(
                controller.alternateMobileNumber,
                'Alternate mobile number',
                'alternateMobileNumber',
              ),
              _field(controller.email, 'Email', 'email'),
            ],
          ),
          _Section(
            title: 'Billing address',
            children: [
              _field(
                controller.billingAddressLine1,
                'Billing address line 1',
                'billingAddressLine1',
              ),
              _field(
                controller.billingAddressLine2,
                'Billing address line 2',
                'billingAddressLine2',
              ),
              _field(controller.billingCity, 'City', 'billingCity'),
              _field(controller.billingState, 'State', 'billingState'),
              _field(
                controller.billingStateCode,
                'State code',
                'billingStateCode',
              ),
              _field(controller.billingPinCode, 'PIN code', 'billingPinCode'),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Shipping address same as billing'),
            value: controller.shippingSameAsBilling,
            onChanged: controller.setShippingSameAsBilling,
          ),
          if (!controller.shippingSameAsBilling)
            _Section(
              title: 'Shipping address',
              children: [
                _field(
                  controller.shippingAddressLine1,
                  'Shipping address line 1',
                  'shippingAddressLine1',
                ),
                _field(
                  controller.shippingAddressLine2,
                  'Shipping address line 2',
                  'shippingAddressLine2',
                ),
                _field(controller.shippingCity, 'City', 'shippingCity'),
                _field(controller.shippingState, 'State', 'shippingState'),
                _field(
                  controller.shippingStateCode,
                  'State code',
                  'shippingStateCode',
                ),
                _field(
                  controller.shippingPinCode,
                  'PIN code',
                  'shippingPinCode',
                ),
              ],
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('GST-registered party'),
            value: controller.gstRegistered,
            onChanged: controller.setGstRegistered,
          ),
          _Section(
            title: 'Tax and notes',
            children: [
              _field(controller.gstin, 'GSTIN', 'gstin'),
              _field(controller.pan, 'PAN', 'pan'),
              _field(controller.notes, 'Notes', 'notes', maxLines: 4),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController textController,
    String label,
    String key, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: textController,
      maxLines: maxLines,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      decoration: InputDecoration(labelText: label, errorText: errors[key]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 760
                  ? (constraints.maxWidth - 14) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final child in children)
                    SizedBox(width: width, child: child),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
