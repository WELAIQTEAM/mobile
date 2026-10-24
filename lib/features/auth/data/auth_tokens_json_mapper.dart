import 'package:fitai/features/auth/domain/model/auth_tokens.dart';

class AuthTokensJsonMapper {
  const AuthTokensJsonMapper._();

  static AuthTokens fromJson(Map<String, dynamic> json) {
    final accessToken = json['access_token'];
    final refreshToken = json['refresh_token'];
    if (accessToken is! String || accessToken.isEmpty) {
      throw const FormatException('Response has no valid access_token.');
    }
    if (refreshToken is! String || refreshToken.isEmpty) {
      throw const FormatException('Response has no valid refresh_token.');
    }
    return AuthTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  static Map<String, String> toJson(AuthTokens tokens) => {
    'access_token': tokens.accessToken,
    'refresh_token': tokens.refreshToken,
  };
}
