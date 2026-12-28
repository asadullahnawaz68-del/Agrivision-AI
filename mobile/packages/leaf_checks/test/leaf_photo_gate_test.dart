// TID12 to TID16: one test for each rule of the photo decision table.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart';

class FakeClassifier implements LeafClassifier {
  FakeClassifier(this.scores);

  final List<double> scores;
  int calls = 0;

  @override
  final info = const LeafModelInfo(
    version: 'test',
    labels: ['cotton', 'rice', 'wheat', otherLabel],
    inputSize: 224,
    threshold: 0.7,
  );

  @override
  List<double> classify(img.Image photo) {
    calls++;
    return scores;
  }
}

img.Image photo(String name) =>
    img.decodeJpg(File('test/photos/$name.jpg').readAsBytesSync())!;

void main() {
  const wheat = [0.02, 0.03, 0.93, 0.02];

  LeafPhotoDecision decide(String name, FakeClassifier? classifier) =>
      LeafPhotoGate(classifier: classifier).decide(photo(name));

  test('R1 and R2: the model does not run on a poor photo', () {
    final classifier = FakeClassifier(wheat);
    for (final name in ['blurry', 'dark', 'bright']) {
      expect(decide(name, classifier), isA<PoorQuality>(), reason: name);
    }
    expect(classifier.calls, 0);
  });

  test('R3: something else is rejected, even with high confidence', () {
    final decision = decide(
      'wheat_rust',
      FakeClassifier([0.01, 0.01, 0.01, 0.97]),
    );
    expect(decision, isA<NotSupportedLeaf>());
  });

  test('R4: an uncertain leaf is rejected, not guessed', () {
    final decision = decide(
      'wheat_rust',
      FakeClassifier([0.1, 0.1, 0.69, 0.11]),
    );
    expect(decision, isA<NotSupportedLeaf>());
  });

  test('R5: a clear leaf is accepted with its crop', () {
    final decision = decide('wheat_rust', FakeClassifier(wheat));
    expect(decision, isA<LeafAccepted>());
    expect((decision as LeafAccepted).cropId, 'wheat');
  });

  test('without a model a photo is never accepted', () {
    expect(decide('wheat_rust', null), isA<LeafModelMissing>());
  });

  test('a model that does not match its labels is an error', () {
    expect(
      () => decide('wheat_rust', FakeClassifier([0.5, 0.5])),
      throwsStateError,
    );
  });

  test('the label file must have the "other" class', () {
    expect(
      () => LeafModelInfo.fromJson(const {
        'version': '1',
        'labels': ['wheat'],
        'input_size': 224,
        'threshold': 0.7,
      }),
      throwsFormatException,
    );
  });
}
