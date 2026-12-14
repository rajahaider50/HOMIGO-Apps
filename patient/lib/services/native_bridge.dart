import 'package:flutter/services.dart';
class NativeBridge {
  static const _ch = MethodChannel('pk.homigocare/native');
  static Future<void> openDialer(String number) async {
    try { await _ch.invokeMethod('openDialer', {'number': number}); } catch (_) {}
  }
  static Future<void> shareText(String text) async {
    try { await _ch.invokeMethod('shareText', {'text': text}); } catch (_) {}
  }
  static Future<void> addToCalendar({required String title, required String description, required String location, required int startMs, required int endMs}) async {
    try {
      await _ch.invokeMethod('addToCalendar', {'title': title,'description': description,'location': location,'startMs': startMs,'endMs': endMs});
    } catch (_) {}
  }
}
