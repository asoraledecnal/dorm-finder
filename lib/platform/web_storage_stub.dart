import 'package:flutter/foundation.dart';

/// Only the web version needs these. Android is always offline ready.
final ValueListenable<bool> offlineReady = ValueNotifier(true);

void askToKeepData() {}
