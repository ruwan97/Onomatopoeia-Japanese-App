import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:onomatopoeia_app/l10n/app_localizations.dart';
import 'package:onomatopoeia_app/core/themes/app_theme.dart';
import 'package:onomatopoeia_app/core/themes/theme_provider.dart';
import 'package:onomatopoeia_app/data/providers/user_provider.dart';
import 'package:onomatopoeia_app/presentation/pages/home_page.dart';
import 'package:onomatopoeia_app/presentation/pages/library_page.dart';
import 'package:onomatopoeia_app/presentation/pages/profile_page.dart';
import 'package:onomatopoeia_app/presentation/pages/quiz_menu_page.dart';
import 'package:onomatopoeia_app/presentation/pages/category_page.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:onomatopoeia_app/presentation/widgets/common/cute_wallpaper_wrapper.dart';

class OnomatopoeiaApp extends StatelessWidget {
  const OnomatopoeiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, UserProvider>(
      builder: (context, themeProvider, userProvider, child) {
        return MaterialApp(
          title: 'Onomatopoeia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          locale: userProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();

  static MainNavigationScreenState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainNavigationScreenState>();
  }
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const CategoryPage(),
    const LibraryPage(),
    const QuizMenuPage(),
    const ProfilePage(),
  ];

  void setIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CuteWallpaperWrapper(
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: setIndex,
      ),
    );
  }
}
