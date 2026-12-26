import 'dart:convert';
import 'dart:typed_data';

import 'package:dorm_finder/photos/clean_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

img.Image picture(int width, int height) => img.fill(
  img.Image(width: width, height: height),
  color: img.ColorRgb8(200, 40, 40),
);

void main() {
  test('NFR-7 removes GPS and all other hidden data', () {
    final original = picture(40, 30);
    original.exif.gpsIfd
      ..['GPSLatitudeRef'] = img.IfdValueAscii('N')
      ..['GPSLongitudeRef'] = img.IfdValueAscii('E');
    original.exif.imageIfd['Make'] = img.IfdValueAscii('SecretPhone');
    final bytes = img.encodeJpg(original);
    // Make sure the test photo really has the data.
    expect(img.decodeJpgExif(bytes)!.gpsIfd.isEmpty, isFalse);
    expect(latin1.decode(bytes), contains('SecretPhone'));

    final clean = cleanPhoto(bytes);
    expect(latin1.decode(clean), isNot(contains('SecretPhone')));
    expect(latin1.decode(clean), isNot(contains('Exif')));
    expect(img.decodeJpgExif(clean)?.isEmpty ?? true, isTrue);
  });

  test('turns a sideways photo the right way up', () {
    final original = picture(40, 20);
    original.exif.imageIfd.orientation = 6;
    final clean = img.decodeJpg(cleanPhoto(img.encodeJpg(original)))!;
    expect((clean.width, clean.height), (20, 40));
  });

  test('makes the longest side 1600 and keeps the shape', () {
    final wide = img.decodeJpg(cleanPhoto(img.encodeJpg(picture(3200, 1600))))!;
    expect((wide.width, wide.height), (1600, 800));
    final tall = img.decodeJpg(cleanPhoto(img.encodeJpg(picture(1000, 2000))))!;
    expect((tall.width, tall.height), (800, 1600));
    final small = img.decodeJpg(cleanPhoto(img.encodeJpg(picture(50, 40))))!;
    expect((small.width, small.height), (50, 40));
  });

  test('FR-7 a see-through PNG gets a white background', () {
    final png = img.encodePng(img.Image(width: 8, height: 8, numChannels: 4));
    final pixel = img.decodeJpg(cleanPhoto(png))!.getPixel(4, 4);
    expect(pixel.r, greaterThan(250));
  });

  test('refuses bad files (F-16)', () {
    for (final bytes in [
      Uint8List(0),
      ascii.encode('%PDF-1.7 not a photo'),
      Uint8List.sublistView(img.encodeJpg(picture(40, 30)), 0, 60),
      img.encodeGif(picture(4, 4)),
      Uint8List(maxPhotoBytes + 1),
    ]) {
      expect(() => cleanPhoto(bytes), throwsA(isA<PhotoException>()));
    }
  });
}
