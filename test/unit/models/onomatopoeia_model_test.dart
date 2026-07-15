import 'package:flutter_test/flutter_test.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';

void main() {
  group('OnomatopoeiaModel', () {
    test('masteryPercentage returns correct value', () {
      final item = Onomatopoeia(
        id: '1',
        japanese: 'goro goro',
        romaji: 'gorogoro',
        meaning: 'rolling',
        category: 'Object',
        subCategory: 'Motion',
        exampleSentence: '',
        exampleTranslation: '',
        soundType: '',
        usageContext: '',
        similarWords: const [],
        soundPath: '',
        difficulty: 1,
        imagePath: '',
        tags: const [],
        addedDate: '2023-01-01',
        quizAttempts: 10,
        correctAnswers: 7,
      );

      expect(item.masteryPercentage, 70.0);
    });

    test('masteryPercentage returns 0 if no attempts', () {
      final item = Onomatopoeia(
        id: '2',
        japanese: 'pika pika',
        romaji: 'pikapika',
        meaning: 'sparkling',
        category: 'Nature',
        subCategory: 'Light',
        exampleSentence: '',
        exampleTranslation: '',
        soundType: '',
        usageContext: '',
        similarWords: const [],
        soundPath: '',
        difficulty: 1,
        imagePath: '',
        tags: const [],
        addedDate: '2023-01-01',
        quizAttempts: 0,
        correctAnswers: 0,
      );

      expect(item.masteryPercentage, 0.0);
    });
  });
}
