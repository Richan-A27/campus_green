import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);
  final _formKey = GlobalKey<FormState>();
  String? dorm, major;
  double? lat, lng;  // For campus location

  Future<void> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account != null) {
        final AuthService authService = AuthService();
        await authService.signInWithGoogle(account);
        // Post-sign-in quiz
        _showQuiz();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign-in failed: $e')));
    }
  }

  void _showQuiz() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Quick Setup'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Dorm/Hall'),
                onSaved: (v) => dorm = v,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Major'),
                onSaved: (v) => major = v,
              ),
              // Google Maps picker stub (integrate full map in expansion)
              ElevatedButton(
                onPressed: () {
                  // TODO: Open Google Maps picker for lat/lng
                  lat = 37.7749; lng = -122.4194;  // Default campus
                },
                child: Text('Pick Campus Location'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _formKey.currentState?.save();
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .update({'dorm': dorm, 'major': major, 'location': GeoPoint(lat!, lng!)});
              Navigator.pop(context);
            },
            child: Text('Save & Start'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco, size: 100, color: Colors.green),
            SizedBox(height: 20),
            Text('Welcome to Campus Green!', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _signInWithGoogle,
              icon: Icon(Icons.login),
              label: Text('Sign in with Google (Campus Email)'),
            ),
          ],
        ),
      ),
    );
  }
}