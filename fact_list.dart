import 'package:flutter/material.dart';
import '../services/Fact_Service.dart';

class FactList extends StatefulWidget {
  const FactList({super.key});

  @override
  State<FactList> createState() => _FactListState();
}

class _FactListState extends State<FactList> {
  final _FactService = FactService();
  List<String> _facts = [];
  bool _isLoading = false;

  final Set<int> _likedFacts = {};
  final Set<int> _dislikedFacts = {};

  @override
  void initState() {
    super.initState();
    _loadFacts();
  }

  Future<void> _loadFacts() async {
    setState(() {
      _isLoading = true;
      _likedFacts.clear();
      _dislikedFacts.clear();
    });
    
    final facts = await _FactService.fetchFacts(limit: 5);
    
    setState(() {
      _facts = facts;
      _isLoading = false;
    });
  }

  void _toggleLike(int index) {
    setState(() {
      if (_likedFacts.contains(index)) {
        _likedFacts.remove(index);
      } else {
        _likedFacts.add(index);
        _dislikedFacts.remove(index); 
      }
    });
  }

  void _toggleDislike(int index) {
    setState(() {
      if (_dislikedFacts.contains(index)) {
        _dislikedFacts.remove(index);
      } else {
        _dislikedFacts.add(index);
        _likedFacts.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Интересные факты'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadFacts,
            tooltip: 'Обновить факты',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _loadFacts,
        icon: const Icon(Icons.autorenew),
        label: const Text('Ещё факты'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_facts.isEmpty) {
      return const Center(
        child: Text(
          'Не удалось загрузить факты.\nПроверьте подключение к интернету.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), 
      itemCount: _facts.length,
      itemBuilder: (context, index) {
        final isLiked = _likedFacts.contains(index);
        final isDisliked = _dislikedFacts.contains(index);

        Color cardColor = Colors.white;
        if (isLiked) cardColor = Colors.green.shade50;
        if (isDisliked) cardColor = Colors.red.shade50;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: cardColor,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _facts[index],
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: Icon(
                        isDisliked ? Icons.thumb_down : Icons.thumb_down_outlined,
                        color: isDisliked ? Colors.red : Colors.grey,
                      ),
                      onPressed: () => _toggleDislike(index),
                      tooltip: 'Не нравится',
                    ),
                    IconButton(
                      icon: Icon(
                        isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                        color: isLiked ? Colors.green : Colors.grey,
                      ),
                      onPressed: () => _toggleLike(index),
                      tooltip: 'Нравится',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}