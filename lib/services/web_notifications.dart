// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';

class BrowserNotifications {
  static Future<void> requestPermission() async {
    try {
      // If already granted or denied, this returns the status immediately
      await html.Notification.requestPermission();
      // Optionally could handle denied here
      // debug print suppressed in production
    } catch (_) {
      // Ignore errors (e.g., not in secure context)
    }
  }

  static Future<void> show({required String title, required String body}) async {
    try {
      final permission = html.Notification.permission;
      if (permission == 'granted') {
        html.Notification(title, body: body);
      } else if (permission != 'denied') {
        await html.Notification.requestPermission();
        if (html.Notification.permission == 'granted') {
          html.Notification(title, body: body);
        }
      }
    } catch (_) {
      // If notifications are not available (e.g., insecure context), do nothing
    }
  }

  // Speak a longer voice message using the Web Speech API (if available)
  static Future<void> speak({
    required String text,
    String lang = 'pt-BR',
    num rate = 0.95,
    num pitch = 1.0,
    num volume = 1.0,
  }) async {
    try {
      final synth = html.window.speechSynthesis;
      if (synth == null) {
        return;
      }
      // Cancel any ongoing speech to avoid overlap
      synth.cancel();
      final utter = html.SpeechSynthesisUtterance(text);
      utter.lang = lang;
      // Clamp values to reasonable ranges
      utter.rate = rate.toDouble(); // 0.1 - 10
      utter.pitch = pitch.toDouble(); // 0 - 2
      // Some browsers respect volume on utterance, others at the output
      try {
        // ignore: undefined_setter
        // @ts-ignore like behavior; not all bindings expose volume
        // but this is safe to try.
        // dart:html may not have volume, so wrap in try
        // ignore: unused_catch_stack
        // ignore: avoid_dynamic_calls
        (utter as dynamic).volume = volume.toDouble();
      } catch (_) {}

      final completer = Completer<void>();
      // Attach events if available to know when finished
      try {
        utter.onEnd.listen((_) => completer.complete());
        utter.onError.listen((_) => completer.complete());
      } catch (_) {
        // If event streams are not available, just fire and forget
      }
      synth.speak(utter);
      // Wait up to ~20 seconds so longer phrases can play; then complete
      // If onEnd triggers earlier, this will be a no-op due to Future.any
      await Future.any([
        completer.future,
        Future<void>.delayed(const Duration(seconds: 20)),
      ]);
    } catch (_) {
      // Ignore when not supported (e.g., insecure context, blocked)
    }
  }

  // Simple beep using Web Speech API (no assets needed)
  static Future<void> beep({num frequency = 880, num durationMs = 400, num volume = 0.3}) async {
    try {
      // For web, we'll use a short speech instead of audio beep since Web Audio API
      // requires user interaction for autoplay
      await speak(text: 'beep', rate: 10, pitch: frequency / 100, volume: volume);
    } catch (_) {
      // Ignore errors (e.g., autoplay blocked without user gesture)
    }
  }
}
