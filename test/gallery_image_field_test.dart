import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fooddelivery/core/widgets/gallery_image_field.dart';
import 'package:image_picker/image_picker.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _FakePicker extends ImagePicker {
  final Uint8List? bytes;

  _FakePicker(this.bytes);

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    expect(source, ImageSource.gallery);
    return bytes == null ? null : XFile.fromData(bytes!);
  }
}

void main() {
  Future<String Function()> pump(WidgetTester tester, Uint8List? bytes) async {
    var value = '';
    await tester.pumpWidget(
      MaterialApp(
        // The default sparkle splash needs a compiled shader asset.
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => GalleryImageField(
              label: 'photo',
              maxBytes: 1024,
              value: value,
              picker: _FakePicker(bytes),
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Choose photo from gallery'));
    await tester.pumpAndSettle();
    return () => value;
  }

  test('AppImage.provider supports picked photos and old URLs', () {
    final picked = AppImage.provider(AppImage.encode(_png));
    expect((picked! as MemoryImage).bytes, _png);
    expect(AppImage.provider('https://a.com/b.jpg'), isA<NetworkImage>());
    expect(AppImage.provider(''), isNull);
    expect(AppImage.provider('photo.jpg'), isNull);
    expect(AppImage.provider('data:image/jpeg;base64,a'), isNull);
  });

  testWidgets('picking a photo previews it and it can be removed', (
    tester,
  ) async {
    final value = await pump(tester, _png);
    expect(value(), AppImage.encode(_png));
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(value(), isEmpty);
  });

  testWidgets('cancelling the gallery keeps the field unchanged', (
    tester,
  ) async {
    final value = await pump(tester, null);
    expect(value(), isEmpty);
  });

  testWidgets('photos too large for Firestore are rejected', (tester) async {
    final value = await pump(tester, Uint8List(1025));
    expect(value(), isEmpty);
    expect(find.textContaining('too large'), findsOneWidget);
  });
}
