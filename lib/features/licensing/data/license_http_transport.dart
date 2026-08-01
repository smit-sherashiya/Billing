import 'dart:async';
import 'dart:convert';
import 'dart:io';

class LicenseHttpResponse {
  const LicenseHttpResponse({
    required this.statusCode,
    required this.body,
    required this.contentType,
    this.requestId,
  });

  final int statusCode;
  final String body;
  final String? contentType;
  final String? requestId;
}

abstract interface class LicenseHttpTransport {
  Future<LicenseHttpResponse> post(
    Uri uri,
    Map<String, Object?> body, {
    required Duration timeout,
  });
}

class LicenseNetworkException implements Exception {
  const LicenseNetworkException();
}

class DartIoLicenseHttpTransport implements LicenseHttpTransport {
  const DartIoLicenseHttpTransport({this.maximumResponseBytes = 64 * 1024});

  final int maximumResponseBytes;

  @override
  Future<LicenseHttpResponse> post(
    Uri uri,
    Map<String, Object?> body, {
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.write(jsonEncode(body));
      final response = await request.close().timeout(timeout);
      final bytes = <int>[];
      await for (final chunk in response.timeout(timeout)) {
        bytes.addAll(chunk);
        if (bytes.length > maximumResponseBytes) {
          throw const FormatException('Licence response is too large.');
        }
      }
      return LicenseHttpResponse(
        statusCode: response.statusCode,
        body: utf8.decode(bytes, allowMalformed: false),
        contentType: response.headers.contentType?.mimeType,
        requestId: response.headers.value('x-request-id'),
      );
    } on TimeoutException {
      throw const LicenseNetworkException();
    } on SocketException {
      throw const LicenseNetworkException();
    } on HandshakeException {
      throw const LicenseNetworkException();
    } on HttpException {
      throw const LicenseNetworkException();
    } finally {
      client.close(force: true);
    }
  }
}
