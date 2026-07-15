import 'package:flutter_test/flutter_test.dart';
import 'package:onomatopoeia_app/data/models/user_model.dart';

void main() {
  group('UserModel', () {
    late User testUser;

    setUp(() {
      testUser = User(
        id: '1',
        username: 'TestUser',
        email: 'test@example.com',
        experience: 0,
        level: 1,
        streakDays: 0,
        lastStudyDate: DateTime.now().subtract(const Duration(days: 2)),
      );
    });

    test('addExperience correctly increases level and wraps experience', () {
      // level 1 needs 1000 exp for level 2
      final updatedUser = testUser.addExperience(1200);
      
      expect(updatedUser.level, 2);
      expect(updatedUser.experience, 200);
    });

    test('incrementWordsLearned increases count and experience', () {
      final updatedUser = testUser.incrementWordsLearned();
      
      expect(updatedUser.totalWordsLearned, 1);
      expect(updatedUser.experience, 10);
    });

    test('updateStreak handles consecutive days', () {
      // Set last study date to yesterday
      final userYesterday = testUser.copyWith(
        lastStudyDate: DateTime.now().subtract(const Duration(days: 1)),
        streakDays: 5,
      );
      
      final updatedUser = userYesterday.updateStreak();
      
      expect(updatedUser.streakDays, 6);
    });

    test('updateStreak resets if more than one day missed', () {
      // Set last study date to 3 days ago
      final userOld = testUser.copyWith(
        lastStudyDate: DateTime.now().subtract(const Duration(days: 3)),
        streakDays: 10,
      );
      
      final updatedUser = userOld.updateStreak();
      
      expect(updatedUser.streakDays, 1);
    });

    test('copyWith creates a new instance with updated values', () {
      final updatedUser = testUser.copyWith(username: 'NewName');
      
      expect(updatedUser.username, 'NewName');
      expect(updatedUser.id, testUser.id);
      expect(identical(testUser, updatedUser), false);
    });
  });
}
