import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/managed_file_storage_service.dart';
import '../../managed_assets/domain/managed_asset.dart';
import '../domain/business_profile.dart';
import '../domain/profile_validation.dart';
import 'profile_form.dart';

class BusinessProfileSetupScreen extends ConsumerStatefulWidget {
  const BusinessProfileSetupScreen({super.key});

  @override
  ConsumerState<BusinessProfileSetupScreen> createState() =>
      _BusinessProfileSetupScreenState();
}

class _BusinessProfileSetupScreenState
    extends ConsumerState<BusinessProfileSetupScreen> {
  late final BusinessProfileFormController _controller;
  int _step = 0;
  bool _loadingDraft = true;
  Map<String, String> _errors = {};
  String? _notice;

  static const _titles = [
    'Business identity',
    'Business address',
    'Contact and tax',
    'Banking',
    'Branding and defaults',
    'Final review',
  ];

  @override
  void initState() {
    super.initState();
    _controller = BusinessProfileFormController();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final draft = await ref.read(businessProfileRepositoryProvider).getDraft();
    if (draft != null) {
      _controller.load(draft.data);
    }
    if (mounted) {
      setState(() => _loadingDraft = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ManagedImageKind kind) async {
    const typeGroup = XTypeGroup(
      label: 'Images',
      extensions: ['png', 'jpg', 'jpeg'],
    );
    final selected = await openFile(acceptedTypeGroups: [typeGroup]);
    if (selected == null) {
      return;
    }
    try {
      String? managedPath;
      String? managedAssetId;
      if (kind == ManagedImageKind.logo) {
        final asset = await ref
            .read(managedAssetRepositoryProvider)
            .importImageFile(selected.path, ManagedAssetType.clientCompanyLogo);
        managedAssetId = asset.id;
      } else {
        managedPath = await ref
            .read(managedFileStorageServiceProvider)
            .importImage(selected.path, kind);
      }
      if (mounted) {
        setState(() {
          if (kind == ManagedImageKind.logo) {
            _controller.logoPath = null;
            _controller.logoAssetId = managedAssetId;
          } else {
            _controller.signatureImagePath = managedPath;
          }
          _notice = 'Image copied into the local application data folder.';
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _notice = error.toString());
      }
    }
  }

  void _next() {
    final allErrors = ProfileValidation.validate(_controller.data);
    final relevant = _errorsForStep(_step, allErrors);
    if (relevant.isNotEmpty) {
      setState(() => _errors = relevant);
      return;
    }
    setState(() {
      _errors = {};
      _step = (_step + 1).clamp(0, _titles.length - 1);
    });
  }

  Future<void> _saveDraft() async {
    try {
      await ref.read(appCoordinatorProvider).saveProfileDraft(_controller.data);
      if (mounted) {
        setState(() => _notice = 'Draft saved locally.');
      }
    } on Object {
      if (mounted) {
        setState(() => _notice = 'The draft could not be saved.');
      }
    }
  }

  Future<void> _complete() async {
    final errors = ProfileValidation.validate(_controller.data);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _step = _firstStepWithError(errors);
        _notice = 'Review the highlighted fields before completing setup.';
      });
      return;
    }
    try {
      await ref.read(appCoordinatorProvider).completeProfile(_controller.data);
    } on Object {
      if (mounted) {
        setState(() => _notice = 'The profile could not be completed safely.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = ref.watch(appCoordinatorProvider);
    if (_loadingDraft) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpeedyBill · Business Profile Setup'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: coordinator.busy ? null : _saveDraft,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Draft'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProgressHeader(currentStep: _step, titles: _titles),
                const SizedBox(height: 18),
                Expanded(
                  child: Card(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _titles[_step],
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _subtitleForStep(_step),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 24),
                          if (_step < ProfileSection.values.length)
                            BusinessProfileSectionForm(
                              controller: _controller,
                              section: ProfileSection.values[_step],
                              errors: _errors,
                              onPickLogo: () =>
                                  _pickImage(ManagedImageKind.logo),
                              onPickSignature: () =>
                                  _pickImage(ManagedImageKind.signature),
                            )
                          else
                            _ProfileReview(data: _controller.data.normalized()),
                          if (_notice != null) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(_notice!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _step == 0 || coordinator.busy
                          ? null
                          : () => setState(() {
                              _step--;
                              _errors = {};
                            }),
                      child: const Text('Previous'),
                    ),
                    const Spacer(),
                    if (_step < ProfileSection.values.length)
                      FilledButton.icon(
                        onPressed: coordinator.busy ? null : _next,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                      )
                    else
                      FilledButton.icon(
                        onPressed: coordinator.busy ? null : _complete,
                        icon: coordinator.busy
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: const Text('Complete Setup'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, String> _errorsForStep(int step, Map<String, String> allErrors) {
    final keys = switch (step) {
      0 => {'legalBusinessName', 'displayName'},
      1 => {'addressLine1', 'city', 'state'},
      2 => {'stateCode', 'pinCode', 'mobileNumber', 'email', 'gstin', 'pan'},
      3 => {
        'bankName',
        'accountHolderName',
        'accountNumber',
        'ifscCode',
        'branch',
        'authorisedSignatoryName',
      },
      4 => {'invoiceTerms', 'defaultFinancialYear'},
      _ => allErrors.keys.toSet(),
    };
    return Map.fromEntries(
      allErrors.entries.where((entry) => keys.contains(entry.key)),
    );
  }

  int _firstStepWithError(Map<String, String> errors) {
    for (var index = 0; index < ProfileSection.values.length; index++) {
      if (_errorsForStep(index, errors).isNotEmpty) {
        return index;
      }
    }
    return 0;
  }

  String _subtitleForStep(int step) {
    return switch (step) {
      0 => 'Enter the legal and trading identity used on future documents.',
      1 => 'Enter the business address printed on future documents.',
      2 => 'Tax identifiers are validated locally and never uploaded.',
      3 => 'Bank values stay in the local Windows application data folder.',
      4 =>
        'Images are copied into managed local storage; PNG or JPEG, up to 5 MB.',
      _ =>
        'Confirm the details below. Sensitive values are masked in this review.',
    };
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.currentStep, required this.titles});

  final int currentStep;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < titles.length; index++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: index <= currentStep ? 1 : 0,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 7),
                Text(
                  '${index + 1}. ${titles[index]}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: index == currentStep
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (index < titles.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

class _ProfileReview extends StatelessWidget {
  const _ProfileReview({required this.data});

  final BusinessProfileData data;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Legal business name', data.legalBusinessName),
      ('Display name', data.displayName),
      (
        'Address',
        [
          data.addressLine1,
          data.addressLine2,
          data.city,
          data.state,
          data.pinCode,
        ].whereType<String>().where((value) => value.isNotEmpty).join(', '),
      ),
      ('Mobile', data.mobileNumber),
      ('Email', data.email ?? '—'),
      ('GSTIN', _mask(data.gstin, visibleEnd: 4)),
      ('PAN', _mask(data.pan, visibleEnd: 4)),
      ('Bank', data.bankName),
      ('Account holder', data.accountHolderName),
      ('Account number', _mask(data.accountNumber, visibleEnd: 4)),
      ('IFSC', data.ifscCode),
      ('Branch', data.branch),
      ('Signatory', data.authorisedSignatoryName),
      ('Financial year', data.defaultFinancialYear),
      ('Terms', data.invoiceTerms),
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 190,
                  child: Text(
                    row.$1,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    row.$2.isEmpty ? '—' : row.$2,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _mask(String value, {required int visibleEnd}) {
    if (value.length <= visibleEnd) {
      return '••••';
    }
    return '${'•' * (value.length - visibleEnd)}'
        '${value.substring(value.length - visibleEnd)}';
  }
}
