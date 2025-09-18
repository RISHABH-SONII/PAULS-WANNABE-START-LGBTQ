import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_mailer/flutter_mailer.dart';
import 'package:share/share.dart';

class MailOpener {
  static void openGmailCompose({
    required String email,
    required String subject,
    required String body,
    String? attachmentPath,
  }) {
    try {
      const GMAIL_SCHEMA = 'com.google.android.gm';

      if (attachmentPath != null && File(attachmentPath).existsSync()) {
        final MailOptions mailOptions = MailOptions(
          body: body,
          subject: subject,
          recipients: [email],
          isHTML: true,
          attachments: [attachmentPath ],
          appSchema: GMAIL_SCHEMA
        );
        FlutterMailer.send(mailOptions);
      } else {
        // Share without attachment
        Share.share(
          'To: $email\n\n$body',
          subject: subject,
        );
      }
    } catch (e) {
      debugPrint('Error opening email: $e');
    }
  }
}