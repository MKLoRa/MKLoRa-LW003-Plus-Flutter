import 'package:flutter/services.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:share_plus/share_plus.dart';

/// Native `Utils.sendEmail` — open email client with attachment(s).
class Lw003EmailShare {
  Lw003EmailShare._();

  static const defaultRecipient = 'Development@mokotechnology.com';
  static const chooserTitle = 'Choose Email Client';

  static Future<void> send({
    required List<String> attachmentPaths,
    required String subject,
    String? body,
    String recipient = defaultRecipient,
  }) async {
    final email = Email(
      body: body ?? subject,
      subject: subject,
      recipients: [recipient],
      attachmentPaths: attachmentPaths,
    );

    try {
      await FlutterEmailSender.send(email);
    } on PlatformException {
      await SharePlus.instance.share(
        ShareParams(
          files: attachmentPaths.map((path) => XFile(path)).toList(),
          subject: subject,
          text: body ?? subject,
          title: chooserTitle,
        ),
      );
    }
  }
}
