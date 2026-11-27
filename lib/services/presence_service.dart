
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class PresenceService {
  static StreamSubscription<DatabaseEvent>? _connectionSubscription;
  static DatabaseReference? _statusRef;

  static Map<String, dynamic> _status(String state) {
    return {
      'state': state,
      'lastSeen': ServerValue.timestamp,
    };
  }

  // Start listening for the database connection.
  static Future<void> start() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // Avoid creating duplicate listeners.
    await _connectionSubscription?.cancel();

    final statusRef =
        FirebaseDatabase.instance.ref('status/${user.uid}');

    _statusRef = statusRef;

    final connectedRef =
        FirebaseDatabase.instance.ref('.info/connected');

    _connectionSubscription = connectedRef.onValue.listen((event) async {
      final connected = event.snapshot.value == true;

      if (!connected) return;

      try {
        // Register the offline operation FIRST.
        await statusRef.onDisconnect().set(_status('offline'));

        // Only after registering onDisconnect, mark the user online.
        await setOnline();
      } catch (error) {
        debugPrint('Presence connection error: $error');
      }
    });
  }

  // Mark the current user as online.
  static Future<void> setOnline() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final ref = _statusRef ??
        FirebaseDatabase.instance.ref('status/${user.uid}');

    _statusRef = ref;

    try {
      await ref.set(_status('online'));
    } catch (error) {
      debugPrint('Error setting online status: $error');
    }
  }

  // Mark the current user as offline.
  static Future<void> setOffline() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final ref = _statusRef ??
        FirebaseDatabase.instance.ref('status/${user.uid}');

    _statusRef = ref;

    try {
      await ref.set(_status('offline'));
    } catch (error) {
      debugPrint('Error setting offline status: $error');
    }
  }

  // Stop listening, cancel the pending disconnect operation,
  // and mark the user offline before signing out.
  static Future<void> stop() async {
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    final ref = _statusRef;

    if (ref == null) return;

    try {
      await ref.onDisconnect().cancel();
      await ref.set(_status('offline'));
    } catch (error) {
      debugPrint('Error stopping presence: $error');
    }

    _statusRef = null;
  }
}
