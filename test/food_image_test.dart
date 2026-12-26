import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fooddelivery/core/widgets/gallery_image_field.dart';
import 'package:fooddelivery/features/food/presentation/widgets/food_image.dart';

void main() {
  test('FoodImage.hasImage accepts picked photos and http(s) URLs', () {
    expect(FoodImage.hasImage('https://example.com/burger.jpg'), isTrue);
    expect(FoodImage.hasImage(' http://cdn.site/p.png '), isTrue);
    expect(FoodImage.hasImage('data:image/jpeg;base64,AAAA'), isTrue);
    expect(FoodImage.hasImage(''), isFalse);
    expect(FoodImage.hasImage('burger.jpg'), isFalse);
    expect(FoodImage.hasImage('ftp://example.com/a.jpg'), isFalse);
    expect(FoodImage.hasImage('https://'), isFalse);
  });

  testWidgets('FoodImage shows a photo picked from the gallery', (
    tester,
  ) async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
    );
    await tester.pumpWidget(
      MaterialApp(home: FoodImage(url: AppImage.encode(png))),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    expect((image as MemoryImage).bytes, png);
  });
}
