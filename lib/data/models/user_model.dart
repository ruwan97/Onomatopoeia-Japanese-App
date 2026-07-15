import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 1)
class User {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String? profileImageUrl;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime lastLogin;

  @HiveField(6)
  final int level;

  @HiveField(7)
  final int experience;

  @HiveField(8)
  final int totalWordsLearned;

  @HiveField(9)
  final int totalFavorites;

  @HiveField(10)
  final int streakDays;

  @HiveField(11)
  final DateTime lastStudyDate;

  @HiveField(12)
  final Map<String, dynamic> preferences;

  @HiveField(13)
  final List<String> achievementIds;

  @HiveField(14)
  final Map<String, int> categoryProgress;

  @HiveField(15)
  final Map<String, dynamic> studyStats;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.profileImageUrl,
    DateTime? createdAt,
    DateTime? lastLogin,
    this.level = 1,
    this.experience = 0,
    this.totalWordsLearned = 0,
    this.totalFavorites = 0,
    this.streakDays = 0,
    DateTime? lastStudyDate,
    Map<String, dynamic>? preferences,
    List<String>? achievementIds,
    Map<String, int>? categoryProgress,
    Map<String, dynamic>? studyStats,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastLogin = lastLogin ?? DateTime.now(),
        lastStudyDate = lastStudyDate ?? DateTime.now(),
        preferences = preferences ??
            const {
              'theme': 'system',
              'notifications': true,
              'sound': true,
              'vibration': true,
              'autoPlay': false,
              'difficulty': 'adaptive',
            },
        achievementIds = achievementIds ?? const [],
        categoryProgress = categoryProgress ??
            const {
              'Animal': 0,
              'Nature': 0,
              'Human': 0,
              'Object': 0,
              'Food': 0,
              'Vehicle': 0,
              'Music': 0,
              'Technology': 0,
            },
        studyStats = studyStats ??
            const {
              'totalStudyTime': 0,
              'dailyAverage': 0,
              'quizzesCompleted': 0,
              'flashcardsReviewed': 0,
              'correctAnswers': 0,
              'incorrectAnswers': 0,
              'accuracy': 0.0,
            };

  // Helper getters
  int get nextLevelExperience => level * 1000;

  int get experienceNeeded => nextLevelExperience - experience;

  double get levelProgress => experience / nextLevelExperience;

  double get totalMastery {
    final totalCategories = categoryProgress.length;
    if (totalCategories == 0) return 0.0;
    final totalProgress =
        categoryProgress.values.fold(0, (sum, progress) => sum + progress);
    return (totalProgress / (totalCategories * 100)).clamp(0.0, 1.0);
  }

  // Methods
  User addExperience(int amount) {
    int newExp = experience + amount;
    int newLevel = level;
    while (newExp >= (newLevel * 1000)) {
      newExp -= (newLevel * 1000);
      newLevel++;
    }
    return copyWith(experience: newExp, level: newLevel);
  }

  User incrementWordsLearned() {
    return addExperience(10).copyWith(
      totalWordsLearned: totalWordsLearned + 1,
    );
  }

  User updateStreak() {
    final now = DateTime.now();
    final difference = now.difference(lastStudyDate).inDays;

    int newStreak = streakDays;
    if (difference == 1) {
      newStreak++;
    } else if (difference > 1) {
      newStreak = 1;
    } else if (streakDays == 0) {
      newStreak = 1;
    }

    return copyWith(
      streakDays: newStreak,
      lastStudyDate: now,
    );
  }

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? profileImageUrl,
    DateTime? lastLogin,
    int? level,
    int? experience,
    int? totalWordsLearned,
    int? totalFavorites,
    int? streakDays,
    DateTime? lastStudyDate,
    Map<String, dynamic>? preferences,
    List<String>? achievementIds,
    Map<String, int>? categoryProgress,
    Map<String, dynamic>? studyStats,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      totalWordsLearned: totalWordsLearned ?? this.totalWordsLearned,
      totalFavorites: totalFavorites ?? this.totalFavorites,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      preferences: preferences ?? Map.from(this.preferences),
      achievementIds: achievementIds ?? List.from(this.achievementIds),
      categoryProgress: categoryProgress ?? Map.from(this.categoryProgress),
      studyStats: studyStats ?? Map.from(this.studyStats),
    );
  }
}
