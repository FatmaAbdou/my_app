
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import '../data/last_seen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Buddies'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Could not load readers. Please try again.',
              ),
            );
          }

          final readers = snapshot.data?.docs ?? [];

          if (readers.isEmpty) {
            return const Center(
              child: Text(
                'No readers have joined Book Nook yet.',
              ),
            );
          }

          final currentUserId =
              FirebaseAuth.instance.currentUser?.uid;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: readers.length,
            itemBuilder: (context, index) {
              final reader = readers[index];

              return ReaderStatusTile(
                userId: reader.id,
                reader: reader.data(),
                isCurrentUser: reader.id == currentUserId,
              );
            },
          );
        },
      ),
    );
  }
}

class ReaderStatusTile extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> reader;
  final bool isCurrentUser;

  const ReaderStatusTile({
    super.key,
    required this.userId,
    required this.reader,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    final name = reader['name']?.toString() ?? 'Reader';
    final email = reader['email']?.toString() ?? '';
    final genre =
        reader['favoriteGenre']?.toString() ?? 'Not specified';

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      child: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref('status/$userId')
            .onValue,
        builder: (context, snapshot) {
          final statusData = snapshot.data?.snapshot.value;

          String state = 'offline';
          int? lastSeen;

          if (statusData is Map) {
            state =
                statusData['state']?.toString() ?? 'offline';

            final timestamp = statusData['lastSeen'];

            if (timestamp is num) {
              lastSeen = timestamp.toInt();
            }
          }

          final isOnline = state == 'online';

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),

            leading: CircleAvatar(
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                color: Theme.of(context)
                    .colorScheme
                    .onPrimaryContainer,
              ),
            ),

            title: Text(
              '$name${isCurrentUser ? ' (you)' : ''}',
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 4),

                Text(
                  'Favorite genre: $genre',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                // Online / last seen status.
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: isOnline
                          ? Colors.green
                          : Colors.grey,
                    ),
                    const SizedBox(width: 6),

                    Flexible(
                      child: Text(
                        isOnline
                            ? 'Online'
                            : 'Last seen ${lastSeenText(lastSeen)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isOnline
                              ? Colors.green
                              : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                if (snapshot.hasError)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Could not load presence status.',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
