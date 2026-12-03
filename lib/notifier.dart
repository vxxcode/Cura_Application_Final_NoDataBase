// Picks the real implementation on mobile/desktop and a harmless stub on web.
export 'notifier_stub.dart' if (dart.library.io) 'notifier_io.dart';
