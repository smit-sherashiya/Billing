import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/business_profile.dart';

enum ProfileSection { identity, address, contactTax, banking, documentsTerms }

class BusinessProfileFormController {
  BusinessProfileFormController({BusinessProfileData? initial}) {
    if (initial != null) {
      load(initial);
    } else {
      final now = DateTime.now();
      final startYear = now.month >= 4 ? now.year : now.year - 1;
      defaultFinancialYear.text =
          '$startYear-${((startYear + 1) % 100).toString().padLeft(2, '0')}';
    }
  }

  final legalBusinessName = TextEditingController();
  final displayName = TextEditingController();
  final addressLine1 = TextEditingController();
  final addressLine2 = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final stateCode = TextEditingController();
  final pinCode = TextEditingController();
  final mobileNumber = TextEditingController();
  final email = TextEditingController();
  final gstin = TextEditingController();
  final pan = TextEditingController();
  final bankName = TextEditingController();
  final accountHolderName = TextEditingController();
  final accountNumber = TextEditingController();
  final ifscCode = TextEditingController();
  final branch = TextEditingController();
  final authorisedSignatoryName = TextEditingController();
  final invoiceTerms = TextEditingController();
  final defaultFinancialYear = TextEditingController();
  String? logoPath;
  String? logoAssetId;
  String? signatureImagePath;

  BusinessProfileData get data => BusinessProfileData(
    legalBusinessName: legalBusinessName.text,
    displayName: displayName.text,
    logoPath: logoPath,
    logoAssetId: logoAssetId,
    addressLine1: addressLine1.text,
    addressLine2: addressLine2.text,
    city: city.text,
    state: state.text,
    stateCode: stateCode.text,
    pinCode: pinCode.text,
    mobileNumber: mobileNumber.text,
    email: email.text,
    gstin: gstin.text,
    pan: pan.text,
    bankName: bankName.text,
    accountHolderName: accountHolderName.text,
    accountNumber: accountNumber.text,
    ifscCode: ifscCode.text,
    branch: branch.text,
    authorisedSignatoryName: authorisedSignatoryName.text,
    signatureImagePath: signatureImagePath,
    invoiceTerms: invoiceTerms.text,
    defaultFinancialYear: defaultFinancialYear.text,
  );

  void load(BusinessProfileData data) {
    legalBusinessName.text = data.legalBusinessName;
    displayName.text = data.displayName;
    logoPath = data.logoPath;
    logoAssetId = data.logoAssetId;
    addressLine1.text = data.addressLine1;
    addressLine2.text = data.addressLine2 ?? '';
    city.text = data.city;
    state.text = data.state;
    stateCode.text = data.stateCode;
    pinCode.text = data.pinCode;
    mobileNumber.text = data.mobileNumber;
    email.text = data.email ?? '';
    gstin.text = data.gstin;
    pan.text = data.pan;
    bankName.text = data.bankName;
    accountHolderName.text = data.accountHolderName;
    accountNumber.text = data.accountNumber;
    ifscCode.text = data.ifscCode;
    branch.text = data.branch;
    authorisedSignatoryName.text = data.authorisedSignatoryName;
    signatureImagePath = data.signatureImagePath;
    invoiceTerms.text = data.invoiceTerms;
    defaultFinancialYear.text = data.defaultFinancialYear;
  }

  void dispose() {
    for (final controller in [
      legalBusinessName,
      displayName,
      addressLine1,
      addressLine2,
      city,
      state,
      stateCode,
      pinCode,
      mobileNumber,
      email,
      gstin,
      pan,
      bankName,
      accountHolderName,
      accountNumber,
      ifscCode,
      branch,
      authorisedSignatoryName,
      invoiceTerms,
      defaultFinancialYear,
    ]) {
      controller.dispose();
    }
  }
}

