import 'dart:async';

import 'package:client/feature/auth/model/user_model.dart';
import 'package:client/feature/auth/repositories/auth_local_repository.dart';
import 'package:client/feature/auth/repositories/auth_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../model/token_model.dart';

final authRegisterViewModelProvider =
    AsyncNotifierProvider.autoDispose<AuthRegisterViewmodel, UserModel?>(
        AuthRegisterViewmodel.new);

final authLoginViewModelProvider =
    AsyncNotifierProvider.autoDispose<AuthLoginViewModel, AccessTokenModel?>(
        AuthLoginViewModel.new);

class AuthRegisterViewmodel extends AutoDisposeAsyncNotifier<UserModel?> {
  late RestAuthRepository _restAuthRepository;

  @override
  FutureOr<UserModel?> build() {
    _restAuthRepository = ref.watch(restAuthRepositoryProvider);
    return null;
  }

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    // set loading state
    state = const AsyncValue.loading();

    final res = await _restAuthRepository.signUp(
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );

    final value = switch (res) {
      Left(value: final error) => state =
          AsyncValue.error(error, StackTrace.current),
      Right(value: final ok) => state = AsyncValue.data(ok)
    };

    print(value);
  }

//   Future<void> login({required String email, required String password}) async {
//     state = AsyncValue.loading();

//     final res = await _restAuthRepository.login(
//       email: email,
//       password: password,
//     );

//     final value = switch (res) {
//       Left(value: final error) => state =
//           AsyncValue.error(error, StackTrace.current),
//       Right(value: final ok) => state = AsyncValue.data(ok)
//     };

//     print(value);
//   }
}

/// Handle login
class AuthLoginViewModel extends AutoDisposeAsyncNotifier<AccessTokenModel?> {
  late RestAuthRepository _restAuthRepository;
  late AuthLocalRepository _authLocalRepository;
  @override
  FutureOr<AccessTokenModel?> build() {
    _restAuthRepository = ref.watch(restAuthRepositoryProvider);
    _authLocalRepository = ref.watch(authLocalRepositoryProvider);
    return null;
  }

  /// Initializes sharePreferences before use
  Future<void> initSharePreferences() async {
    await _authLocalRepository.init();
  }

  Future<void> login({required String email, required String password}) async {
    state = AsyncValue.loading();

    final res = await _restAuthRepository.login(
      email: email,
      password: password,
    );

    final value = switch (res) {
      Left(value: final error) => state =
          AsyncValue.error(error, StackTrace.current),
      Right(value: final ok) => _loginSuccess(ok)
    };
  }

  AsyncValue<AccessTokenModel?> _loginSuccess(AccessTokenModel accessToken) {
    _authLocalRepository.setToken(accessToken.access_token);
    return state = AsyncValue.data(accessToken);
  }
}
