class BrowserNotifications {
  static Future<void> requestPermission() async {
    // No-op on non-web platforms
  }

  static Future<void> show({required String title, required String body}) async {
    // No-op on non-web platforms
  }

  static Future<void> speak({
    required String text,
    String lang = 'pt-BR',
    num rate = 0.95,
    num pitch = 1.0,
    num volume = 1.0,
  }) async {
    // No-op on non-web platforms
  }

  static Future<void> beep({num frequency = 880, num durationMs = 400, num volume = 0.3}) async {
    // No-op on non-web platforms
  }
}
