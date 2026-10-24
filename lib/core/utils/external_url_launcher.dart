import 'dart:io';

import 'package:fitai/core/utils/webview_external_url.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalUrlLauncher {
  ExternalUrlLauncher._();

  static Future<bool> launch(String url) async {
    if (Platform.isAndroid &&
        WebViewExternalUrl.hasAndroidIntentMetadata(url)) {
      await AndroidIntent.parseAndLaunch(url);
      return true;
    }

    final uri = WebViewExternalUrl.deeplinkUri(url);
    if (uri == null) {
      return false;
    }

    if (Platform.isAndroid) {
      return _launchAndroid(uri);
    }

    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> _launchAndroid(Uri deeplink) async {
    final intent = AndroidIntent(
      action: 'action_view',
      data: deeplink.toString(),
    );

    if (await intent.canResolveActivity() != true) {
      return false;
    }

    await intent.launch();
    return true;
  }
}
