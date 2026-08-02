import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/features/sales_register/data/local_sales_register_file_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_file_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = LocalSalesRegisterFileService();

  test(
    'existing export remains untouched when overwrite is not approved',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'dreamt-sales-register-file-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final target = File(
        '${directory.path}${Platform.pathSeparator}register.xlsx',
      );
      await target.writeAsString('original');

      await expectLater(
        service.save(
          target.path,
          Uint8List.fromList([1, 2, 3]),
          overwrite: false,
        ),
        throwsA(isA<SalesRegisterFileAlreadyExistsException>()),
      );

      expect(await target.readAsString(), 'original');
    },
  );

  test('approved overwrite replaces only the selected export safely', () async {
    final directory = await Directory.systemTemp.createTemp(
      'dreamt-sales-register-overwrite-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final target = File(
      '${directory.path}${Platform.pathSeparator}register.xlsx',
    );
    await target.writeAsString('original');
    final replacement = Uint8List.fromList([80, 75, 3, 4]);

    await service.save(target.path, replacement, overwrite: true);

    expect(await target.readAsBytes(), replacement);
    expect(
      directory.listSync().where(
        (entry) => entry.path.contains('speedybill-backup'),
      ),
      isEmpty,
    );
  });
}
