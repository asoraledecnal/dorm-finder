import 'dart:typed_data';

import 'package:image/image.dart' as img;

const maxPhotoBytes = 20 * 1024 * 1024;
const maxPhotoPixels = 64 * 1000 * 1000;
const maxPhotoSide = 1600;

class PhotoException implements Exception {
  const PhotoException(this.message);

  final String message;
}

/// Returns a new, smaller JPEG with no hidden data, such as GPS location.
///
/// Never falls back to the original file. Throws [PhotoException] instead.
Uint8List cleanPhoto(Uint8List bytes) {
  const unsupported = PhotoException(
    'This photo could not be read. Choose a JPG or PNG photo.',
  );
  if (bytes.length > maxPhotoBytes) {
    throw const PhotoException('Choose a photo of 20 MB or less.');
  }

  final img.Image? decoded;
  try {
    final decoder = img.findDecoderForData(bytes);
    if (decoder is! img.JpegDecoder && decoder is! img.PngDecoder) {
      throw unsupported;
    }
    // Read the size first. A small file can hold a huge picture.
    final info = decoder!.startDecode(bytes);
    if (info == null) throw unsupported;
    if (info.width * info.height > maxPhotoPixels) {
      throw const PhotoException('Choose a photo of 64 megapixels or less.');
    }
    decoded = decoder.decode(bytes, frame: 0);
  } on PhotoException {
    rethrow;
  } catch (_) {
    throw unsupported;
  }
  if (decoded == null) throw unsupported;

  var photo = img.bakeOrientation(decoded);
  if (photo.width > maxPhotoSide || photo.height > maxPhotoSide) {
    photo = photo.width >= photo.height
        ? img.copyResize(
            photo,
            width: maxPhotoSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            photo,
            height: maxPhotoSide,
            interpolation: img.Interpolation.average,
          );
  }

  // Draw onto a new white image. Hidden data is not copied, and a
  // see-through PNG does not turn black.
  final clean = img.Image(width: photo.width, height: photo.height);
  img.fill(clean, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(clean, photo);
  clean
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return img.encodeJpg(clean, quality: 85);
}
