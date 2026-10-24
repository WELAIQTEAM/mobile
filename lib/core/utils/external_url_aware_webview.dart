import 'dart:async';

import 'package:fitai/core/utils/logging.dart';
import 'package:fitai/core/utils/webview_external_url.dart';
import 'package:webview_flutter/webview_flutter.dart';

typedef ExternalUrlHandler = Future<void> Function(String url);
typedef AllowedUrlChangeHandler = void Function(String? url);

class ExternalUrlAwareWebView {
  ExternalUrlAwareWebView(
    this._controller, {
    required ExternalUrlHandler onExternalUrl,
    AllowedUrlChangeHandler? onAllowedUrlChange,
  }) : _onExternalUrl = onExternalUrl,
       _onAllowedUrlChange = onAllowedUrlChange;

  final WebViewController _controller;
  final ExternalUrlHandler _onExternalUrl;
  final AllowedUrlChangeHandler? _onAllowedUrlChange;

  String? _lastAllowedUrl;
  String? _lastHandledExternalUrl;

  Future<void> configure() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (url) {
          debugLog('APP_WEB_VIEW started $url');
          _interceptExternalUrl(url, restore: true);
        },
        onUrlChange: (change) {
          debugLog('APP_WEB_VIEW ${change.url}');
          if (_interceptExternalUrl(change.url, restore: true)) {
            return;
          }

          _onAllowedUrlChange?.call(change.url);
        },
        onNavigationRequest: (request) {
          debugLog('APP_WEB_VIEW ${request.url}');
          if (WebViewExternalUrl.isWebContent(request.url)) {
            _lastAllowedUrl = request.url;
            return NavigationDecision.navigate;
          }

          _interceptExternalUrl(request.url, restore: false);
          return NavigationDecision.prevent;
        },
      ),
    );
  }

  bool _interceptExternalUrl(String? url, {required bool restore}) {
    if (url == null || WebViewExternalUrl.isWebContent(url)) {
      return false;
    }

    if (_lastHandledExternalUrl == url) {
      return true;
    }

    _lastHandledExternalUrl = url;
    if (restore) {
      unawaited(_restoreLastAllowedUrl());
    }
    unawaited(_onExternalUrl(url));
    return true;
  }

  Future<void> _restoreLastAllowedUrl() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }

    final lastAllowedUrl = _lastAllowedUrl;
    if (lastAllowedUrl != null) {
      await _controller.loadRequest(Uri.parse(lastAllowedUrl));
    }
  }
}
