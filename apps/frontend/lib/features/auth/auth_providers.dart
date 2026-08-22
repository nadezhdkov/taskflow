import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/user_profile.dart';

class AuthState {
  final String accessToken;
  final UserProfile user;

  const AuthState({required this.accessToken, required this.user});
}

/// Estado de sessão — o access token vive só em memória (nunca em storage,
/// ver CLAUDE.md § Tokens e Autenticação). `build()` tenta um refresh
/// silencioso na inicialização do app (via cookie no Web, via
/// `flutter_secure_storage` no Android) para restaurar a sessão sem exigir
/// login de novo a cada reload.
class AuthNotifier extends AsyncNotifier<AuthState?> {
  @override
  Future<AuthState?> build() => _trySilentRefresh();

  Future<AuthState?> _trySilentRefresh() async {
    try {
      final result = await ref.read(authRepositoryProvider).refresh();
      return AuthState(accessToken: result.accessToken, user: result.user);
    } catch (_) {
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(authRepositoryProvider).login(email, password);
      return AuthState(accessToken: result.accessToken, user: result.user);
    });
  }

  Future<void> register({required String email, required String password, required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result =
          await ref.read(authRepositoryProvider).register(email: email, password: password, name: name);
      return AuthState(accessToken: result.accessToken, user: result.user);
    });
  }

  void setSession(AuthState authState) {
    state = AsyncData(authState);
  }

  Future<void> updateName(String name) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final updatedUser = await ref.read(authRepositoryProvider).updateProfile(name: name);
    state = AsyncData(AuthState(accessToken: current.accessToken, user: updatedUser));
  }

  /// Usado pelo `ApiClient` quando uma chamada autenticada leva 401 — tenta
  /// renovar a sessão uma vez antes de desistir e forçar logout.
  Future<bool> silentRefresh() async {
    final result = await _trySilentRefresh();
    state = AsyncData(result);
    return result != null;
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, AuthState?>(AuthNotifier.new);
