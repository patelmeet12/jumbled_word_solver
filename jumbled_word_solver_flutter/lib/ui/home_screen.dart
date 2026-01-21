import 'package:flutter/material.dart';
import '../data/dictionary_repository.dart';
import '../data/history_repository.dart';
import '../services/anagram_solver.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  final DictionaryRepository dictionaryRepository;
  final HistoryRepository historyRepository;
  final AnagramSolver anagramSolver;

  const HomeScreen({
    super.key,
    required this.dictionaryRepository,
    required this.historyRepository,
    required this.anagramSolver,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> _dictionary = [];
  List<String>? _results;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDictionary();
  }

  Future<void> _loadDictionary() async {
    final words = await widget.dictionaryRepository.loadDictionary();
    if (mounted) {
      setState(() {
        _dictionary = words;
        _isLoading = false;
      });
    }
  }

  Future<void> _findWords() async {
    final input = _controller.text.trim();

    // Validation
    if (input.isEmpty) {
      setState(() => _error = 'Please enter a word');
      return;
    }

    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(input)) {
      setState(() => _error = 'Only alphabets are allowed');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Solve - deliberate small delay for UX if needed, but PRD says <200ms
    final matches = await widget.anagramSolver.findMatches(input, _dictionary);

    // Save to history
    await widget.historyRepository.addToHistory(input);

    if (mounted) {
      setState(() {
        _results = matches;
        _isLoading = false;
      });
    }
  }

  void _onHistorySelected(String word) {
    _controller.text = word;
    _findWords();
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A5AE0);
    const backgroundColor = Color(0xFFF8F9FD);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryPurple,
        elevation: 0,
        title: const Text(
          'Jumbled Word Solver',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryScreen(
                    historyRepository: widget.historyRepository,
                    onSelect: (word) {
                      Navigator.pop(context);
                      _onHistorySelected(word);
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // "Enter Jumbled Word" Label
            const Text(
              'Enter Jumbled Word',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),

            // Text Input
            TextField(
              controller: _controller,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'e.g., cast',
                errorText: _error,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: primaryPurple,
                    width: 1.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.red, width: 1.5),
                ),
              ),
              onSubmitted: (_) => _findWords(),
            ),
            const SizedBox(height: 24),

            // SOLVE Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading && _dictionary.isEmpty
                    ? null
                    : _findWords,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: _isLoading && _dictionary.isEmpty
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white70,
                        ),
                      )
                    : const Text(
                        'Find Words',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 32),

            // Results Section
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading && _dictionary.isNotEmpty && _results == null) {
      return const SizedBox.shrink();
    }

    if (_results == null) {
      return const SizedBox.shrink();
    }

    if (_results!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No matching words found',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      );
    }

    final displayResults = _results?.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Results (${displayResults?.length} matches)',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: displayResults?.length ?? 0,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final word = _results![index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black12.withOpacity(0.05)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                  title: Text(
                    word,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                  // trailing: Icon(
                  //   Icons.chevron_right,
                  //   color: Colors.grey.shade400,
                  // ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
