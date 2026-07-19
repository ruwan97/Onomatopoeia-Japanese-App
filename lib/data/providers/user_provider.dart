import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:onomatopoeia_app/data/models/user_model.dart';

class UserProvider extends ChangeNotifier {
  static const String _userBoxName = 'user_box';
  static const String _userKey = 'current_user';
  
  User? _user;
  late Box<User> _box;

  UserProvider() {
    _initHive();
  }

  Future<void> _initHive() async {
    _box = Hive.box<User>(_userBoxName);
    _loadUser();
  }

  void _loadUser() {
    _user = _box.get(_userKey);
    
    if (_user == null) {
      _user = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        username: 'Learner',
        email: 'learner@example.com',
      );
      _saveUser();
    } else {
      _user = _user!.updateStreak().copyWith(lastLogin: DateTime.now());
      _saveUser();
    }
    notifyListeners();
  }

  // Getters
  User? get user => _user;
  String get username => _user?.username ?? 'Learner';
  String get email => _user?.email ?? 'learner@example.com';
  int get learnedWords => _user?.totalWordsLearned ?? 0;
  int get favoriteCount => _user?.totalFavorites ?? 0;
  int get streakDays => _user?.streakDays ?? 0;
  int get userLevel => _user?.level ?? 1;
  int get experience => _user?.experience ?? 0;
  double get levelProgress => _user?.levelProgress ?? 0.0;
  double get totalMastery => (_user?.totalMastery ?? 0.0) * 100;
  Map<String, dynamic> get preferences => _user?.preferences ?? {};

  Locale? get locale {
    final lang = preferences['language'] ?? 'system';
    if (lang == 'en') return const Locale('en');
    if (lang == 'ja') return const Locale('ja');
    return null; 
  }

  Map<String, dynamic> getUserStats() {
    return {
      'username': username,
      'level': userLevel,
      'learnedWords': learnedWords,
      'favorites': favoriteCount,
      'streak': streakDays,
      'mastery': totalMastery,
      'experience': experience,
      'levelProgress': levelProgress,
    };
  }

  Future<void> _saveUser() async {
    if (_user != null) {
      await _box.put(_userKey, _user!);
    }
  }

  // Methods added back for edit profile
  void updateUsername(String newUsername) {
    if (_user != null) {
      _user = _user!.copyWith(username: newUsername);
      _saveUser();
      notifyListeners();
    }
  }

  void updateEmail(String newEmail) {
    if (_user != null) {
      _user = _user!.copyWith(email: newEmail);
      _saveUser();
      notifyListeners();
    }
  }

  void updateProfileImage(String? path) {
    if (_user != null) {
      _user = _user!.copyWith(profileImageUrl: path);
      _saveUser();
      notifyListeners();
    }
  }

  void incrementLearnedWords() {
    if (_user != null) {
      _user = _user!.incrementWordsLearned();
      _saveUser();
      notifyListeners();
    }
  }

  void addExp(int amount) {
    if (_user != null) {
      _user = _user!.addExperience(amount);
      _saveUser();
      notifyListeners();
    }
  }

  void updateStudyStats({
    bool? correctAnswer,
    bool? quizCompleted,
  }) {
    if (_user == null) return;

    final stats = Map<String, dynamic>.from(_user!.studyStats);
    int expToAdd = 0;

    if (correctAnswer != null) {
      if (correctAnswer) {
        stats['correctAnswers'] = (stats['correctAnswers'] ?? 0) + 1;
        expToAdd += 20; 
        incrementLearnedWords();
      } else {
        stats['incorrectAnswers'] = (stats['incorrectAnswers'] ?? 0) + 1;
        expToAdd += 5; 
      }
      
      final num correct = stats['correctAnswers'] ?? 0;
      final num incorrect = stats['incorrectAnswers'] ?? 0;
      if (correct + incorrect > 0) {
        stats['accuracy'] = correct / (correct + incorrect);
      }
    }

    if (quizCompleted == true) {
      stats['quizzesCompleted'] = (stats['quizzesCompleted'] ?? 0) + 1;
      expToAdd += 100;
    }

    _user = _user!.addExperience(expToAdd).copyWith(studyStats: stats);
    _saveUser();
    notifyListeners();
  }

  Future<void> resetData() async {
    await _box.delete(_userKey);
    _loadUser();
  }

  void updatePreference(String key, dynamic value) {
    if (_user != null) {
      final newPrefs = Map<String, dynamic>.from(_user!.preferences);
      newPrefs[key] = value;
      _user = _user!.copyWith(preferences: newPrefs);
      _saveUser();
      notifyListeners();
    }
  }
}
