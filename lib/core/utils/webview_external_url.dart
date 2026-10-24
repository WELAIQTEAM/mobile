class WebViewExternalUrl {
  WebViewExternalUrl._();

  static const _intentMarker = '#Intent;';
  static const _webSchemes = {'http', 'https', 'about'};

  static bool isWebContent(String url) {
    final uri = deeplinkUri(url);
    return uri != null && _webSchemes.contains(uri.scheme.toLowerCase());
  }

  static Uri? deeplinkUri(String url) {
    final deeplink = _withoutIntentFragment(url);
    if (deeplink.startsWith('intent:')) {
      return null;
    }

    final uri = Uri.tryParse(deeplink);
    if (uri == null || uri.scheme.isEmpty) {
      return null;
    }

    return uri;
  }

  static bool hasAndroidIntentMetadata(String url) {
    return url.contains(_intentMarker) || url.startsWith('intent:');
  }

  static String withoutIntentFragment(String url) =>
      _withoutIntentFragment(url);

  static String _withoutIntentFragment(String url) {
    final index = url.indexOf(_intentMarker);
    return index == -1 ? url : url.substring(0, index);
  }
}
