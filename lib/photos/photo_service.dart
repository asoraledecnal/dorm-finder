import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../data/dorm_repository.dart';
import 'clean_photo.dart';

/// Opens the camera or the photo picker. Tests replace this.
class PhotoPicker {
  PhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get hasCamera => _isAndroid;

  Future<XFile?> pick({required bool camera}) => _picker.pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    requestFullMetadata: false,
  );

  /// The photo from a camera that was open when Android closed the app.
  Future<XFile?> lostPhoto() async {
    if (!_isAndroid) return null;
    return (await _picker.retrieveLostData()).files?.firstOrNull;
  }
}

class PhotoService {
  PhotoService(this._repository, this._picker);

  final DormRepository _repository;
  final PhotoPicker _picker;

  bool get hasCamera => _picker.hasCamera;

  /// Returns false if the user cancels.
  Future<bool> add(int dormId, {required bool camera}) async {
    if (camera) await _repository.setPendingPhotoDorm(dormId);
    try {
      final file = await _picker.pick(camera: camera);
      if (file == null) return false;
      await _save(dormId, file);
      return true;
    } finally {
      if (camera) await _repository.setPendingPhotoDorm(null);
    }
  }

  /// Returns true if a camera photo was recovered after a restart.
  Future<bool> recoverLostPhoto() async {
    final file = await _picker.lostPhoto();
    final dormId = await _repository.pendingPhotoDorm();
    if (dormId == null) return false;
    try {
      if (file == null) return false;
      await _save(dormId, file);
      return true;
    } finally {
      await _repository.setPendingPhotoDorm(null);
    }
  }

  Future<void> _save(int dormId, XFile file) async {
    // Check the size before the whole file is in memory.
    if (await file.length() > maxPhotoBytes) {
      throw const PhotoException('Choose a photo of 20 MB or less.');
    }
    final Uint8List jpeg = await compute(cleanPhoto, await file.readAsBytes());
    await _repository.addPhoto(dormId, jpeg);
  }
}
