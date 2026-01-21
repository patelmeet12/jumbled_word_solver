import 'package:flutter/material.dart';
import 'data/dictionary_repository.dart';
import 'data/history_repository.dart';
import 'services/anagram_solver.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JumbledWordSolverApp());
}

class JumbledWordSolverApp extends StatelessWidget {
  const JumbledWordSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dependency Injection (Simple for this scale)
    final dictionaryRepository = DictionaryRepository();
    final historyRepository = HistoryRepository();
    final anagramSolver = AnagramSolver();

    return MaterialApp(
      title: 'Jumbled Word Solver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomeScreen(
        dictionaryRepository: dictionaryRepository,
        historyRepository: historyRepository,
        anagramSolver: anagramSolver,
      ),
    );
  }
}
