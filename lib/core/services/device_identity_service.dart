import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:win32_registry/win32_registry.dart';

abstract interface class DeviceIdentityService {
  Future<String> getDeviceIdentifier();
}

class WindowsDeviceIdentityService implements DeviceIdentityService {
  @override
  Future<String> getDeviceIdentifier() async {
    if (!Platform.isWindows) {
      throw UnsupportedError('Dreamt Billing supports Windows in Phase 1.');
    }

    final key = LOCAL_MACHINE.open(r'SOFTWARE\Microsoft\Cryptography');
    try {
      final machineGuid = key.getString('MachineGuid');
      if (machineGuid == null || machineGuid.trim().isEmpty) {
        throw StateError('Windows MachineGuid is unavailable.');
      }
      final normalized = machineGuid.trim().toLowerCase();
      return sha256
          .convert(utf8.encode('dreamt-billing:$normalized'))
          .toString();
    } finally {
      key.close();
    }
  }
}

class FixedDeviceIdentityService implements DeviceIdentityService {
  const FixedDeviceIdentityService(this.identifier);

  final String identifier;

  @override
  Future<String> getDeviceIdentifier() async => identifier;
}
