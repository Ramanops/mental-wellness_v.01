import 'package:flutter/material.dart';
import 'dart:async';
import '../services/streak_service.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  // Timer variables
  int _selectedDuration = 300; // 5 minutes in seconds (default)
  int _secondsRemaining = 300;
  bool _isMeditating = false;
  Timer? _timer;

  // Duration options in minutes
  final List<int> _durationOptions = [1, 3, 5, 10, 15];

  // Background colors for different states
  final List<Color> _calmColors = [
    Color(0xFF667EEA),
    Color(0xFF764BA2),
    Color(0xFF6A11CB),
    Color(0xFF2575FC),
  ];
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    // Cycle through calm colors every 10 seconds
    Timer.periodic(Duration(seconds: 10), (timer) {
      if (_isMeditating) {
        setState(() {
          _colorIndex = (_colorIndex + 1) % _calmColors.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startMeditation() {
    setState(() {
      _isMeditating = true;
      _secondsRemaining = _selectedDuration;
    });

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _timer?.cancel();
          _isMeditating = false;
          _showCompletionDialog();
        }
      });
    });
  }

  void _pauseMeditation() {
    setState(() {
      _isMeditating = false;
    });
    _timer?.cancel();
  }

  void _resetMeditation() {
    setState(() {
      _isMeditating = false;
      _secondsRemaining = _selectedDuration;
    });
    _timer?.cancel();
  }

  void _setDuration(int minutes) {
    setState(() {
      _selectedDuration = minutes * 60;
      if (!_isMeditating) {
        _secondsRemaining = _selectedDuration;
      }
    });
  }

// In _showCompletionDialog() method
  void _showCompletionDialog() {
    // Update meditation streak
    StreakService().updateStreak('meditation');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("🎉 Meditation Complete!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("You've completed ${_selectedDuration ~/ 60} minutes."),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade50, Colors.purple.shade100],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.local_fire_department,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meditation Streak',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${StreakService().getMeditationStreak()} days in a row',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        Text(
                          'Longest: ${StreakService().getLongestMeditationStreak()} days',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.purple.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Total sessions: ${StreakService().getTotalMeditationSessions()}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Continue"),
          ),
        ],
      ),
    );
  }
  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  double _getProgress() {
    return (_selectedDuration - _secondsRemaining) / _selectedDuration;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: Duration(seconds: 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _calmColors[_colorIndex],
              _calmColors[(_colorIndex + 1) % _calmColors.length],
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView( // ✅ FIX: Added SingleChildScrollView
            child: Column(
              children: [
                // Back button and title
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 16),
                      Text(
                        'Guided Meditation',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Main content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20),

                      // Timer display
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Progress circle
                          SizedBox(
                            width: 280,
                            height: 280,
                            child: CircularProgressIndicator(
                              value: _getProgress(),
                              strokeWidth: 8,
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),

                          // Timer text
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _formatTime(_secondsRemaining),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w300,
                                  fontFamily: 'Monospace',
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                _isMeditating ? 'Breathe deeply...' : 'Ready to begin',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 40),

                      // Duration selector (only when not meditating)
                      if (!_isMeditating) ...[
                        Text(
                          'Select Duration',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _durationOptions.map((minutes) {
                              bool isSelected = minutes == (_selectedDuration ~/ 60);
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: ChoiceChip(
                                  label: Text('$minutes min'),
                                  selected: isSelected,
                                  onSelected: (_) => _setDuration(minutes),
                                  selectedColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: isSelected ? _calmColors[_colorIndex] : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 40),
                      ],

                      // Control buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!_isMeditating && _secondsRemaining != _selectedDuration)
                            IconButton(
                              icon: Icon(Icons.refresh, size: 32),
                              color: Colors.white,
                              onPressed: _resetMeditation,
                            ),

                          SizedBox(width: 40),

                          // Main start/pause button
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(
                                _isMeditating ? Icons.pause : Icons.play_arrow,
                                size: 40,
                              ),
                              color: _calmColors[_colorIndex],
                              onPressed: () {
                                if (_isMeditating) {
                                  _pauseMeditation();
                                } else {
                                  _startMeditation();
                                }
                              },
                            ),
                          ),

                          SizedBox(width: 40),

                          if (_isMeditating)
                            IconButton(
                              icon: Icon(Icons.stop, size: 32),
                              color: Colors.white,
                              onPressed: _resetMeditation,
                            ),
                        ],
                      ),

                      SizedBox(height: 30),

                      // Meditation tips
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb_outline, color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Meditation Tips',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Find a comfortable position. Focus on your breath. '
                                  'If your mind wanders, gently bring it back.',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 30),

                      // Bottom stats
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(Icons.timer, 'Today', '15 min'),
                            _buildStatItem(Icons.calendar_today, 'This Week', '1.5 hrs'),
                            _buildStatItem(Icons.star, 'Streak', '7 days'),
                          ],
                        ),
                      ),

                      SizedBox(height: 50), // Extra space for scrolling
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.7), size: 24),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}