class BusinessProfileSectionForm extends StatelessWidget {
  const BusinessProfileSectionForm({
    required this.controller,
    required this.section,
    required this.errors,
    required this.onPickLogo,
    required this.onPickSignature,
    this.logoPreviewBytes,
    this.onRemoveLogo,
    this.editable = true,
    this.onChanged,
    super.key,
  });

  final BusinessProfileFormController controller;
  final ProfileSection section;
  final Map<String, String> errors;
  final VoidCallback onPickLogo;
  final VoidCallback onPickSignature;
  final Uint8List? logoPreviewBytes;
  final VoidCallback? onRemoveLogo;
  final bool editable;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return switch (section) {
      ProfileSection.identity => _grid([
        _field(
          controller.legalBusinessName,
          'Legal business name',
          'legalBusinessName',
        ),
        _field(controller.displayName, 'Display name', 'displayName'),
      ]),
      ProfileSection.address => _grid([
        _field(controller.addressLine1, 'Address line 1', 'addressLine1'),
        _field(
          controller.addressLine2,
          'Address line 2 (optional)',
          'addressLine2',
        ),
        _field(controller.city, 'City', 'city'),
        _field(controller.state, 'State', 'state'),
      ]),
      ProfileSection.contactTax => _grid([
        _field(controller.stateCode, 'State code', 'stateCode'),
        _field(controller.pinCode, 'PIN code', 'pinCode'),
        _field(controller.mobileNumber, 'Mobile number', 'mobileNumber'),
        _field(controller.email, 'Email (optional)', 'email'),
        _field(controller.gstin, 'GSTIN', 'gstin'),
        _field(controller.pan, 'PAN', 'pan'),
      ]),
      ProfileSection.banking => _grid([
        _field(controller.bankName, 'Bank name', 'bankName'),
        _field(
          controller.accountHolderName,
          'Account holder name',
          'accountHolderName',
        ),
        _field(controller.accountNumber, 'Account number', 'accountNumber'),
        _field(controller.ifscCode, 'IFSC code', 'ifscCode'),
        _field(controller.branch, 'Branch', 'branch'),
        _field(
          controller.authorisedSignatoryName,
          'Authorised signatory',
          'authorisedSignatoryName',
        ),
      ]),
      ProfileSection.documentsTerms => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _CompanyLogoChoice(
                label: 'Business logo',
                path: controller.logoPath,
                hasManagedAsset: controller.logoAssetId != null,
                previewBytes: logoPreviewBytes,
                onPressed: editable ? onPickLogo : null,
                onRemove: editable ? onRemoveLogo : null,
              ),
              _FileChoice(
                label: 'Signature image',
                path: controller.signatureImagePath,
                icon: Icons.draw_outlined,
                onPressed: editable ? onPickSignature : null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _field(
            controller.invoiceTerms,
            'Invoice terms and conditions',
            'invoiceTerms',
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 320,
            child: _field(
              controller.defaultFinancialYear,
              'Default financial year',
              'defaultFinancialYear',
              hint: '2026-27',
            ),
          ),
        ],
      ),
    };
  }

  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 2 : 1;
        final width = columns == 2
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }

  Widget _field(
    TextEditingController textController,
    String label,
    String errorKey, {
    int maxLines = 1,
    String? hint,
  }) {
    if (!editable) {
      return Semantics(
        readOnly: true,
        label: '$label: ${textController.text}',
        child: Container(
          key: ValueKey('business-profile-view-$errorKey'),
          constraints: BoxConstraints(minHeight: maxLines > 1 ? 112 : 56),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                textController.text.trim().isEmpty
                    ? '\u2014'
                    : textController.text,
                maxLines: maxLines,
                style: const TextStyle(
                  color: Color(0xFF1D2939),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return TextField(
      controller: textController,
      onChanged: (_) => onChanged?.call(),
      maxLines: maxLines,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errors[errorKey],
      ),
    );
  }
}

class _CompanyLogoChoice extends StatelessWidget {
  const _CompanyLogoChoice({
    required this.label,
    required this.path,
    required this.hasManagedAsset,
    required this.previewBytes,
    required this.onPressed,
    required this.onRemove,
  });

  final String label;
  final String? path;
  final bool hasManagedAsset;
  final Uint8List? previewBytes;
  final VoidCallback? onPressed;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final hasLogo = hasManagedAsset || path != null;
    return Container(
      key: const Key('company-logo-editor'),
      width: 420,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCCD3E1)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          Container(
            key: const Key('company-logo-preview'),
            height: 92,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: previewBytes == null
                ? const Icon(Icons.business_outlined, size: 38)
                : Image.memory(previewBytes!, fit: BoxFit.contain),
          ),
          const SizedBox(height: 10),
          Text(
            hasLogo
                ? (path == null ? 'Managed company logo' : _fileName(path!))
                : 'No logo selected',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.upload_outlined),
                label: Text(hasLogo ? 'Change Logo' : 'Upload Logo'),
              ),
              if (previewBytes != null)
                OutlinedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Company Logo Preview'),
                      content: SizedBox(
                        width: 420,
                        height: 300,
                        child: Image.memory(previewBytes!, fit: BoxFit.contain),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Preview Logo'),
                ),
              if (hasLogo)
                TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove Logo'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _fileName(String value) => value.split(RegExp(r'[/\\]')).last;
}

class _FileChoice extends StatelessWidget {
  const _FileChoice({
    required this.label,
    required this.path,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String? path;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCCD3E1)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(
                  path == null ? 'No file selected' : _fileName(path!),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(onPressed: onPressed, child: const Text('Choose')),
        ],
      ),
    );
  }

  String _fileName(String path) => path.split(RegExp(r'[/\\]')).last;
}

