
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

bool isAnonymousUser() {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    return user.isAnonymous;
  }
  return true;
}

String getID() => DateFormat('d.M.y-kk:mm:ss').format(DateTime.now());

String userId() => FirebaseAuth.instance.currentUser!.email.toString();

bool isOwner() {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null && !isAnonymousUser()) {
    final email = user.email;
    if (email != null) {
      return email == "sujithnaidu03@gmail.com" ||
          email == "sujithnimmala03@gmail.com";
    }
  }
  return false;
}
