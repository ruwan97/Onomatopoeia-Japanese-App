import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Onomatopoeia'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @quiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quiz;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get welcomeBack;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search onomatopoeia...'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @featuredToday.
  ///
  /// In en, this message translates to:
  /// **'Featured Today'**
  String get featuredToday;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @learningProgress.
  ///
  /// In en, this message translates to:
  /// **'Learning Progress'**
  String get learningProgress;

  /// No description provided for @myLibrary.
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get myLibrary;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorites;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get noHistory;

  /// No description provided for @noPractice.
  ///
  /// In en, this message translates to:
  /// **'No practice yet'**
  String get noPractice;

  /// No description provided for @noMastered.
  ///
  /// In en, this message translates to:
  /// **'No mastered words'**
  String get noMastered;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettings;

  /// No description provided for @themeSettings.
  ///
  /// In en, this message translates to:
  /// **'Theme Settings'**
  String get themeSettings;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @challengeCenter.
  ///
  /// In en, this message translates to:
  /// **'Challenge Center'**
  String get challengeCenter;

  /// No description provided for @readyToTest.
  ///
  /// In en, this message translates to:
  /// **'Ready to test your knowledge?'**
  String get readyToTest;

  /// No description provided for @chooseMode.
  ///
  /// In en, this message translates to:
  /// **'Choose a mode and start mastering Japanese onomatopoeia!'**
  String get chooseMode;

  /// No description provided for @quickBlitz.
  ///
  /// In en, this message translates to:
  /// **'Quick Blitz'**
  String get quickBlitz;

  /// No description provided for @quickBlitzSubtitle.
  ///
  /// In en, this message translates to:
  /// **'10 random words to keep you sharp'**
  String get quickBlitzSubtitle;

  /// No description provided for @categoryMaster.
  ///
  /// In en, this message translates to:
  /// **'Category Master'**
  String get categoryMaster;

  /// No description provided for @categoryMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Focus on specific word groups'**
  String get categoryMasterSubtitle;

  /// No description provided for @levelUp.
  ///
  /// In en, this message translates to:
  /// **'Level Up'**
  String get levelUp;

  /// No description provided for @levelUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Challenge yourself by difficulty'**
  String get levelUpSubtitle;

  /// No description provided for @mixedChaos.
  ///
  /// In en, this message translates to:
  /// **'Mixed Chaos'**
  String get mixedChaos;

  /// No description provided for @mixedChaosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The ultimate onomatopoeia test'**
  String get mixedChaosSubtitle;

  /// No description provided for @selectTopic.
  ///
  /// In en, this message translates to:
  /// **'Select a Topic'**
  String get selectTopic;

  /// No description provided for @challengeLevel.
  ///
  /// In en, this message translates to:
  /// **'Challenge Level'**
  String get challengeLevel;

  /// No description provided for @beginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get beginner;

  /// No description provided for @elementary.
  ///
  /// In en, this message translates to:
  /// **'Elementary'**
  String get elementary;

  /// No description provided for @intermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get intermediate;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @learningStatistics.
  ///
  /// In en, this message translates to:
  /// **'Learning Statistics'**
  String get learningStatistics;

  /// No description provided for @totalMastery.
  ///
  /// In en, this message translates to:
  /// **'Total Mastery'**
  String get totalMastery;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset All Progress'**
  String get resetProgress;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @autoPlay.
  ///
  /// In en, this message translates to:
  /// **'Auto-play Audio'**
  String get autoPlay;

  /// No description provided for @audioComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Audio Coming Soon'**
  String get audioComingSoon;

  /// No description provided for @audioComingSoonDesc.
  ///
  /// In en, this message translates to:
  /// **'We are currently recording high-quality audio for this word. It will be available in the next app update!'**
  String get audioComingSoonDesc;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @exampleSentence.
  ///
  /// In en, this message translates to:
  /// **'Example Sentence'**
  String get exampleSentence;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop Audio'**
  String get stopAudio;

  /// No description provided for @listenPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Listen Pronunciation'**
  String get listenPronunciation;

  /// No description provided for @shareWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Share with Friends'**
  String get shareWithFriends;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @defaultSort.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultSort;

  /// No description provided for @japaneseAsc.
  ///
  /// In en, this message translates to:
  /// **'A-Z Japanese'**
  String get japaneseAsc;

  /// No description provided for @difficultyAsc.
  ///
  /// In en, this message translates to:
  /// **'Easy First'**
  String get difficultyAsc;

  /// No description provided for @difficultyDesc.
  ///
  /// In en, this message translates to:
  /// **'Hard First'**
  String get difficultyDesc;

  /// No description provided for @popularityDesc.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get popularityDesc;

  /// No description provided for @searchInCategory.
  ///
  /// In en, this message translates to:
  /// **'Search in Category'**
  String get searchInCategory;

  /// No description provided for @enterSearchTerms.
  ///
  /// In en, this message translates to:
  /// **'Enter Japanese, Romaji, or meaning...'**
  String get enterSearchTerms;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noWordsFound.
  ///
  /// In en, this message translates to:
  /// **'No words found'**
  String get noWordsFound;

  /// No description provided for @preparingQuiz.
  ///
  /// In en, this message translates to:
  /// **'Preparing Quiz...'**
  String get preparingQuiz;

  /// No description provided for @quizFinished.
  ///
  /// In en, this message translates to:
  /// **'Quiz Finished'**
  String get quizFinished;

  /// No description provided for @quizChallenge.
  ///
  /// In en, this message translates to:
  /// **'Quiz Challenge'**
  String get quizChallenge;

  /// No description provided for @totalScore.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SCORE'**
  String get totalScore;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get tryAgain;

  /// No description provided for @exitChallenge.
  ///
  /// In en, this message translates to:
  /// **'EXIT CHALLENGE'**
  String get exitChallenge;

  /// No description provided for @masteryAchieved.
  ///
  /// In en, this message translates to:
  /// **'MASTERY ACHIEVED!'**
  String get masteryAchieved;

  /// No description provided for @goodEffort.
  ///
  /// In en, this message translates to:
  /// **'GOOD EFFORT!'**
  String get goodEffort;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to Menu'**
  String get backToMenu;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon!'**
  String get comingSoon;

  /// No description provided for @noEnoughQuestions.
  ///
  /// In en, this message translates to:
  /// **'We are adding more words to this category. Please try a different one for now!'**
  String get noEnoughQuestions;

  /// No description provided for @seeResults.
  ///
  /// In en, this message translates to:
  /// **'SEE RESULTS'**
  String get seeResults;

  /// No description provided for @nextWord.
  ///
  /// In en, this message translates to:
  /// **'NEXT WORD'**
  String get nextWord;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @comingSoonText.
  ///
  /// In en, this message translates to:
  /// **'Coming soon!'**
  String get comingSoonText;

  /// No description provided for @changeProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Picture'**
  String get changeProfilePicture;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @pleaseEnterUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get pleaseEnterUsername;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameTooShort;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @notificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose what notifications you want to receive'**
  String get notificationsDesc;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get dailyReminders;

  /// No description provided for @dailyRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Remind you to study every day'**
  String get dailyRemindersDesc;

  /// No description provided for @progressNotifications.
  ///
  /// In en, this message translates to:
  /// **'Study Progress'**
  String get progressNotifications;

  /// No description provided for @progressNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Updates on your learning progress'**
  String get progressNotificationsDesc;

  /// No description provided for @achievementNotifications.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementNotifications;

  /// No description provided for @achievementNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'When you earn new achievements'**
  String get achievementNotificationsDesc;

  /// No description provided for @updateNotifications.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get updateNotifications;

  /// No description provided for @updateNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'New features and improvements'**
  String get updateNotificationsDesc;

  /// No description provided for @notificationSchedule.
  ///
  /// In en, this message translates to:
  /// **'Notification Schedule'**
  String get notificationSchedule;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @setReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Set daily reminder time'**
  String get setReminderTime;

  /// No description provided for @daysOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Days of Week'**
  String get daysOfWeek;

  /// No description provided for @selectDays.
  ///
  /// In en, this message translates to:
  /// **'Select days for reminders'**
  String get selectDays;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @followDeviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Follow device settings'**
  String get followDeviceSettings;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @classicBrightLook.
  ///
  /// In en, this message translates to:
  /// **'Classic bright look'**
  String get classicBrightLook;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @easyOnTheEyes.
  ///
  /// In en, this message translates to:
  /// **'Easy on the eyes'**
  String get easyOnTheEyes;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get notFound;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @related.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get related;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @usageContext.
  ///
  /// In en, this message translates to:
  /// **'Usage Context'**
  String get usageContext;

  /// No description provided for @subcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get subcategory;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @usageTips.
  ///
  /// In en, this message translates to:
  /// **'Usage Tips'**
  String get usageTips;

  /// No description provided for @commonMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common Mistakes'**
  String get commonMistakes;

  /// No description provided for @culturalNotes.
  ///
  /// In en, this message translates to:
  /// **'Cultural Notes'**
  String get culturalNotes;

  /// No description provided for @similarWords.
  ///
  /// In en, this message translates to:
  /// **'Similar Words'**
  String get similarWords;

  /// No description provided for @moreCategoryWords.
  ///
  /// In en, this message translates to:
  /// **'More {category} Words'**
  String moreCategoryWords(String category);

  /// No description provided for @similarSounds.
  ///
  /// In en, this message translates to:
  /// **'Similar Sounds'**
  String get similarSounds;

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @pronunciationPractice.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Practice'**
  String get pronunciationPractice;

  /// No description provided for @resetAllData.
  ///
  /// In en, this message translates to:
  /// **'Reset All Data'**
  String get resetAllData;

  /// No description provided for @resetDataConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This will delete all your learning progress, level, and favorites. This action cannot be undone.'**
  String get resetDataConfirmation;

  /// No description provided for @resetEverything.
  ///
  /// In en, this message translates to:
  /// **'Reset Everything'**
  String get resetEverything;

  /// No description provided for @allDataReset.
  ///
  /// In en, this message translates to:
  /// **'All data has been reset'**
  String get allDataReset;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newest;

  /// No description provided for @difficult.
  ///
  /// In en, this message translates to:
  /// **'Difficult'**
  String get difficult;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// No description provided for @filterOptions.
  ///
  /// In en, this message translates to:
  /// **'Filter Options'**
  String get filterOptions;

  /// No description provided for @allLevels.
  ///
  /// In en, this message translates to:
  /// **'All Levels'**
  String get allLevels;

  /// No description provided for @beginnerLevel.
  ///
  /// In en, this message translates to:
  /// **'Beginner (1-2)'**
  String get beginnerLevel;

  /// No description provided for @intermediateLevel.
  ///
  /// In en, this message translates to:
  /// **'Intermediate (3)'**
  String get intermediateLevel;

  /// No description provided for @advancedLevel.
  ///
  /// In en, this message translates to:
  /// **'Advanced (4-5)'**
  String get advancedLevel;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @giongo.
  ///
  /// In en, this message translates to:
  /// **'Giongo (Sound)'**
  String get giongo;

  /// No description provided for @gitaigo.
  ///
  /// In en, this message translates to:
  /// **'Gitaigo (State)'**
  String get gitaigo;

  /// No description provided for @alphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get alphabetical;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @filtersApplied.
  ///
  /// In en, this message translates to:
  /// **'Filters applied successfully'**
  String get filtersApplied;

  /// No description provided for @giongoShort.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get giongoShort;

  /// No description provided for @gitaigoShort.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get gitaigoShort;

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get myFavorites;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated to {lang}'**
  String languageUpdated(String lang);

  /// No description provided for @tapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip'**
  String get tapToFlip;

  /// No description provided for @tapToFlipBack.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip back'**
  String get tapToFlipBack;

  /// No description provided for @iKnewIt.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get iKnewIt;

  /// No description provided for @needPractice.
  ///
  /// In en, this message translates to:
  /// **'Need practice'**
  String get needPractice;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get example;

  /// No description provided for @resetAllProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset All Progress'**
  String get resetAllProgress;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or category'**
  String get tryDifferentSearch;

  /// No description provided for @tapHeartToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon to add words to your favorites'**
  String get tapHeartToAdd;

  /// No description provided for @wordsYouViewWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Words you view will appear here'**
  String get wordsYouViewWillAppear;

  /// No description provided for @checkInternet.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again'**
  String get checkInternet;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @catAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get catAnimal;

  /// No description provided for @catNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get catNature;

  /// No description provided for @catWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get catWeather;

  /// No description provided for @catHuman.
  ///
  /// In en, this message translates to:
  /// **'Human'**
  String get catHuman;

  /// No description provided for @catEmotions.
  ///
  /// In en, this message translates to:
  /// **'Emotions'**
  String get catEmotions;

  /// No description provided for @catObject.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get catObject;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get catVehicle;

  /// No description provided for @catMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get catMusic;

  /// No description provided for @catTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get catTechnology;

  /// No description provided for @catSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get catSports;

  /// No description provided for @catWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get catWork;

  /// No description provided for @catMagic.
  ///
  /// In en, this message translates to:
  /// **'Magic'**
  String get catMagic;

  /// No description provided for @usageTipAnimal.
  ///
  /// In en, this message translates to:
  /// **'Use {word} when describing animal sounds in stories or conversations. Japanese children often use these sounds when playing or reading picture books.'**
  String usageTipAnimal(String word);

  /// No description provided for @usageTipNature.
  ///
  /// In en, this message translates to:
  /// **'{word} is commonly used in poetry, literature, and daily conversation to describe natural phenomena. It helps create vivid imagery in descriptions.'**
  String usageTipNature(String word);

  /// No description provided for @usageTipHuman.
  ///
  /// In en, this message translates to:
  /// **'This onomatopoeia is frequently used in manga, anime, and casual conversation to express emotions or describe actions vividly.'**
  String get usageTipHuman;

  /// No description provided for @usageTipFood.
  ///
  /// In en, this message translates to:
  /// **'Use {word} when describing food texture or eating sounds in recipes, food reviews, or cooking shows.'**
  String usageTipFood(String word);

  /// No description provided for @usageTipDefault.
  ///
  /// In en, this message translates to:
  /// **'This word is commonly used in various contexts. Pay attention to the example sentence to understand proper usage.'**
  String get usageTipDefault;

  /// No description provided for @mistakeGiongo.
  ///
  /// In en, this message translates to:
  /// **'Remember that giongo words describe actual sounds. Don\'t use them to describe states or feelings without sound elements.'**
  String get mistakeGiongo;

  /// No description provided for @mistakeGitaigo.
  ///
  /// In en, this message translates to:
  /// **'Gitaigo words describe states or conditions without sound. Be careful not to use them as sound effects.'**
  String get mistakeGitaigo;

  /// No description provided for @mistakeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make sure to use the correct particle when using this word in sentences.'**
  String get mistakeDefault;

  /// No description provided for @culturalNoteFood.
  ///
  /// In en, this message translates to:
  /// **'ネバネバ (neba-neba) foods like natto and okra are considered healthy in Japan and are popular breakfast items.'**
  String get culturalNoteFood;

  /// No description provided for @culturalNoteAnimal.
  ///
  /// In en, this message translates to:
  /// **'In Japanese, dog sounds are \"wan wan\" instead of \"woof woof\". This reflects cultural differences in how sounds are perceived.'**
  String get culturalNoteAnimal;

  /// No description provided for @culturalNoteDefault.
  ///
  /// In en, this message translates to:
  /// **'Onomatopoeia are an important part of Japanese language and culture, appearing frequently in manga, anime, and daily conversation.'**
  String get culturalNoteDefault;

  /// No description provided for @sortOptions.
  ///
  /// In en, this message translates to:
  /// **'Sort Options'**
  String get sortOptions;

  /// No description provided for @japaneseDesc.
  ///
  /// In en, this message translates to:
  /// **'Z-A Japanese'**
  String get japaneseDesc;

  /// No description provided for @reverseAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Reverse alphabetical'**
  String get reverseAlphabetical;

  /// No description provided for @lowestDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Lowest difficulty'**
  String get lowestDifficulty;

  /// No description provided for @highestDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Highest difficulty'**
  String get highestDifficulty;

  /// No description provided for @mostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most viewed'**
  String get mostViewed;

  /// No description provided for @newlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Newly added'**
  String get newlyAdded;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @quitQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quit Quiz?'**
  String get quitQuiz;

  /// No description provided for @quitQuizConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this session will not be saved.'**
  String get quitQuizConfirm;

  /// No description provided for @quit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
