// lib/services/email_service.dart
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';

class EmailService {
  // WARNING: Don't hardcode credentials in production
  final String smtpUser;
  final String smtpPassword;

  EmailService({required this.smtpUser, required this.smtpPassword});

  Future<void> sendOtpEmail({required String to, required String otp}) async {
    final smtpServer = gmail(smtpUser, smtpPassword);
    final message = Message()
      ..from = Address(smtpUser)
      ..recipients.add(to)
      ..subject = 'OTP from NS Ideas'
      ..text = 'Your OTP: $otp';

    try {
      await send(message, smtpServer);
    } catch (e) {
      // swallow or rethrow depending on your need
      rethrow;
    }
  }
}