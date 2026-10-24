import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/auth_tokens.dart';
import 'package:fitai/features/auth/domain/repositories/auth_token_storage.dart';
import 'package:fitai/features/auth/data/auth_tokens_json_mapper.dart';

class SharedPreferencesAuthTokenStorage implements AuthTokenStorage {
  SharedPreferencesAuthTokenStorage(this._preferences);

  static const _tokensKey = 'auth_tokens';

  final SharedPreferences _preferences;

  @override
  Future<Either<AuthFailure, AuthTokens?>> read() =>
      captureRepository<AuthFailure, AuthTokens?>(() async {
        final encodedTokens = _preferences.getString(_tokensKey);
        if (encodedTokens == null) return null;

        final decoded = jsonDecode(encodedTokens);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException(
            'Stored auth tokens are not a JSON object.',
          );
        }
        return AuthTokensJsonMapper.fromJson(decoded);
      }, (error) => AuthFailure(AuthFailureType.tokenStorage, error));

  @override
  Future<Either<AuthFailure, Unit>> save(AuthTokens tokens) =>
      captureRepository<AuthFailure, Unit>(() async {
        final saved = await _preferences.setString(
          _tokensKey,
          jsonEncode(AuthTokensJsonMapper.toJson(tokens)),
        );
        if (!saved) throw StateError('Could not save auth tokens.');
        return unit;
      }, (error) => AuthFailure(AuthFailureType.tokenStorage, error));

  @override
  Future<Either<AuthFailure, Unit>> clear() =>
      captureRepository<AuthFailure, Unit>(() async {
        if (!await _preferences.remove(_tokensKey)) {
          throw StateError('Could not clear auth tokens.');
        }
        return unit;
      }, (error) => AuthFailure(AuthFailureType.tokenStorage, error));
}
