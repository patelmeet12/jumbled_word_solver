import 'package:flutter/material.dart';
import '../data/history_repository.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryRepository historyRepository;
  final Function(String) onSelect;

  const HistoryScreen({
    super.key,
    required this.historyRepository,
    required this.onSelect,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await widget.historyRepository.getHistory();
    if (mounted) {
      setState(() {
        _history = history;
      });
    }
  }

  Future<void> _clearHistory() async {
    await widget.historyRepository.clearHistory();
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF6A5AE0);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'History',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: _clearHistory,
            tooltip: 'Clear History',
          ),
        ],
      ),
      body: _history.isEmpty
          ? const Center(child: Text('No history yet'))
          : ListView.separated(
              itemCount: _history.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final word = _history[index];
                return ListTile(
                  title: Text(word),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => widget.onSelect(word),
                );
              },
            ),
    );
  }
}
