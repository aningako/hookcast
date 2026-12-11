import 'dart:js_interop';
import 'dart:js_interop_unsafe';

bool get isSmartTv {
  try {
    final nav = globalContext['navigator'] as JSObject?;
    final ua = (nav?['userAgent'] as JSString?)?.toDart.toLowerCase() ?? '';
    return ua.contains('web0s') ||
        ua.contains('webos') ||
        ua.contains('smarttv') ||
        ua.contains('smart-tv') ||
        ua.contains('tizen');
  } catch (_) {
    return false;
  }
}
