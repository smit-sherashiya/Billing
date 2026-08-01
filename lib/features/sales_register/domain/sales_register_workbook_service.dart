import 'dart:typed_data';

import 'sales_register_row.dart';

abstract interface class SalesRegisterWorkbookService {
  Uint8List generate(List<SalesRegisterRow> rows);
}
