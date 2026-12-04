import 'dart:typed_data';

import 'package:flutter/widgets.dart';

typedef ClothingImageLoader = Future<Uint8List> Function(String imageId);

class ClothingPhotoScope extends InheritedWidget {
  const ClothingPhotoScope({
    super.key,
    required this.loadImage,
    required super.child,
  });

  final ClothingImageLoader loadImage;

  static ClothingImageLoader? maybeLoaderOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ClothingPhotoScope>()
      ?.loadImage;

  @override
  bool updateShouldNotify(ClothingPhotoScope oldWidget) =>
      oldWidget.loadImage != loadImage;
}
