// Catch photos and log backup. Real files on Android / desktop; on the web
// there is no file storage, so photos and backup are turned off.
export 'photo_store_web.dart' if (dart.library.io) 'photo_store_io.dart';
