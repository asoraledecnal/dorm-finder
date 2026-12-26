import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('dormFinderWhenOffline')
external void _whenOffline(JSFunction callback);

@JS('dormFinderKeepData')
external void _keepData();

/// True after the browser has saved every app file (see web/offline.js).
final ValueListenable<bool> offlineReady = _listen();

ValueNotifier<bool> _listen() {
  final ready = ValueNotifier(false);
  _whenOffline((() => ready.value = true).toJS);
  return ready;
}

/// Asks the browser not to clear the data on its own. It may refuse.
void askToKeepData() => _keepData();
