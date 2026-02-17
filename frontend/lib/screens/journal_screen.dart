import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/journal_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  // Journal entry management
  final TextEditingController _journalController = TextEditingController();
  final List<Map<String, dynamic>> _journalEntries = [];
  
  // STEP 1 — Add editing state variable
  int? _editingId; // Track if we're editing an entry

  // FIX 2: Add ScrollController
  final ScrollController _scrollController = ScrollController();

  // Improvement 1 — Loading state to prevent double-tap
  bool _isSaving = false;

  // Mood selection
  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😊', 'label': 'Happy', 'color': Colors.amber},
    {'emoji': '😌', 'label': 'Calm', 'color': Colors.blue},
    {'emoji': '😔', 'label': 'Sad', 'color': Colors.indigo},
    {'emoji': '😡', 'label': 'Angry', 'color': Colors.red},
    {'emoji': '😰', 'label': 'Anxious', 'color': Colors.orange},
    {'emoji': '😴', 'label': 'Tired', 'color': Colors.purple},
  ];

  String _selectedMood = '😊';
  Color _selectedMoodColor = Colors.amber;
  String _selectedMoodLabel = 'Happy';

  // Search and filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadEntriesFromBackend();
  }

  // FIX 4: Add dispose method to prevent memory leaks
  @override
  void dispose() {
    _journalController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadEntriesFromBackend() async {
    try {
      final entries = await JournalService.getEntries();
      if (!mounted) return;
      
      setState(() {
        _journalEntries.clear();
        _journalEntries.addAll(entries.map((entry) {
          // Find matching mood based on label
          final moodOption = _moods.firstWhere(
            (m) => m['label'] == entry['mood'],
            orElse: () => _moods[0], // Default to Happy
          );
          
          return {
            'id': entry['id'],
            // FIX 3: Prevent crash on invalid date
            'date': DateTime.tryParse(entry['createdAt'] ?? '') ?? DateTime.now(),
            'text': entry['content'],
            'mood': moodOption['emoji'],
            'moodColor': moodOption['color'],
            'moodLabel': moodOption['label'],
          };
        }).toList());
        
        // Sort by date descending (newest first)
        _journalEntries.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
      });
    } catch (e) {
      if (mounted) {
        _showSnackbar('Failed to load entries: $e');
      }
    }
  }

  void _loadSampleEntries() {
    setState(() {
      _journalEntries.addAll([
        {
          'id': 1,
          'date': DateTime.now().subtract(const Duration(days: 1)),
          'text': 'Had a great meditation session today. Feeling more centered and focused.',
          'mood': '😌',
          'moodColor': Colors.blue,
          'moodLabel': 'Calm',
        },
        {
          'id': 2,
          'date': DateTime.now().subtract(const Duration(days: 3)),
          'text': 'Work was stressful but breathing exercises helped me calm down.',
          'mood': '😰',
          'moodColor': Colors.orange,
          'moodLabel': 'Anxious',
        },
        {
          'id': 3,
          'date': DateTime.now().subtract(const Duration(days: 5)),
          'text': 'Spent quality time with family. Feeling grateful and happy.',
          'mood': '😊',
          'moodColor': Colors.amber,
          'moodLabel': 'Happy',
        },
      ]);
    });
  }

  Future<void> _saveEntry() async {
    // Improvement 2 — Close keyboard
    FocusScope.of(context).unfocus();
    
    // Improvement 1 — Prevent double-tap
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final text = _journalController.text.trim();

    if (text.isEmpty) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Write something first")),
      );
      return;
    }

    try {
      bool success;

      // FIX 1: Store this before setState resets it
      final wasEditing = _editingId != null;

      if (_editingId != null) {
        success = await JournalService.updateEntry(
          _editingId!,
          text,
          mood: _selectedMoodLabel,
        );
      } else {
        success = await JournalService.addEntry(
          text,
          mood: _selectedMoodLabel,
        );
      }

      if (!mounted) return;

      if (success) {
        // Reload entries from backend to get the latest data
        await _loadEntriesFromBackend();
        
        // FIX 1: Use wasEditing variable for correct message
        setState(() {
          _journalController.clear();
          _selectedMood = '😊';
          _selectedMoodColor = Colors.amber;
          _selectedMoodLabel = 'Happy';
          _editingId = null; // Clear editing mode
          _isSaving = false; // Reset saving state
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wasEditing ? "Journal updated ✅" : "Journal saved ✅"),
          ),
        );
      } else {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to save journal")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> _deleteEntry(int id) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final success = await JournalService.deleteEntry(id);
      
      if (!mounted) return;
      
      Navigator.pop(context); // Remove loading indicator

      if (success) {
        setState(() {
          _journalEntries.removeWhere((entry) => entry['id'] == id);
          // If we were editing this entry, clear editing mode
          if (_editingId == id) {
            _journalController.clear();
            _selectedMood = '😊';
            _selectedMoodColor = Colors.amber;
            _selectedMoodLabel = 'Happy';
            _editingId = null;
          }
        });
        _showSnackbar('Entry deleted');
      } else {
        _showSnackbar('Failed to delete entry');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Remove loading indicator
      _showSnackbar('Error: $e');
    }
  }

  // STEP 2 — Fix Edit Function
  Future<void> _editEntry(Map<String, dynamic> entry) async {
    _journalController.text = entry['text'];

    setState(() {
      _selectedMood = entry['mood'];
      _selectedMoodColor = entry['moodColor'];
      _selectedMoodLabel = entry['moodLabel'];
      _editingId = entry['id'];   // VERY IMPORTANT
    });

    // FIX 2: Scroll to top properly using ScrollController
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );

    _showSnackbar('Editing entry...');
  }

  // Cancel edit mode
  void _cancelEdit() {
    setState(() {
      _journalController.clear();
      _selectedMood = '😊';
      _selectedMoodColor = Colors.amber;
      _selectedMoodLabel = 'Happy';
      _editingId = null;
    });
    _showSnackbar('Edit cancelled');
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredEntries() {
    if (_searchQuery.isEmpty) {
      return _journalEntries;
    }

    return _journalEntries.where((entry) {
      final text = entry['text'].toLowerCase();
      final mood = entry['mood'];
      final moodLabel = entry['moodLabel'].toLowerCase();
      final date = DateFormat('MMM dd, yyyy').format(entry['date']).toLowerCase();

      return text.contains(_searchQuery.toLowerCase()) ||
          mood.contains(_searchQuery) ||
          moodLabel.contains(_searchQuery.toLowerCase()) ||
          date.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _clearAllEntries() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Entries?'),
        content: const Text('This will delete all your journal entries. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Delete all entries one by one (or implement bulk delete in service)
      for (var entry in _journalEntries) {
        await JournalService.deleteEntry(entry['id']);
      }
      
      if (!mounted) return;
      
      Navigator.pop(context); // Remove loading indicator
      
      setState(() {
        _journalEntries.clear();
        _journalController.clear();
        _selectedMood = '😊';
        _selectedMoodColor = Colors.amber;
        _selectedMoodLabel = 'Happy';
        _editingId = null;
      });
      
      _showSnackbar('All entries cleared');
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Remove loading indicator
      _showSnackbar('Error clearing entries: $e');
    }
  }

  void _exportEntries() {
    // In a real app, this would export to a file
    _showSnackbar('Export feature coming soon!');
  }

  @override
  Widget build(BuildContext context) {
    final filteredEntries = _getFilteredEntries();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.grey.shade700),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'My Journal',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.help_outline, color: Colors.grey.shade600),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Journaling Tips'),
                          content: const Text(
                            '• Write freely without judgment\n'
                                '• Note how you feel before/after writing\n'
                                '• Be honest with yourself\n'
                                '• Write regularly for best results\n'
                                '• Review past entries to see progress',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Got it'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                // FIX 2: Attach the ScrollController
                controller: _scrollController,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // New Entry Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _editingId == null ? 'New Entry' : 'Edit Entry',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                if (_editingId != null)
                                  TextButton.icon(
                                    onPressed: _cancelEdit,
                                    icon: const Icon(Icons.close, size: 18),
                                    label: const Text('Cancel'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.grey.shade600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Mood selector
                            Text(
                              'How are you feeling?',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _moods.map((mood) {
                                  bool isSelected = _selectedMood == mood['emoji'];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedMood = mood['emoji'];
                                        _selectedMoodColor = mood['color'];
                                        _selectedMoodLabel = mood['label'];
                                      });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 12),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isSelected ? mood['color'].withOpacity(0.1) : Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(50),
                                        border: Border.all(
                                          color: isSelected ? mood['color'] : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            mood['emoji'],
                                            style: const TextStyle(fontSize: 20),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            mood['label'],
                                            style: TextStyle(
                                              color: isSelected ? mood['color'] : Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Journal text field
                            TextField(
                              controller: _journalController,
                              maxLines: 6,
                              decoration: InputDecoration(
                                hintText: 'Write your thoughts here...',
                                hintStyle: TextStyle(color: Colors.grey.shade500),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Save button - UPDATED with the new onPressed logic
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _isSaving ? null : _saveEntry,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _selectedMoodColor,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: _isSaving
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : Text(
                                            _editingId == null ? 'SAVE ENTRY' : 'UPDATE ENTRY',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Search and filter bar
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value;
                                      });
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Search entries...',
                                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                PopupMenuButton<String>(
                                  icon: Icon(Icons.more_vert, color: Colors.grey.shade700),
                                  onSelected: (value) {
                                    if (value == 'clear') {
                                      _clearAllEntries();
                                    } else if (value == 'export') {
                                      _exportEntries();
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'export',
                                      child: Row(
                                        children: [
                                          Icon(Icons.download, size: 20),
                                          SizedBox(width: 8),
                                          Text('Export Entries'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'clear',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.delete, size: 20, color: Colors.red),
                                          const SizedBox(width: 8),
                                          Text('Clear All', style: TextStyle(color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Past Entries (${filteredEntries.length})',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                if (_searchQuery.isNotEmpty)
                                  TextButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                    child: const Text('Clear Search', style: TextStyle(color: Colors.blue)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Journal entries list
                      if (filteredEntries.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(Icons.edit_note, size: 80, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isEmpty
                                    ? 'No journal entries yet'
                                    : 'No entries found for "$_searchQuery"',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              if (_searchQuery.isEmpty)
                                Text(
                                  'Write your first entry above!',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: filteredEntries.map((entry) {
                            return _buildJournalEntryCard(entry);
                          }).toList(),
                        ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJournalEntryCard(Map<String, dynamic> entry) {
    final isEditing = _editingId == entry['id'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isEditing ? Border.all(color: entry['moodColor'], width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          // Entry header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: entry['moodColor'].withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      entry['mood'],
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('MMM dd, yyyy').format(entry['date']),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      Text(
                        DateFormat('hh:mm a').format(entry['date']),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isEditing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: entry['moodColor'],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'EDITING',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: Colors.grey.shade600, size: 20),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editEntry(entry);
                      } else if (value == 'delete') {
                        _deleteEntry(entry['id']);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete, size: 18, color: Colors.red),
                            const SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Entry content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              entry['text'],
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade800,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}