// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(FlashcardsApp());
}

class Flashcard {
  final String id;
  final String question;
  final String answer;
  bool learned;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    this.learned = false,
  });
}

class FlashcardsApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Flashcards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: FlashcardsHomePage(),
    );
  }
}

class FlashcardsHomePage extends StatefulWidget {
  @override
  _FlashcardsHomePageState createState() => _FlashcardsHomePageState();
}

class _FlashcardsHomePageState extends State<FlashcardsHomePage> {
  // make list key reassignable
  GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Flashcard> _items = [];

  final List<Flashcard> _sampleSetsInit = [
    Flashcard(id: UniqueKey().toString(), question: 'What is Flutter?', answer: 'UI toolkit from Google for building natively compiled apps.'),
    Flashcard(id: UniqueKey().toString(), question: 'Stateful vs Stateless?', answer: 'Stateful has mutable state; Stateless does not.'),
    Flashcard(id: UniqueKey().toString(), question: 'What is a Widget?', answer: 'A description of part of a UI.'),
    Flashcard(id: UniqueKey().toString(), question: 'Dart language?', answer: 'Programming language used by Flutter.'),
    Flashcard(id: UniqueKey().toString(), question: 'Hot reload?', answer: 'Quick code-to-app feedback during development.'),
    Flashcard(id: UniqueKey().toString(), question: 'Pubspec.yaml?', answer: 'Project configuration file for Flutter/Dart.'),
    Flashcard(id: UniqueKey().toString(), question: 'BuildContext?', answer: 'Handle to location of a widget in the widget tree.'),
    Flashcard(id: UniqueKey().toString(), question: 'Async in Dart?', answer: 'Use Future and async/await.'),
    Flashcard(id: UniqueKey().toString(), question: 'Keys?', answer: 'Unique identifiers for widgets to preserve state.'),
    Flashcard(id: UniqueKey().toString(), question: 'Navigator?', answer: 'Manages a stack of pages/routes.'),
  ];

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialSet();
  }

  void _loadInitialSet() {
    // start with subset of sample set
    _items = List<Flashcard>.from(_sampleSetsInit.take(6));
    // insert items into AnimatedList after frame so AnimatedListState exists
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (int i = 0; i < _items.length; i++) {
        _listKey.currentState?.insertItem(i, duration: Duration(milliseconds: 200));
      }
    });
  }

  Future<void> _refreshSet() async {
    setState(() => _loading = true);
    await Future.delayed(Duration(milliseconds: 600));

    // prepare new shuffled items (create new ids)
    final shuffled = List<Flashcard>.from(_sampleSetsInit);
    shuffled.shuffle();
    final newItems = shuffled.take(6).map((f) => Flashcard(id: UniqueKey().toString(), question: f.question, answer: f.answer)).toList();

    // Recreate AnimatedList by assigning a new key (simpler than animating every removal)
    setState(() {
      _items = newItems;
      _listKey = GlobalKey<AnimatedListState>();
    });

    // Insert items into the new AnimatedList
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (int i = 0; i < _items.length; i++) {
        _listKey.currentState?.insertItem(i, duration: Duration(milliseconds: 200));
      }
    });

    setState(() => _loading = false);
  }

  int get _learnedCount => _items.where((e) => e.learned).length;

  void _markLearnedById(String id) {
    final i = _items.indexWhere((c) => c.id == id);
    if (i != -1) {
      setState(() => _items[i].learned = true);
    }
  }

  void _removeItemAnimatedById(String id) {
    final index = _items.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final removedItem = _items.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
          (context, animation) => SizeTransition(
        sizeFactor: animation,
        child: _buildCard(removedItem),
      ),
      duration: Duration(milliseconds: 300),
    );
  }

  void _addNewItem(Flashcard item) {
    final insertIndex = 0;
    _items.insert(insertIndex, item);
    _listKey.currentState?.insertItem(insertIndex, duration: Duration(milliseconds: 350));
  }

  Widget _buildCard(Flashcard card) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: Dismissible(
        key: ValueKey(card.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: EdgeInsets.only(right: 20),
          decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.check, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          // find current index safely
          final currentIndex = _items.indexWhere((c) => c.id == card.id);
          if (currentIndex == -1) return false;
          setState(() => _items[currentIndex].learned = true);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Marked as learned')));
          _removeItemAnimatedById(card.id);
          return false;
        },
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Row(
              children: [
                Expanded(child: Text(card.question, style: TextStyle(fontWeight: FontWeight.w600))),
                if (card.learned)
                  Container(
                    margin: EdgeInsets.only(left: 8),
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green[100], borderRadius: BorderRadius.circular(12)),
                    child: Text('Learned', style: TextStyle(fontSize: 12, color: Colors.green[900])),
                  ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                child: Align(alignment: Alignment.centerLeft, child: Text(card.answer)),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qCtrl, decoration: InputDecoration(labelText: 'Question')),
            TextField(controller: aCtrl, decoration: InputDecoration(labelText: 'Answer')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final q = qCtrl.text.trim();
              final a = aCtrl.text.trim();
              if (q.isNotEmpty && a.isNotEmpty) {
                final newCard = Flashcard(id: UniqueKey().toString(), question: q, answer: a);
                Navigator.of(ctx).pop();
                _addNewItem(newCard);
              }
            },
            child: Text('Add'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: Icon(Icons.add),
        tooltip: 'Add new question',
      ),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 80,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.only(left: 16, bottom: 16),
                  title: Text('${_learnedCount} of ${_items.length} learned'),
                ),
              ),
            ];
          },
          body: RefreshIndicator(
            onRefresh: _refreshSet,
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) {
                if (index < 0 || index >= _items.length) return SizedBox.shrink();
                final item = _items[index];
                return SizeTransition(
                  sizeFactor: animation,
                  child: _buildCard(item),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
