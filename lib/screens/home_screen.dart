import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:confetti/confetti.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final ConfettiController _confettiController = ConfettiController(duration: Duration(seconds: 2));
  List<Goal> dailyGoals = [];  // Fetch from Firestore

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadGoals();
  }

  void _loadGoals() {
    FirebaseFirestore.instance
        .collection('goals')
        .where('type', isEqualTo: 'daily')
        .snapshots()
        .listen((snapshot) {
      setState(() {
        dailyGoals = snapshot.docs.map((doc) => Goal.fromFirestore(doc)).toList();
      });
    });
  }

  void _completeGoal(Goal goal) {
    // Simulate point award (real: call Cloud Function)
    FirebaseFirestore.instance.collection('goals').doc(goal.id).update({'completed': true});
    _confettiController.play();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('+10 Points! 🌿')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Campus Green'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.home), text: 'Home'),
            Tab(icon: Icon(Icons.list), text: 'Goals'),
            Tab(icon: Icon(Icons.leaderboard), text: 'Leaderboard'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Home Tab: Progress Bar + Quick Goals
          Column(
            children: [
              // Progress Bar (Weekly %)
              Container(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(value: 75, color: Colors.green, radius: 60),
                      PieChartSectionData(value: 25, color: Colors.grey, radius: 60),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: dailyGoals.length,
                  itemBuilder: (context, index) {
                    final goal = dailyGoals[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.eco),
                        title: Text(goal.task),
                        trailing: Checkbox(
                          value: goal.completed,
                          onChanged: (_) => _completeGoal(goal),
                        ),
                        onTap: () => _showPhotoUpload(goal),  // Optional photo
                      ),
                    );
                  },
                ),
              ),
              ConfettiWidget(confettiController: _confettiController),
            ],
          ),
          // Goals Tab: Segmented by Daily/Weekly/Monthly
          DefaultTabController(
            length: 3,
            child: Scaffold(
              body: TabBarView(
                children: [
                  _buildGoalsList('daily'),
                  _buildGoalsList('weekly'),
                  _buildGoalsList('monthly'),
                ],
              ),
            ),
          ),
          // Leaderboard Tab
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').orderBy('points', descending: true).limit(10).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  final user = snapshot.data!.docs[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(user['name']),
                    trailing: Text('${user['points']} pts'),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsList(String type) {
    // Similar to dailyGoals list, filtered by type
    return ListView(children: []);  // Placeholder
  }

  void _showPhotoUpload(Goal goal) {
    // Use image_picker for upload to Firebase Storage
    // TODO: Integrate
  }
}