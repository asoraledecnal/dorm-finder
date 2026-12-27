import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dialogs.dart';

/// Opens a web page, map or phone app outside Dorm Finder.
Future<void> openLink(BuildContext context, String link) async {
  var opened = false;
  try {
    final uri = Uri.parse(link);
    if (const {'https', 'http', 'tel'}.contains(uri.scheme)) {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (_) {
    // Reported below.
  }
  if (!opened && context.mounted) {
    showMessage(context, 'Could not open this on your device.');
  }
}
