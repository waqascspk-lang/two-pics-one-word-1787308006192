import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class Level {
  final int id;
  final String image1Path;
  final String image2Path;
  final String correctAnswer;
  final List<String> availableLetters;

  Level({
    this.id = 0,
    this.image1Path = '',
    this.image2Path = '',
    this.correctAnswer = '',
    this.availableLetters = const [],
  });

  Level copyWith({
    int? id,
    String? image1Path,
    String? image2Path,
    String? correctAnswer,
    List<String>? availableLetters,
  }) {
    return Level(
      id: id ?? this.id,
      image1Path: image1Path ?? this.image1Path,
      image2Path: image2Path ?? this.image2Path,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      availableLetters: availableLetters ?? this.availableLetters,
    );
  }

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'] ?? 0,
      image1Path: json['image1Path'] ?? '',
      image2Path: json['image2Path'] ?? '',
      correctAnswer: json['correctAnswer'] ?? '',
      availableLetters: List<String>.from(json['availableLetters'] ?? []),
    );
  }
}

class GameProvider extends ChangeNotifier {
  List<Level> levels = [];
  int currentLevelIndex = 0;
  int score = 0;
  bool isLevelComplete = false;
  String userGuess = '';

  void updateGuess(String letter) {
    userGuess += letter;
    notifyListeners();
  }

  void submitAnswer() {
    if (levels.isEmpty) return;
    
    final currentLevel = levels[currentLevelIndex];
    if (userGuess.toLowerCase() == currentLevel.correctAnswer.toLowerCase()) {
      isLevelComplete = true;
      score += 10;
    } else {
      userGuess = '';
    }
    notifyListeners();
  }

  void nextLevel() {
    if (currentLevelIndex < levels.length - 1) {
      currentLevelIndex++;
      userGuess = '';
      isLevelComplete = false;
      notifyListeners();
    }
  }

  void resetGame() {
    currentLevelIndex = 0;
    score = 0;
    isLevelComplete = false;
    userGuess = '';
    notifyListeners();
  }

  void saveProgress() {
    // Logic for saving currentLevelIndex and score to local storage
    notifyListeners();
  }
}

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '2 PICS 1 WORD',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Welcome to the Challenge!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 40),
            Consumer<GameProvider>(
              builder: (context, provider, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue, width: 2),
                  ),
                  child: Text(
                    'Current Score: ${provider.score}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  context.read<GameProvider>().resetGame();
                  Navigator.pushNamed(context, '/game');
                },
                child: const Text(
                  'START GAME',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  context.read<GameProvider>().resetGame();
                },
                child: const Text(
                  'RESET PROGRESS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    if (provider.levels.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Game',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        body: const Center(
          child: Text(
            'No levels available',
            style: TextStyle(fontWeight: FontWeight.w400),
          ),
        ),
      );
    }

    final level = provider.levels[provider.currentLevelIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Level ${provider.currentLevelIndex + 1}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                'Score: ${provider.score}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        level.image1Path,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        level.image2Path,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  level.correctAnswer.length,
                  (index) {
                    return Container(
                      width: 40,
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        index < provider.userGuess.length
                            ? provider.userGuess[index]
                            : '',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: level.availableLetters.map((letter) {
                  return SizedBox(
                    width: 50,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        context.read<GameProvider>().updateGuess(letter);
                      },
                      child: Text(
                        letter,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
              if (!provider.isLevelComplete)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      context.read<GameProvider>().submitAnswer();
                    },
                    child: const Text(
                      'SUBMIT',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    const Text(
                      'Correct!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          context.read<GameProvider>().nextLevel();
                        },
                        child: const Text(
                          'NEXT LEVEL',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class LevelSelection extends StatelessWidget {
  const LevelSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final levels = gameProvider.levels;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Level Selection',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
            centerTitle: true,
          ),
          body: levels.isEmpty
              ? const Center(
                  child: Text(
                    'No levels available',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(24.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 20.0,
                    mainAxisSpacing: 20.0,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final bool isCurrent = gameProvider.currentLevelIndex == index;
                    
                    return GestureDetector(
                      onTap: () {
                        gameProvider.currentLevelIndex = index;
                        gameProvider.saveProgress();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isCurrent ? Colors.blue : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCurrent ? Colors.blue : Colors.grey.shade300,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: isCurrent ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class VictoryScreen extends StatelessWidget {
  const VictoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo[900],
      body: Consumer<GameProvider>(
        builder: (context, provider, child) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    size: 150,
                    color: Colors.amber,
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'VICTORY!',
                    style: TextStyle(
                      fontSize: 48,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Total Score: ${provider.score}',
                    style: const TextStyle(
                      fontSize: 28,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 64),
                  SizedBox(
                    width: 240,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.indigo[900],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        provider.saveProgress();
                        provider.resetGame();
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2 pics 1 word game with 10 levels',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) {
            switch (settings?.name) {
              case '/':
                return const MainMenu();
              case '/game':
                return const GameScreen();
              case '/levels':
                return const LevelSelection();
              case '/victory':
                return const VictoryScreen();
              default:
                return const MainMenu();
            }
          },
        );
      },
    );
  }
}
