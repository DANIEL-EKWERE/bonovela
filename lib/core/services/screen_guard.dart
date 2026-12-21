import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../widgets/ui_kit.dart';

/// Anti-plagiarism protection for the reader. Android: screenshots and screen
/// recordings of the protected screen come out black. iOS (which can't block
/// screenshots): the chapter is hidden while the screen is recorded or
/// mirrored, and the reader is warned when they take a screenshot.
class ScreenGuard {
  static const _channel = MethodChannel('bonovela/screen_guard');
  static final RxBool captured = false.obs;
  static int _users = 0;

  static Future<void> protect() async {
    _users++;
    _channel.setMethodCallHandler(_onEvent);
    try {
      await _channel.invokeMethod('protect');
      captured.value = await _channel.invokeMethod<bool>('isCaptured') ?? false;
    } catch (_) {
      // Not available (tests, web, desktop): nothing to protect.
    }
  }

  static Future<void> release() async {
    if (_users > 0) _users--;
    if (_users > 0) return;
    captured.value = false;
    try {
      await _channel.invokeMethod('release');
    } catch (_) {}
  }

  static Future<void> _onEvent(MethodCall call) async {
    if (_users == 0) return;
    switch (call.method) {
      case 'captureChanged':
        captured.value = call.arguments == true;
      case 'screenshot':
        toast(
          'Screenshots of chapters are not allowed',
          'Stories on Bonovela are protected. Please respect the author\'s work.',
        );
    }
  }
}