class BusinessDocumentHeaderPreview extends StatelessWidget {
  const BusinessDocumentHeaderPreview({
    required this.data,
    required this.showLogo,
    super.key,
    this.logoBytes,
    this.label,
  });

  final BusinessProfileData data;
  final bool showLogo;
  final Uint8List? logoBytes;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final address = [
      data.addressLine1,
      data.addressLine2,
      data.city,
      data.state,
      data.pinCode,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');
    final identity = Column(
      crossAxisAlignment: showLogo
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          data.displayName.isEmpty ? data.legalBusinessName : data.displayName,
          textAlign: showLogo ? TextAlign.start : TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: SpeedyTypography.bold),
        ),
        const SizedBox(height: SpeedySpacing.xxs),
        Text(
          address,
          textAlign: showLogo ? TextAlign.start : TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: SpeedySpacing.xxs),
        Text(
          'GSTIN ${data.gstin}  |  PAN ${data.pan}',
          textAlign: showLogo ? TextAlign.start : TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: SpeedyTypography.semiBold,
          ),
        ),
      ],
    );
    return Semantics(
      label: showLogo ? 'Document header with logo' : 'No-logo document header',
      child: SurfacePanel(
        padding: const EdgeInsets.all(SpeedySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label ?? (showLogo ? 'Current logo layout' : 'No-logo layout'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: SpeedySpacing.sm),
            Container(
              constraints: const BoxConstraints(minHeight: 118),
              padding: const EdgeInsets.all(SpeedySpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(SpeedyRadii.control),
              ),
              child: showLogo
                  ? Row(
                      children: [
                        SizedBox(
                          width: 112,
                          height: 72,
                          child: logoBytes == null
                              ? Container(
                                  key: const Key('document-logo-placeholder'),
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerLow,
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      SpeedyRadii.control,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'LOGO',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelMedium,
                                        ),
                                        const SizedBox(
                                          height: SpeedySpacing.xxs,
                                        ),
                                        Text(
                                          'No logo selected',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Image.memory(logoBytes!, fit: BoxFit.contain),
                        ),
                        const SizedBox(width: SpeedySpacing.md),
                        Expanded(child: identity),
                      ],
                    )
                  : Center(child: identity),
            ),
          ],
        ),
      ),
    );
  }
}
