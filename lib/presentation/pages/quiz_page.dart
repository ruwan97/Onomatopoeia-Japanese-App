import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;

import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/app_bar_custom.dart';
import 'package:onomatopoeia_app/presentation/widgets/onomatopoeia/audio_player_widget.dart';
import 'package:onomatopoeia_app/presentation/animations/fade_animation.dart';
import 'package:onomatopoeia_app/presentation/animations/scale_animation.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class QuizPage extends StatefulWidget {
  final String? category;
  final int? difficulty;

  const QuizPage({
    super.key,
    this.category,
    this.difficulty,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late List<Onomatopoeia> _quizQuestions;
  late List<QuizQuestion> _questions;
  int _currentQuestionIndex = 0;
  int _score = 0;

  final Map<int, bool> _questionAnswered = {};
  final Map<int, int?> _selectedAnswers = {};

  bool _showResult = false;
  bool _isLoading = true;
  bool _notEnoughQuestions = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadQuizQuestions();
    });
  }

  void _loadQuizQuestions() {
    final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    List<Onomatopoeia> filtered = provider.onomatopoeiaList;

    if (widget.category != null && widget.category != 'All') {
      filtered = filtered.where((item) => item.category == widget.category).toList();
    }

    if (widget.difficulty != null) {
      filtered = filtered.where((item) => item.difficulty == widget.difficulty).toList();
    }

    if (filtered.isEmpty) {
      setState(() {
        _isLoading = false;
        _notEnoughQuestions = true;
      });
      return;
    }

    filtered.shuffle();
    final int questionsToTake = filtered.length >= 10 ? 10 : filtered.length;
    _quizQuestions = filtered.take(questionsToTake).toList();

    _questions = _quizQuestions.map((onomatopoeia) {
      return QuizQuestion.fromOnomatopoeia(onomatopoeia, provider.onomatopoeiaList);
    }).toList();

    for (int i = 0; i < _questions.length; i++) {
      _questionAnswered[i] = false;
      _selectedAnswers[i] = null;
    }

    setState(() {
      _isLoading = false;
      _notEnoughQuestions = false;
    });
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Animal': return AppColors.animalColor;
      case 'Nature': return AppColors.natureColor;
      case 'Weather': return AppColors.weatherColor;
      case 'Human': return AppColors.humanColor;
      case 'Emotions': return AppColors.emotionColor;
      case 'Object': return AppColors.objectColor;
      case 'Food': return AppColors.foodColor;
      case 'Vehicle': return AppColors.vehicleColor;
      case 'Music': return AppColors.musicColor;
      case 'Technology': return AppColors.technologyColor;
      case 'Sports': return AppColors.sportsColor;
      case 'Work': return AppColors.workColor;
      case 'Magic': return AppColors.magicColor;
      default: return AppColors.doraemonBlue;
    }
  }

  void _selectAnswer(int index) {
    if (_questionAnswered[_currentQuestionIndex] == true) return;

    final isCorrect = _questions[_currentQuestionIndex].correctAnswerIndex == index;
    
    setState(() {
      _selectedAnswers[_currentQuestionIndex] = index;
      _questionAnswered[_currentQuestionIndex] = true;
      if (isCorrect) _score++;
    });

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.updateStudyStats(correctAnswer: isCorrect);
    
    final onomatopoeiaProvider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    onomatopoeiaProvider.updateMastery(_quizQuestions[_currentQuestionIndex].id, isCorrect);
  }

  void _nextQuestion() {
    setState(() => _currentQuestionIndex++);
  }

  void _showResults() {
    if (_questions.isNotEmpty && _score >= (_questions.length * 0.8)) {
      _confettiController.play();
    }
    setState(() => _showResult = true);
    Provider.of<UserProvider>(context, listen: false).updateStudyStats(quizCompleted: true);
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _showResult = false;
      _isLoading = true;
    });
    _confettiController.stop();
    _loadQuizQuestions();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBarCustom(title: l10n.preparingQuiz, showBackButton: true),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_notEnoughQuestions) {
      return Scaffold(
        appBar: AppBarCustom(title: l10n.quiz, showBackButton: true),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleAnimation(
                  child: Icon(Icons.sentiment_dissatisfied, size: 100, color: Colors.grey.withValues(alpha: 0.3)),
                ),
                const SizedBox(height: 24),
                Text(l10n.comingSoon, style: AppTextStyles.headlineMedium.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(
                  l10n.noEnoughQuestions,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.doraemonBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text(l10n.backToMenu),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentCategory = _quizQuestions[_currentQuestionIndex].category;
    final themeColor = _getCategoryColor(currentCategory);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBarCustom(
        title: _showResult ? l10n.quizFinished : l10n.quizChallenge,
        showBackButton: true,
      ),
      body: Stack(
        children: [
          _showResult ? _buildResultsScreen(themeColor, l10n) : _buildQuizScreen(themeColor, l10n),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [themeColor, Colors.white, Colors.amber],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizScreen(Color themeColor, AppLocalizations l10n) {
    final question = _questions[_currentQuestionIndex];
    final isLastQuestion = _currentQuestionIndex == _questions.length - 1;
    final isAnswered = _questionAnswered[_currentQuestionIndex] == true;

    return Column(
      children: [
        // Modern Progress Indicator
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.level} ${_quizQuestions[_currentQuestionIndex].difficulty}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: themeColor),
                  ),
                  Text(
                    '${_currentQuestionIndex + 1}/${_questions.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    '${l10n.score}: $_score',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _questions.length,
                  minHeight: 10,
                  backgroundColor: themeColor.withValues(alpha: 0.1),
                  color: themeColor,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                // Animated Question Card
                FadeInDown(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [themeColor, themeColor.withValues(alpha: 0.85)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(color: themeColor.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (question.type == QuizType.meaningToWord) ...[
                          const Icon(Icons.psychology_outlined, color: Colors.white, size: 42),
                          const SizedBox(height: 16),
                          Text(
                            question.correctOnomatopoeia.meaning,
                            style: AppTextStyles.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          AudioPlayerWidget(soundPath: question.correctOnomatopoeia.soundPath),
                        ] else ...[
                          const Icon(Icons.translate_rounded, color: Colors.white, size: 42),
                          const SizedBox(height: 16),
                          Text(
                            question.correctOnomatopoeia.japanese,
                            style: AppTextStyles.japaneseLarge.copyWith(color: Colors.white, fontSize: 48),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            question.correctOnomatopoeia.romaji,
                            style: AppTextStyles.bodyLarge.copyWith(color: Colors.white.withValues(alpha: 0.8), fontStyle: FontStyle.italic),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Answer Options List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: question.options.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final isCorrect = index == question.correctAnswerIndex;
                    final isSelected = index == _selectedAnswers[_currentQuestionIndex];
                    
                    Color borderColor = Colors.transparent;
                    Color bgColor = Colors.white;
                    Color textColor = Colors.black87;

                    if (isAnswered) {
                      if (isCorrect) {
                        bgColor = Colors.green.withValues(alpha: 0.08);
                        borderColor = Colors.green;
                        textColor = Colors.green.shade700;
                      } else if (isSelected) {
                        bgColor = Colors.red.withValues(alpha: 0.08);
                        borderColor = Colors.red;
                        textColor = Colors.red.shade700;
                      }
                    } else if (isSelected) {
                      borderColor = themeColor;
                      bgColor = themeColor.withValues(alpha: 0.05);
                    }

                    return FadeInUp(
                      delay: 200 + (index * 100),
                      child: GestureDetector(
                        onTap: () => _selectAnswer(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor.withValues(alpha: isAnswered || isSelected ? 1.0 : 0.1), width: 2.5),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32, height: 32,
                                decoration: BoxDecoration(
                                  color: isAnswered && isCorrect ? Colors.green : (isSelected ? themeColor : Colors.grey.withValues(alpha: 0.1)),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    String.fromCharCode(65 + index),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold, 
                                      color: isSelected || (isAnswered && isCorrect) ? Colors.white : Colors.grey.shade600
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  question.options[index],
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: isSelected || (isAnswered && isCorrect) ? FontWeight.bold : FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              if (isAnswered && isCorrect) const Icon(Icons.check_circle_rounded, color: Colors.green),
                              if (isAnswered && isSelected && !isCorrect) const Icon(Icons.cancel_rounded, color: Colors.red),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // Animated Bottom Button
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
          ),
          child: SafeArea(
            child: ElevatedButton(
              onPressed: isAnswered ? () => isLastQuestion ? _showResults() : _nextQuestion() : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: isAnswered ? 4 : 0,
              ),
              child: Text(
                isLastQuestion ? l10n.seeResults : l10n.nextWord,
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsScreen(Color themeColor, AppLocalizations l10n) {
    final percentage = (_score / _questions.length) * 100;
    final bool passed = percentage >= 70;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            ScaleAnimation(
              child: Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: passed ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  passed ? Icons.emoji_events_rounded : Icons.auto_awesome_rounded,
                  size: 100,
                  color: passed ? Colors.amber : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 32),
            FadeAnimation(
              delay: 300,
              child: Text(
                passed ? l10n.masteryAchieved : l10n.goodEffort,
                style: AppTextStyles.headlineLarge.copyWith(fontWeight: FontWeight.bold, color: passed ? Colors.green : Colors.orange),
              ),
            ),
            const SizedBox(height: 40),
            FadeAnimation(
              delay: 500,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20)],
                ),
                child: Column(
                  children: [
                    Text(l10n.totalScore, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    Text(
                      '${percentage.toStringAsFixed(0)}%',
                      style: AppTextStyles.headlineLarge.copyWith(fontSize: 64, color: themeColor),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat(Icons.check_circle, '$_score ${l10n.correct}', Colors.green),
                        Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.2)),
                        _buildStat(Icons.cancel, '${_questions.length - _score} ${l10n.missed}', Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),
            FadeAnimation(
              delay: 700,
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: _restartQuiz,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(l10n.tryAgain, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.exitChallenge, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
      ],
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
}

class QuizQuestion {
  final QuizType type;
  final Onomatopoeia correctOnomatopoeia;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({required this.type, required this.correctOnomatopoeia, required this.options, required this.correctAnswerIndex});

  factory QuizQuestion.fromOnomatopoeia(Onomatopoeia onomatopoeia, List<Onomatopoeia> all) {
    final type = math.Random().nextBool() ? QuizType.meaningToWord : QuizType.wordToMeaning;
    final options = <String>[type == QuizType.meaningToWord ? onomatopoeia.japanese : onomatopoeia.meaning];
    final others = all.where((item) => item.id != onomatopoeia.id).toList()..shuffle();
    options.addAll(others.take(3).map((item) => type == QuizType.meaningToWord ? item.japanese : item.meaning));
    options.shuffle();
    return QuizQuestion(
      type: type,
      correctOnomatopoeia: onomatopoeia,
      options: options,
      correctAnswerIndex: options.indexOf(type == QuizType.meaningToWord ? onomatopoeia.japanese : onomatopoeia.meaning),
    );
  }
}

enum QuizType { meaningToWord, wordToMeaning }
