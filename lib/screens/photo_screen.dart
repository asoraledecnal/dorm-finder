import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import 'dialogs.dart';

class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key, required this.repository, required this.photo});

  final DormRepository repository;
  final DormPhoto photo;

  Future<void> _delete(BuildContext context) async {
    final yes = await confirm(
      context,
      title: 'Delete this photo?',
      text: 'You cannot undo this.',
      no: 'Keep',
      yes: 'Delete',
    );
    if (!yes) return;
    try {
      await repository.deletePhoto(photo.id);
      if (context.mounted) Navigator.of(context).pop();
    } catch (_) {
      if (context.mounted) showMessage(context, 'Could not delete. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo'),
        actions: [
          IconButton(
            key: const Key('delete_photo'),
            tooltip: 'Delete photo',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SizedBox.expand(
          child: InteractiveViewer(
            maxScale: 5,
            child: Image.memory(
              photo.jpeg,
              fit: BoxFit.contain,
              semanticLabel: 'Dorm photo',
            ),
          ),
        ),
      ),
    );
  }
}
