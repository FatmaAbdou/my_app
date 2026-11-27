
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:my_app/validators.dart';
import '../services/presence_service.dart';

class SignUpScreen extends StatefulWidget {
  final ValueChanged<String> onContinue;

  const SignUpScreen({
    super.key,
    required this.onContinue,
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _genreController = TextEditingController();

  final String _email =
      FirebaseAuth.instance.currentUser?.email ?? '';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in again.'),
        ),
      );
      return;
    }

    final id = user.uid;
    final name = _nameController.text.trim();

    // Save the reader's profile in Firestore.
    // The document ID is the user's Firebase Authentication UID.
    FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .set({
      'userId': id,
      'name': name,
      'email': user.email,
      'phone': _phoneController.text.trim(),
      'favoriteGenre': _genreController.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }).catchError((error) {
      debugPrint('Error saving profile: $error');
    });

    // Start the user's online presence in Realtime Database.
    await PresenceService.start();

    // Navigate to the next screen.
    widget.onContinue(name);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    Icons.auto_stories_rounded,
                    size: 38,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Your Reading Journey Begins Here',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Tell us a little about yourself and the stories you love.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),

                // Name
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),

                // Email from Firebase Authentication
                TextFormField(
                  initialValue: _email,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: Validators.validatePhone,
                ),
                const SizedBox(height: 16),

                // Favorite book genre
                TextFormField(
                  controller: _genreController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Favorite Book Genre',
                    hintText: 'e.g. Fantasy, Mystery, Gothic Fiction',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.bookmark_outline),
                  ),
                  validator: Validators.validateGenre,
                ),
                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
