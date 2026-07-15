import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/repositories/onomatopoeia_repository.dart';

class OnomatopoeiaProvider extends ChangeNotifier {
  final OnomatopoeiaRepository _repository = OnomatopoeiaRepository();
  static const String _boxName = 'onomatopoeia_box';

  List<Onomatopoeia> _onomatopoeiaList = [];
  List<Onomatopoeia> _filteredList = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;

  List<int> _selectedDifficulties = [];
  List<String> _selectedSoundTypes = [];
  String _currentSortType = 'default';

  List<Onomatopoeia> get onomatopoeiaList => _onomatopoeiaList;
  List<Onomatopoeia> get filteredList => _filteredList;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  List<int> get selectedDifficulties => _selectedDifficulties;
  List<String> get selectedSoundTypes => _selectedSoundTypes;
  String get currentSortType => _currentSortType;

  OnomatopoeiaProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Load base data from repository (JSON)
      final baseList = await _repository.getOnomatopoeiaList();
      
      // 2. Sync with Hive storage
      final box = Hive.box<Onomatopoeia>(_boxName);
      
      _onomatopoeiaList = baseList.map((baseItem) {
        final storedItem = box.get(baseItem.id);
        if (storedItem != null) {
          return storedItem;
        }
        return baseItem;
      }).toList();

      _filteredList = _onomatopoeiaList;
    } catch (e) {
      debugPrint('Error loading onomatopoeia data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _persistItem(Onomatopoeia item) {
    final box = Hive.box<Onomatopoeia>(_boxName);
    box.put(item.id, item);
  }

  void searchOnomatopoeia(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void applyFilters({
    List<int> difficulties = const [],
    List<String> soundTypes = const [],
    String sortType = 'default',
  }) {
    _selectedDifficulties = difficulties;
    _selectedSoundTypes = soundTypes;
    _currentSortType = sortType;
    _applyFilters();
  }

  void _applyFilters() {
    List<Onomatopoeia> filtered = _onomatopoeiaList;

    if (_selectedCategory != 'All') {
      filtered = filtered.where((item) => item.category == _selectedCategory).toList();
    }

    if (_selectedDifficulties.isNotEmpty) {
      filtered = filtered.where((item) => _selectedDifficulties.contains(item.difficulty)).toList();
    }

    if (_selectedSoundTypes.isNotEmpty) {
      filtered = filtered.where((item) => _selectedSoundTypes.contains(item.soundType)).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((item) =>
          item.japanese.toLowerCase().contains(_searchQuery) ||
          item.romaji.toLowerCase().contains(_searchQuery) ||
          item.meaning.toLowerCase().contains(_searchQuery) ||
          item.exampleSentence.toLowerCase().contains(_searchQuery)).toList();
    }

    _applySorting(filtered);
  }

  void _applySorting(List<Onomatopoeia> list) {
    List<Onomatopoeia> sortedList = List.from(list);

    switch (_currentSortType) {
      case 'japanese_asc':
        sortedList.sort((a, b) => a.japanese.compareTo(b.japanese));
        break;
      case 'japanese_desc':
        sortedList.sort((a, b) => b.japanese.compareTo(a.japanese));
        break;
      case 'difficulty_asc':
        sortedList.sort((a, b) => a.difficulty.compareTo(b.difficulty));
        break;
      case 'difficulty_desc':
        sortedList.sort((a, b) => b.difficulty.compareTo(a.difficulty));
        break;
      case 'popularity_desc':
        sortedList.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
      case 'date_desc':
        sortedList.sort((a, b) => b.addedDate.compareTo(a.addedDate));
        break;
      default:
        break;
    }

    _filteredList = sortedList;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _onomatopoeiaList.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = _onomatopoeiaList[index].copyWith(
        isFavorite: !_onomatopoeiaList[index].isFavorite,
      );
      _onomatopoeiaList[index] = updatedItem;
      _persistItem(updatedItem);
      _applyFilters();
    }
  }

  void incrementViewCount(String id) {
    final index = _onomatopoeiaList.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = _onomatopoeiaList[index].copyWith(
        viewCount: _onomatopoeiaList[index].viewCount + 1,
      );
      _onomatopoeiaList[index] = updatedItem;
      _persistItem(updatedItem);
      notifyListeners();
    }
  }

  List<Onomatopoeia> getFavorites() {
    return _onomatopoeiaList.where((item) => item.isFavorite).toList();
  }

  Future<List<String>> getCategories() async {
    return await _repository.getCategories();
  }

  Future<Map<String, String>> getCategoryDescriptions() async {
    return await _repository.getCategoryDescriptions();
  }

  void sortOnomatopoeia(String sortType) {
    _currentSortType = sortType;
    _applyFilters();
  }

  void clearAllFilters() {
    _selectedCategory = 'All';
    _selectedDifficulties = [];
    _selectedSoundTypes = [];
    _searchQuery = '';
    _currentSortType = 'default';
    _filteredList = _onomatopoeiaList;
    notifyListeners();
  }

  void incrementPracticeCount(String id) {
    final index = _onomatopoeiaList.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = _onomatopoeiaList[index].copyWith(
        practiceCount: _onomatopoeiaList[index].practiceCount + 1,
      );
      _onomatopoeiaList[index] = updatedItem;
      _persistItem(updatedItem);
      _applyFilters();
    }
  }

  void updateMastery(String id, bool isCorrect) {
    final index = _onomatopoeiaList.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = _onomatopoeiaList[index];
      final newQuizAttempts = item.quizAttempts + 1;
      final newCorrectAnswers = item.correctAnswers + (isCorrect ? 1 : 0);
      final newMasteryLevel = _calculateMasteryLevel(newCorrectAnswers, newQuizAttempts);

      final updatedItem = item.copyWith(
        quizAttempts: newQuizAttempts,
        correctAnswers: newCorrectAnswers,
        masteryLevel: newMasteryLevel,
        practiceCount: item.practiceCount + 1,
      );
      
      _onomatopoeiaList[index] = updatedItem;
      _persistItem(updatedItem);
      _applyFilters();
    }
  }

  int _calculateMasteryLevel(int correctAnswers, int totalAttempts) {
    if (totalAttempts == 0) return 0;
    final percentage = correctAnswers / totalAttempts;
    if (percentage >= 0.9) return 5;
    if (percentage >= 0.7) return 4;
    if (percentage >= 0.5) return 3;
    if (percentage >= 0.3) return 2;
    return 1;
  }

  List<Onomatopoeia> getPracticeHistory() {
    return _onomatopoeiaList.where((item) => item.practiceCount > 0).toList()
      ..sort((a, b) => b.practiceCount.compareTo(a.practiceCount));
  }

  List<Onomatopoeia> getMasteredWords() {
    return _onomatopoeiaList
        .where((item) => item.masteryPercentage >= 80)
        .toList()
      ..sort((a, b) => b.masteryPercentage.compareTo(a.masteryPercentage));
  }
}
