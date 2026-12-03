import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AbubakarDiaryApp());
}

class AbubakarDiaryApp extends StatefulWidget {
  const AbubakarDiaryApp({super.key});

  @override
  State<AbubakarDiaryApp> createState() => _AbubakarDiaryAppState();
}

class _AbubakarDiaryAppState extends State<AbubakarDiaryApp> {
  final DiaryStore _store = DiaryStore();

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Abubakar Diary',
          debugShowCheckedModeBanner: false,
          theme: diaryLightTheme(),
          darkTheme: diaryDarkTheme(),
          themeMode: _store.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: CoverScreen(store: _store),
        );
      },
    );
  }
}

/// The closed book. A deep-green leather cover with a gold double
/// frame; tapping "Diary Kholein" opens the pages (the home screen).
class CoverScreen extends StatelessWidget {
  final DiaryStore store;

  const CoverScreen({super.key, required this.store});

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(store: store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF21573C),
              BookColors.leather,
              BookColors.leatherDeep,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Dark mode',
                  icon: Icon(
                    store.darkMode
                        ? Icons.wb_sunny_outlined
                        : Icons.nightlight_outlined,
                    color: BookColors.gold,
                  ),
                  onPressed: () => store.setDarkMode(!store.darkMode),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: BookColors.gold, width: 2.4),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 44,
                      ),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: BookColors.gold, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.menu_book,
                            color: BookColors.gold,
                            size: 54,
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'ابوبکر ڈائری',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nastaliq',
                              fontSize: 38,
                              color: Color(0xFFF6EFDB),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Abubakar Diary',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nastaliq',
                              fontSize: 24,
                              color: BookColors.gold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: 120,
                            height: 1.4,
                            color: BookColors.gold.withValues(alpha: 0.8),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Meri shayari, meri diary —\nhar sher apni jagah mehfooz',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFD9CBA3),
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 34),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BookColors.gold,
                              foregroundColor: const Color(0xFF14231B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () => _open(context),
                            icon: const Icon(Icons.lock_open_outlined),
                            label: const Text(
                              'Diary Kholein — Open',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          AnimatedBuilder(
                            animation: store,
                            builder: (BuildContext context, _) {
                              if (!store.loaded) {
                                return const SizedBox(height: 16);
                              }
                              return Text(
                                '${store.entries.length} ashaar • '
                                '${store.categories.length} abwab',
                                style: const TextStyle(
                                  color: Color(0xFFB9A86F),
                                  fontSize: 12.5,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
