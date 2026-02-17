import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/streak_service.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // User profile data
  String _userName = 'Alakesh';
  String _userEmail = 'alakesh@example.com';
  String _joinDate = 'January 2024';

  // App settings
  bool _darkMode = false;
  bool _dailyReminders = true;
  bool _weeklyReports = false;
  bool _vibrationFeedback = true;

  // User achievements (now dynamic based on streaks)
  List<Map<String, dynamic>> _achievements = [];

  @override
  void initState() {
    super.initState();
    _updateAchievements();
  }

  void _updateAchievements() {
    _achievements = [
      {
        'icon': Icons.local_fire_department,
        'title': 'First Spark',
        'description': '3-day overall streak',
        'earned': StreakService().getLongestOverallStreak() >= 3,
        'date': StreakService().getLongestOverallStreak() >= 3 ? 'Earned' : '3 days needed',
        'color': Colors.orange,
      },
      {
        'icon': Icons.whatshot,
        'title': 'Week Warrior',
        'description': '7-day overall streak',
        'earned': StreakService().getLongestOverallStreak() >= 7,
        'date': StreakService().getLongestOverallStreak() >= 7 ? 'Earned' : '7 days needed',
        'color': Colors.deepOrange,
      },
      {
        'icon': Icons.stars,
        'title': 'Habit Master',
        'description': '21-day overall streak',
        'earned': StreakService().getLongestOverallStreak() >= 21,
        'date': StreakService().getLongestOverallStreak() >= 21 ? 'Earned' : '21 days needed',
        'color': Colors.amber,
      },
      {
        'icon': Icons.spa,
        'title': 'Zen Master',
        'description': '30-day meditation streak',
        'earned': StreakService().getLongestMeditationStreak() >= 30,
        'date': StreakService().getLongestMeditationStreak() >= 30 ? 'Earned' : '30 days needed',
        'color': Colors.purple,
      },
      {
        'icon': Icons.air,
        'title': 'Breathing Pro',
        'description': '14-day breathing streak',
        'earned': StreakService().getLongestBreathingStreak() >= 14,
        'date': StreakService().getLongestBreathingStreak() >= 14 ? 'Earned' : '14 days needed',
        'color': Colors.blue,
      },
      {
        'icon': Icons.edit_note,
        'title': 'Journal Devotee',
        'description': '14-day journal streak',
        'earned': StreakService().getLongestJournalStreak() >= 14,
        'date': StreakService().getLongestJournalStreak() >= 14 ? 'Earned' : '14 days needed',
        'color': Colors.green,
      },
      {
        'icon': Icons.emoji_emotions,
        'title': 'Mood Master',
        'description': '14-day mood streak',
        'earned': StreakService().getLongestMoodStreak() >= 14,
        'date': StreakService().getLongestMoodStreak() >= 14 ? 'Earned' : '14 days needed',
        'color': Colors.amber,
      },
    ];
  }

  void _editProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: _userName,
                ),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    setState(() {
                      _userName = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: _userEmail,
                ),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    setState(() {
                      _userEmail = value;
                    });
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackbar('Profile updated!');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    _showSnackbar('Data export feature coming soon!');
  }

  void _clearData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This will delete all your meditation, breathing, journal, and mood data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackbar('All data cleared (demo only)');
            },
            child: const Text(
              'Clear All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About MindHeal Pro'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'MindHeal Pro is your personal mental wellness companion. '
                    'Designed to help you build healthy habits for your mind.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'Features:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• Guided meditation sessions'),
              const Text('• Breathing exercises'),
              const Text('• Daily journaling'),
              const Text('• Mood tracking'),
              const SizedBox(height: 16),
              Text(
                'Created with ❤️ for better mental health',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Refresh achievements when building
    _updateAchievements();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with back button
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.grey.shade700),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Profile & Settings',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // User Profile Card
                Container(
                  padding: const EdgeInsets.all(20),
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
                      // Avatar and name
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.purple.shade400,
                                  Colors.purple.shade700,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _userName.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _editProfile,
                            child: Container(
                              padding: const EdgeInsets.all(6),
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
                              child: Icon(
                                Icons.edit,
                                size: 18,
                                color: Colors.purple.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Text(
                        _userName,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        _userEmail,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Member since $_joinDate',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Quick stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMiniStat('Meditation', '${StreakService().getTotalMeditationSessions()} ses', Icons.spa, Colors.purple),
                            _buildMiniStat('Breathing', '${StreakService().getTotalBreathingSessions()} ses', Icons.air, Colors.blue),
                            _buildMiniStat('Streak', '${StreakService().getOverallStreak()} days', Icons.local_fire_department, Colors.orange),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // STREAK SECTION
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade50, Colors.orange.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade200,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.local_fire_department,
                              color: Colors.orange.shade800,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Your Streaks & Progress',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Overall streak highlight
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.orange.shade400, Colors.deepOrange.shade500],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Overall Wellness Streak',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '${StreakService().getOverallStreak()}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'days',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Longest: ${StreakService().getLongestOverallStreak()} days',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                _getStreakEmoji(StreakService().getOverallStreak()),
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Individual streaks grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 2.8,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _buildStreakTile(
                            'Meditation',
                            StreakService().getMeditationStreak(),
                            StreakService().getLongestMeditationStreak(),
                            Icons.spa,
                            Colors.purple,
                          ),
                          _buildStreakTile(
                            'Breathing',
                            StreakService().getBreathingStreak(),
                            StreakService().getLongestBreathingStreak(),
                            Icons.air,
                            Colors.blue,
                          ),
                          _buildStreakTile(
                            'Journal',
                            StreakService().getJournalStreak(),
                            StreakService().getLongestJournalStreak(),
                            Icons.edit,
                            Colors.green,
                          ),
                          _buildStreakTile(
                            'Mood',
                            StreakService().getMoodStreak(),
                            StreakService().getLongestMoodStreak(),
                            Icons.emoji_emotions,
                            Colors.amber,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Motivational message
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.emoji_emotions,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _getMotivationalMessage(StreakService().getOverallStreak()),
                                style: TextStyle(
                                  color: Colors.orange.shade800,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Total Stats Section
                Container(
                  padding: const EdgeInsets.all(20),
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
                      Text(
                        'Total Activity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTotalStat(
                            'Meditation',
                            '${StreakService().getTotalMeditationSessions()}',
                            Icons.spa,
                            Colors.purple,
                          ),
                          _buildTotalStat(
                            'Breathing',
                            '${StreakService().getTotalBreathingSessions()}',
                            Icons.air,
                            Colors.blue,
                          ),
                          _buildTotalStat(
                            'Journal',
                            '${StreakService().getTotalJournalEntries()}',
                            Icons.edit,
                            Colors.green,
                          ),
                          _buildTotalStat(
                            'Mood',
                            '${StreakService().getTotalMoodEntries()}',
                            Icons.emoji_emotions,
                            Colors.amber,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // App Settings
                Container(
                  padding: const EdgeInsets.all(20),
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
                      Text(
                        'App Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildSettingSwitch(
                        'Dark Mode',
                        'Use dark theme',
                        _darkMode,
                        Icons.dark_mode,
                        Colors.grey.shade800,
                            (value) => setState(() => _darkMode = value),
                      ),

                      _buildSettingSwitch(
                        'Daily Reminders',
                        'Get daily practice reminders',
                        _dailyReminders,
                        Icons.notifications,
                        Colors.blue,
                            (value) => setState(() => _dailyReminders = value),
                      ),

                      _buildSettingSwitch(
                        'Weekly Reports',
                        'Receive weekly progress email',
                        _weeklyReports,
                        Icons.email,
                        Colors.green,
                            (value) => setState(() => _weeklyReports = value),
                      ),

                      _buildSettingSwitch(
                        'Vibration Feedback',
                        'Haptic feedback for interactions',
                        _vibrationFeedback,
                        Icons.vibration,
                        Colors.orange,
                            (value) => setState(() => _vibrationFeedback = value),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Achievements
                Container(
                  padding: const EdgeInsets.all(20),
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
                            'Achievements',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          Text(
                            '${_achievements.where((a) => a['earned'] == true).length}/${_achievements.length}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _achievements.length,
                          itemBuilder: (context, index) {
                            final achievement = _achievements[index];
                            return _buildAchievementCard(achievement);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Data Management
                Container(
                  padding: const EdgeInsets.all(20),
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
                      Text(
                        'Data Management',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildDataOption(
                        'Export Data',
                        'Download your data as CSV',
                        Icons.download,
                        Colors.blue,
                        _exportData,
                      ),

                      _buildDataOption(
                        'Clear All Data',
                        'Delete all app data',
                        Icons.delete,
                        Colors.red,
                        _clearData,
                      ),

                      _buildDataOption(
                        'About MindHeal Pro',
                        'App information and version',
                        Icons.info,
                        Colors.grey,
                        _showAboutDialog,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Log out button
                Center(
                  child: OutlinedButton(
                    onPressed: () {
                      // Show confirmation dialog
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Log Out'),
                          content: const Text('Are you sure you want to log out?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context); // Close dialog
                                
                                // Show loading indicator
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );

                                try {
                                  // Clear JWT token and any stored auth data
                                  await AuthService.logout();
                                  
                                  if (!context.mounted) return;
                                  
                                  // Close loading dialog
                                  Navigator.pop(context);
                                  
                                  // Navigate to login screen and clear all previous routes
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                                    (route) => false,
                                  );

                                  // Show success message
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Logged out successfully'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  
                                  // Close loading dialog
                                  Navigator.pop(context);
                                  
                                  // Show error message
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Error logging out: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Log Out'),
                            ),
                          ],
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'LOG OUT',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingSwitch(String title, String subtitle, bool value, IconData icon, Color color, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }

  Widget _buildStreakTile(String label, int current, int longest, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                Text(
                  '$current days',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  'Best: $longest',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: achievement['earned']
            ? (achievement['color'] as Color).withOpacity(0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: achievement['earned']
              ? (achievement['color'] as Color).withOpacity(0.3)
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: achievement['earned']
                      ? (achievement['color'] as Color).withOpacity(0.2)
                      : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  achievement['icon'] as IconData,
                  size: 16,
                  color: achievement['earned']
                      ? achievement['color'] as Color
                      : Colors.grey.shade400,
                ),
              ),
              const Spacer(),
              if (achievement['earned'] == true)
                const Icon(Icons.check_circle, size: 16, color: Colors.green),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            achievement['title'] as String,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: achievement['earned'] == true
                  ? Colors.grey.shade800
                  : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            achievement['date'] as String,
            style: TextStyle(
              fontSize: 10,
              color: achievement['earned'] == true
                  ? achievement['color'] as Color
                  : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataOption(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStreakEmoji(int streak) {
    if (streak == 0) return "🌱";
    if (streak < 3) return "🔥";
    if (streak < 7) return "⚡";
    if (streak < 14) return "🚀";
    if (streak < 30) return "💫";
    if (streak < 60) return "🏆";
    return "👑";
  }

  String _getMotivationalMessage(int streak) {
    if (streak == 0) return "Start your journey today! 🌱";
    if (streak == 1) return "Great start! Come back tomorrow! 🌟";
    if (streak <= 3) return "Building a habit! Keep going! 💪";
    if (streak <= 7) return "One week strong! Amazing! 🔥";
    if (streak <= 14) return "Two weeks! You're on fire! 🚀";
    if (streak <= 30) return "One month! Incredible dedication! 🌟";
    if (streak <= 60) return "Two months! You're a champion! 🏆";
    if (streak <= 90) return "Three months! Unstoppable! 💫";
    return "Legendary streak! You're inspiring! 👑";
  }
}