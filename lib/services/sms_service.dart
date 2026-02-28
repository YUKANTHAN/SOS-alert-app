import 'package:url_launcher/url_launcher.dart';

class SmsService {
  /// Validates if a phone number is a valid Indian mobile number
  bool _isValidIndianMobileNumber(String phoneNumber) {
    String digitsOnly = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length == 10) {
      return RegExp(r'^[6-9]\d{9}$').hasMatch(digitsOnly);
    } else if (digitsOnly.length == 12 && digitsOnly.startsWith('91')) {
      return RegExp(r'^91[6-9]\d{9}$').hasMatch(digitsOnly);
    }
    return false;
  }

  /// Formats phone number to standard 10-digit format
  String _formatIndianMobileNumber(String phoneNumber) {
    String digitsOnly = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.startsWith('91') && digitsOnly.length == 12) {
      digitsOnly = digitsOnly.substring(2);
    }
    return digitsOnly;
  }

  /// Sends SOS SMS by opening the default SMS app pre-filled with recipients and message.
  /// Works on Android & iOS without needing the broken flutter_sms package.
  Future<void> sendSosSms(List<String> recipients, String message) async {
    if (recipients.isEmpty) {
      print("No recipients provided for SOS SMS");
      return;
    }

    // Collect valid numbers
    final List<String> valid = [];
    for (final r in recipients) {
      if (_isValidIndianMobileNumber(r)) {
        valid.add(_formatIndianMobileNumber(r));
      } else if (normalizeForWhatsApp(r) != null) {
        // Accept numbers that at least pass the WA normalizer
        valid.add(r.replaceAll(RegExp(r'[^\d]'), ''));
      } else {
        print("Skipping invalid number: $r");
      }
    }

    if (valid.isEmpty) {
      print("No valid numbers found");
      return;
    }

    // sms: URI — supported natively on Android & iOS
    // Multiple recipients joined by ; (Android) or , (iOS) — semicolon works best
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: valid.join(';'),
      queryParameters: <String, String>{'body': message},
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        // Fallback: open SMS app for each number individually
        for (final number in valid) {
          final Uri single = Uri(
            scheme: 'sms',
            path: number,
            queryParameters: <String, String>{'body': message},
          );
          if (await canLaunchUrl(single)) {
            await launchUrl(single);
            await Future.delayed(const Duration(milliseconds: 400));
          }
        }
      }
    } catch (e) {
      print("Error launching SMS: $e");
    }
  }

  /// Sends a WhatsApp message to ALL valid contacts (each gets an individual chat).
  Future<void> sendWhatsAppMessage(List<String> recipients, String message) async {
    if (recipients.isEmpty) return;

    for (var r in recipients) {
      final String? waNumber = normalizeForWhatsApp(r);
      if (waNumber == null) {
        print("Skipping unrecognized WhatsApp number: $r");
        continue;
      }

      final encodedMsg = Uri.encodeComponent(message);

      // wa.me always works on web, desktop, and mobile
      final webUri = Uri.parse("https://wa.me/$waNumber/?text=$encodedMsg");

      try {
        // On mobile: try native WhatsApp deep link first
        final nativeUri = Uri.parse("whatsapp://send?phone=$waNumber&text=$encodedMsg");
        bool launched = false;
        try {
          if (await canLaunchUrl(nativeUri)) {
            await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
            launched = true;
          }
        } catch (_) {}

        // Fallback / Web: use wa.me link directly
        if (!launched) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        print("Error opening WhatsApp for $waNumber: $e");
      }

      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  /// Normalizes a phone number to WhatsApp format (country code + digits, no +/spaces).
  /// Returns null if it cannot be interpreted as a valid number.
  String? normalizeForWhatsApp(String phoneNumber) {
    String cleaned = phoneNumber.trim();
    bool hasPlus = cleaned.startsWith('+');
    String digits = cleaned.replaceAll(RegExp(r'[^\d]'), '');

    if (digits.isEmpty) return null;

    // Already has full country code (e.g. +919876543210 → 12 digits)
    if (hasPlus && digits.length >= 11) return digits;

    // Starts with 91 and has 12 digits → already correct
    if (digits.startsWith('91') && digits.length == 12) return digits;

    // 10-digit Indian number → add 91 prefix
    if (digits.length == 10 && RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return '91$digits';
    }

    // Possibly a different format but still parseable (≥ 7 digits) — pass through
    if (digits.length >= 7) return digits;

    return null;
  }

  /// Opens the phone dialer for an emergency call
  Future<void> makeCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      print('Could not launch call to $phoneNumber');
    }
  }
}
