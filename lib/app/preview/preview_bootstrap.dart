import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preview_app.dart';
import 'preview_providers.dart';

void ensurePreviewMayStart({bool releaseMode = kReleaseMode}) {
  if (releaseMode) {
    throw UnsupportedError(
      'SpeedyBill UI Preview is debug-only and cannot start in release mode.',
    );
  }
}

class SpeedyBillPreview extends StatefulWidget {
  const SpeedyBillPreview({super.key, this.initialLocation = '/preview'});

  final String initialLocation;

  @override
  State<SpeedyBillPreview> createState() => _SpeedyBillPreviewState();
}

class _SpeedyBillPreviewState extends State<SpeedyBillPreview> {
  late final PreviewDependencies _dependencies = PreviewDependencies.create();

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: _dependencies.overrides,
      child: PreviewApp(initialLocation: widget.initialLocation),
    );
  }
}
