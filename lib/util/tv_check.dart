// True when running as the web app on a smart TV (LG webOS and similar),
// where opening some outside sites can crash the TV's browser.
export 'tv_check_stub.dart' if (dart.library.js_interop) 'tv_check_web.dart';
