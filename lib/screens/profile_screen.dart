
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/presence_service.dart';
import 'sensor_lab_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    // Check that a user is signed in before accessing their UID.
    if (user == null) {
      loaded = true;
      return;
    }

    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(
      (snapshot) {
        if (!mounted) return;

        setState(() {
          profile = snapshot.data();
          loaded = true;
        });
      },
      onError: (error) {
        debugPrint('Error loading profile: $error');

        if (!mounted) return;

        setState(() {
          loaded = true;
        });
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _signOut() async {
    await PresenceService.stop();
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sensors),
            tooltip: 'Sensor Lab',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SensorLabScreen(),
                ),
              );
            },
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: SafeArea(
        child: !loaded
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : FirebaseAuth.instance.currentUser == null
                ? const Center(
                    child: Text('Please log in to view your profile.'),
                  )
                : profile == null
                    ? const Center(
                        child: Text('No profile yet'),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: CircleAvatar(
                                radius: 40,
                                child: Icon(
                                  Icons.person,
                                  size: 45,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            _buildProfileField(
                              'Name',
                              profile!['name'],
                            ),
                            _buildProfileField(
                              'Email',
                              profile!['email'],
                            ),
                            _buildProfileField(
                              'Phone Number',
                              profile!['phone'],
                            ),
                            _buildProfileField(
                              'Favorite Book Genre',
                              profile!['favoriteGenre'],
                            ),
                            _buildProfileField(
                              'User ID',
                              profile!['userId'],
                            ),
                            _buildProfileField(
                              'Created At',
                              _formatDate(profile!['createdAt']),
                            ),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _buildProfileField(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value?.toString() ?? 'Not available',
            style: const TextStyle(fontSize: 16),
          ),
          const Divider(),
        ],
      ),
    );
  }

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toString();
    }

    return 'Not available';
  }
}
