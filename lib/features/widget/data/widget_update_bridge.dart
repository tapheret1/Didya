import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../core/l10n/app_strings.dart';


/// Bridge to update Android Home Screen Widget from Flutter
/// Uses MethodChannel to communicate with native Kotlin code
class WidgetUpdateBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.peganyx.didya/widget',
  );

  /// Save widget payload to SharedPreferences and trigger update
  ///
  /// [payload] should be a Map that will be JSON encoded:
  /// - state: 'feedback' | 'urgent' | 'active' | 'idle'
  /// - title: Task title or "Hết Task Rồi"
  /// - subtitle: Optional subtitle like "từ Vy"
  /// - deadline: ISO8601 string
  /// - accent: Hex color string
  /// - proofThumb: Optional proof thumbnail URL
  static Future<bool> savePayload(Map<String, dynamic> payload) async {
    try {
      final jsonString = jsonEncode(payload);
      final result = await _channel.invokeMethod<bool>('savePayload', {
        'payload': jsonString,
      });
      return result ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('WidgetUpdateBridge.savePayload error: $e');
      return false;
    }
  }

  /// Request widget update without changing payload
  static Future<bool> requestUpdate() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestUpdate');
      return result ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('WidgetUpdateBridge.requestUpdate error: $e');
      return false;
    }
  }

  /// Convenience method: compute payload and update widget
  static Future<bool> updateWidget({
    required String state,
    String? title,
    String? subtitle,
    DateTime? deadline,
    String? accent,
    String? proofThumb,
  }) async {
    final payload = <String, dynamic>{
      'state': state,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (deadline != null) 'deadline': deadline.toIso8601String(),
      if (accent != null) 'accent': accent,
      if (proofThumb != null) 'proofThumb': proofThumb,
    };
    return savePayload(payload);
  }

  /// Set widget to idle state (no tasks)
  static Future<bool> setIdle() async {
    return updateWidget(
      state: 'idle',
      title: SG.allTasksDone,
      subtitle: SG.youAreAwesome,
    );
  }
}
