import 'package:flutter/widgets.dart';

import 'app/preview/preview_bootstrap.dart';

void main() {
  ensurePreviewMayStart();
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpeedyBillPreview());
}
