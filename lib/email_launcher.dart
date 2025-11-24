import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';

class EmailLauncher {
  /// Tries, in order:
  /// 1) Gmail app via googlegmail://co (if available)
  /// 2) Android ACTION_SENDTO implicit intent (lets system choose)
  /// 3) mailto: via url_launcher
  /// 4) Gmail web compose as a last resort (opens browser)
  /// Returns true if any external UI was launched.
  static Future<bool> composeEmail({
    required String to,
    String? subject,
    String? body,
    List<String>? debugReasons,
  }) async {
    debugReasons ??= [];
    final Map<String, String> queryParams = {};
    if (subject != null && subject.isNotEmpty) queryParams['subject'] = subject;
    if (body != null && body.isNotEmpty) queryParams['body'] = body;

    // WEB: only mailto / web compose
    if (kIsWeb) {
      try {
        final mailto = Uri(scheme: 'mailto', path: to, queryParameters: queryParams.isNotEmpty ? queryParams : null);
        final launched = await launchUrl(mailto);
        if (!launched) debugReasons.add('Web: launchUrl(mailto) returned false.');
        return launched;
      } catch (e) {
        debugReasons.add('Web: launch threw $e');
        // Try Gmail web as fallback on web
        try {
          final gmailWeb = Uri(
            scheme: 'https',
            host: 'mail.google.com',
            path: '/mail/',
            queryParameters: {
              'view': 'cm',
              'fs': '1',
              'to': to,
              if (subject != null && subject.isNotEmpty) 'su': subject,
              if (body != null && body.isNotEmpty) 'body': body,
            },
          );
          final launchedWeb = await launchUrl(gmailWeb, mode: LaunchMode.externalApplication);
          if (!launchedWeb) debugReasons.add('Web: gmail web launch returned false.');
          return launchedWeb;
        } catch (e2) {
          debugReasons.add('Web Gmail web fallback failed: $e2');
          return false;
        }
      }
    }

    // 1) Try Gmail scheme (iOS/Android if installed)
    try {
      final gmailUri = Uri(scheme: 'googlegmail', host: 'co', queryParameters: {
        if (to.isNotEmpty) 'to': to,
        ...queryParams,
      });
      if (await canLaunchUrl(gmailUri)) {
        final launched = await launchUrl(gmailUri, mode: LaunchMode.externalApplication);
        if (launched) return true;
        debugReasons.add('googlegmail scheme available but launchUrl returned false.');
      } else {
        debugReasons.add('googlegmail scheme not available.');
      }
    } catch (e) {
      debugReasons.add('googlegmail attempt threw: $e');
    }

    // 2) Android: ACTION_SENDTO implicit intent (no package) - lets system choose default/chooser.
    if (Platform.isAndroid) {
      try {
        final mailtoString = Uri(scheme: 'mailto', path: to, queryParameters: queryParams.isNotEmpty ? queryParams : null).toString();
        final intent = AndroidIntent(action: 'action_sendto', data: mailtoString);
        await intent.launch();
        return true;
      } catch (e) {
        debugReasons.add('Android ACTION_SENDTO failed: $e');
      }
    }

    // 3) Generic mailto fallback using url_launcher
    try {
      final mailto = Uri(scheme: 'mailto', path: to, queryParameters: queryParams.isNotEmpty ? queryParams : null);
      if (await canLaunchUrl(mailto)) {
        final launched = await launchUrl(mailto, mode: LaunchMode.externalApplication);
        if (launched) return true;
        debugReasons.add('mailto available but launchUrl returned false.');
      } else {
        debugReasons.add('mailto not available (canLaunchUrl false).');
      }
    } catch (e) {
      debugReasons.add('mailto attempt threw: $e');
    }

    // 4) Gmail web compose fallback (open browser)
    try {
      final gmailWeb = Uri(
        scheme: 'https',
        host: 'mail.google.com',
        path: '/mail/',
        queryParameters: {
          'view': 'cm',
          'fs': '1',
          'to': to,
          if (subject != null && subject.isNotEmpty) 'su': subject,
          if (body != null && body.isNotEmpty) 'body': body,
        },
      );
      final launched = await launchUrl(gmailWeb, mode: LaunchMode.externalApplication);
      if (!launched) debugReasons.add('Gmail web fallback returned false.');
      return launched;
    } catch (e) {
      debugReasons.add('Gmail web fallback threw: $e');
    }

    return false;
  }
}
