import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VisualNotificationService {
  static VisualNotificationService? _instance;
  static VisualNotificationService get instance {
    _instance ??= VisualNotificationService._();
    return _instance!;
  }

  VisualNotificationService._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void showNotification({
    required String title,
    required String message,
    VoidCallback? onDismiss,
    VoidCallback? onAction,
  }) {
    _showNotificationImmediately(title, message, onDismiss, onAction);
  }

  void _showNotificationImmediately(String title, String message, VoidCallback? onDismiss, VoidCallback? onAction) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        builder: (context) => _NotificationDialog(
          title: title,
          message: message,
          onDismiss: onDismiss,
          onAction: onAction,
        ),
      );
    }
  }

  void showNotificationWithAudio({
    required String title,
    required String message,
    required String audioText,
    VoidCallback? onDismiss,
    VoidCallback? onAction,
  }) {
    _showNotificationWithAudio(title, message, audioText, onDismiss, onAction);
  }

  void _showNotificationWithAudio(String title, String message, String audioText, VoidCallback? onDismiss, VoidCallback? onAction) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        builder: (context) => _NotificationDialogWithAudio(
          title: title,
          message: message,
          audioText: audioText,
          onDismiss: onDismiss,
          onAction: onAction,
        ),
      );
    }
  }

  void dismissNotification() {
    if (navigatorKey.currentState?.canPop() == true) {
      navigatorKey.currentState?.pop();
    }
  }
}

class _NotificationDialog extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;

  const _NotificationDialog({
    required this.title,
    required this.message,
    this.onDismiss,
    this.onAction,
  });

  @override
  State<_NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<_NotificationDialog> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 20,
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withValues(alpha: 0.8),
              theme.colorScheme.secondary.withValues(alpha: 0.6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.alarm,
                size: 60,
                color: theme.colorScheme.onPrimary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              widget.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            Text(
              widget.message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onAction?.call();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'OK, Entendi',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationDialogWithAudio extends StatefulWidget {
  final String title;
  final String message;
  final String audioText;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;

  const _NotificationDialogWithAudio({
    required this.title,
    required this.message,
    required this.audioText,
    this.onDismiss,
    this.onAction,
  });

  @override
  State<_NotificationDialogWithAudio> createState() => _NotificationDialogWithAudioState();
}

class _NotificationDialogWithAudioState extends State<_NotificationDialogWithAudio> {
  Timer? _audioTimer;
  FlutterTts? _tts;
  bool _isAudioActive = true;

  @override
  void initState() {
    super.initState();

    // Inicia o loop de áudio imediatamente - SEM auto-dismiss
    _startAudioLoop();
  }

  @override
  void dispose() {
    _stopAudioLoop();
    _tts?.stop();
    super.dispose();
  }

  void _startAudioLoop() {
    _tts = FlutterTts();
    _configureTts();

    // Toca o primeiro áudio imediatamente
    _playAudioOnce();

    // Timer para verificar e tocar repetidamente a cada 1 segundo
    _audioTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _tts != null) {
        debugPrint('[VisualNotificationService] Timer tick - restarting audio');
        _playAudioOnce();
      }
    });
  }

  void _configureTts() async {
    if (_tts == null) return;

    try {
      await _tts!.setLanguage('pt-BR');
      await _tts!.setSpeechRate(0.9);
      await _tts!.setPitch(1.0);
      await _tts!.setVolume(1.0);

      debugPrint('[VisualNotificationService] TTS configured successfully');
    } catch (e) {
      debugPrint('TTS Configuration Error: $e');
    }
  }

  void _playAudioOnce() async {
    if (_tts == null || !mounted) return;

    try {
      debugPrint('[VisualNotificationService] Playing audio: ${widget.audioText}');
      await _tts!.speak(widget.audioText);
      debugPrint('[VisualNotificationService] Audio playback initiated');
    } catch (e) {
      debugPrint('[VisualNotificationService] TTS Play Error: $e');
    }
  }

  void _stopAudioLoop() {
    debugPrint('[VisualNotificationService] Stopping audio loop');
    _audioTimer?.cancel();
    _audioTimer = null;
    _tts?.stop();
    debugPrint('[VisualNotificationService] Audio loop stopped');
  }

  void _handleUserInteraction() {
    setState(() {
      _isAudioActive = false;
    });
    _stopAudioLoop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 20,
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withValues(alpha: 0.8),
              theme.colorScheme.secondary.withValues(alpha: 0.6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.alarm,
                size: 60,
                color: theme.colorScheme.onPrimary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              widget.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // Indicador de áudio ativo
            if (_isAudioActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.volume_up,
                      size: 16,
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Áudio repetindo...',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            Text(
              widget.message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            Center(
              child: ElevatedButton(
                onPressed: () {
                  _handleUserInteraction();
                  Navigator.of(context).pop();
                  widget.onAction?.call();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'OK, Entendi',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
