class AppConfig {
  static const String appName = 'MediBook';
  static const String currencySymbol = '\u20B9';
  static const String imgbbApiKey = '2cf69a2fa925b2d4361ac2c6a692c5dc';
  static const int bookingDaysAhead = 14;

  static bool get imgbbConfigured => !imgbbApiKey.contains('2cf69a2fa925b2d4361ac2c6a692c5dc');
}
