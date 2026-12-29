import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heat_map/heat_map.dart';
import 'package:image/image.dart' as img;

/// A 7 x 7 map with two classes. Class 1 looks at the top right and rejects the bottom left.
List<double> _maps() {
  final values = List.filled(7 * 7 * 2, 0.0);
  values[(1 * 7 + 5) * 2 + 1] = 4;
  values[(5 * 7 + 1) * 2 + 1] = -9;
  return values;
}

void main() {
  // TID29.
  test('the important cell is red and the others are transparent', () {
    final png = heatMapPng(
      values: _maps(),
      width: 7,
      height: 7,
      classes: 2,
      classIndex: 1,
    );
    final picture = img.decodePng(png)!;
    expect((picture.width, picture.height), (224, 224));
    // The same two points as in backend/tests/test_heatmap.py.
    final strong = picture.getPixel(176, 48);
    expect(strong.r, greaterThan(200));
    expect(strong.g, lessThan(60));
    expect(strong.a, greaterThan(150));
    expect(picture.getPixel(48, 176).a, 0);
  });

  test('a class without influence gives an empty heat-map', () {
    final png = heatMapPng(
      values: _maps(),
      width: 7,
      height: 7,
      classes: 2,
      classIndex: 0,
    );
    expect(img.decodePng(png)!.every((pixel) => pixel.a == 0), isTrue);
  });

  test('maps of the wrong size are refused, so that the server is asked', () {
    void draw({int width = 7, int classIndex = 1}) => heatMapPng(
      values: _maps(),
      width: width,
      height: 7,
      classes: 2,
      classIndex: classIndex,
    );
    expect(() => draw(width: 8), throwsArgumentError);
    expect(() => draw(classIndex: 2), throwsRangeError);
  });

  testWidgets('the layer covers the photo and can be read aloud', (
    tester,
  ) async {
    final layer = heatMapPng(
      values: _maps(),
      width: 7,
      height: 7,
      classes: 2,
      classIndex: 1,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: HeatMapOverlay(
            photo: const SizedBox(width: 300, height: 200),
            layers: [layer],
            semanticLabel: 'Heat-map',
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Image)), const Size(300, 200));
    expect(find.bySemanticsLabel('Heat-map'), findsOneWidget);
  });
}
