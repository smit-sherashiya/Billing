class AppMetadata {
  const AppMetadata._();

  static const version = String.fromEnvironment(
    'SPEEDYBILL_APP_VERSION',
    defaultValue: '1.0.0+1',
  );
}
