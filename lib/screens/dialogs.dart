import 'package:material_ui/material_ui.dart';

/// Shows a yes or no question. Closing it means no.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String no,
  required String yes,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(no),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return answer ?? false;
}

Future<bool> confirmLeave(BuildContext context) => confirm(
  context,
  title: 'Leave without saving?',
  text: 'Your changes will be lost.',
  no: 'Stay',
  yes: 'Leave',
);

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
