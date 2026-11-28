
String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) {
    return 'never seen';
  }

  final currentTime = now ?? DateTime.now();
  final lastSeen = DateTime.fromMillisecondsSinceEpoch(millis);

  final difference = currentTime.difference(lastSeen);

  if (difference.isNegative || difference.inMinutes < 1) {
    return 'just now';
  }

  if (difference.inHours < 1) {
    return '${difference.inMinutes} min ago';
  }

  if (difference.inDays < 1) {
    return '${difference.inHours} h ago';
  }

  return '${difference.inDays} d ago';
}

