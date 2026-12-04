import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

import 'clothing_draft.dart';

const maxStoredPhotoBytes = 240 * 1024;
const _maxSourceBytes = 12 * 1024 * 1024;

Future<Uint8List?> pickClothingPhoto() async {
  try {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Photos de vêtements',
          extensions: ['jpg', 'jpeg', 'png', 'webp'],
          mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
        ),
      ],
    );
    if (file == null) return null;
    if (await file.length() > _maxSourceBytes) {
      throw const ClothingCreationFailure(
        'Choisis une photo de 12 Mo maximum.',
      );
    }
    final bytes = await file.readAsBytes();
    final jpeg = await compute(_resizeAndCompress, bytes);
    if (jpeg == null) {
      throw const ClothingCreationFailure(
        'Image illisible ou trop grande. Essaie une autre photo JPG, PNG ou WebP.',
      );
    }
    return jpeg;
  } on ClothingCreationFailure {
    rethrow;
  } on Exception {
    throw const ClothingCreationFailure('Impossible de lire cette photo.');
  }
}

Uint8List? _resizeAndCompress(Uint8List bytes) {
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (decoder == null || info == null || info.width * info.height > 40000000) {
    return null;
  }
  final decoded = decoder.decodeFrame(0);
  if (decoded == null) return null;
  var photo = img.bakeOrientation(decoded);
  if (photo.width > 960 || photo.height > 960) {
    photo = photo.width >= photo.height
        ? img.copyResize(photo, width: 960)
        : img.copyResize(photo, height: 960);
  }
  for (final quality in [82, 66, 48]) {
    final jpeg = img.encodeJpg(photo, quality: quality);
    if (jpeg.length <= maxStoredPhotoBytes) return jpeg;
  }
  final small = photo.width >= photo.height
      ? img.copyResize(photo, width: 640)
      : img.copyResize(photo, height: 640);
  final jpeg = img.encodeJpg(small, quality: 55);
  return jpeg.length <= maxStoredPhotoBytes ? jpeg : null;
}
