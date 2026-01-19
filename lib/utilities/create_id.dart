import 'dart:math';

String generateCustomUserId() {
  final now = DateTime.now();
  final random = Random();
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  // Format timestamp
  final timestamp = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

  // Add 3 random characters
  final randomPart = List.generate(3, (index) => chars[random.nextInt(chars.length)]).join();

  return 'USR$timestamp$randomPart';
}