import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../../../core/data/session/user_session_manager.dart';
import '../../../../../../core/extensions/failure_extension.dart';
import '../../../../../../core/failure/failure.dart';
import '../../../data/use_case/login_use_case.dart';
import '../../../domain/entity/user/user_roles.dart';
import '../../../domain/repository/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  final LoginUseCase _loginUseCase;
  final UserSessionManager _userSessionManager;
  StreamSubscription<bool>? _authStateSubscription;

  AuthBloc(this._repository, this._loginUseCase, this._userSessionManager)
    : super(
        _userSessionManager.isLoggedIn
            ? UserAuthenticatedState(_userSessionManager.currentUser!)
            : UserUnauthenticatedState(),
      ) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<ContinueWithGoogleRequested>(_onContinueWithGoogleRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<ResetPasswordRequested>(_onResetPasswordRequested);
    on<SessionClearedRequested>(_onSessionClearedRequested);

    _authStateSubscription = _userSessionManager.authStateStream.listen((
      isLoggedIn,
    ) {
      if (!isClosed && !isLoggedIn && state is UserAuthenticatedState) {
        add(SessionClearedRequested());
      }
    });
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(LoginWithEmailPasswordLoadingState());
    final result = await _loginUseCase.login(
      email: event.email,
      password: event.password,
      role: event.role,
    );
    result.fold(
      (failure) =>
          emit(LoginWithEmailPasswordErrorState(failure.toLocalizedMessage())),
      (user) {
        _userSessionManager.updateUser(user);
        emit(UserAuthenticatedState(user));
      },
    );
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(RegisterWithEmailPasswordLoadingState());
    final result = await _repository.registerWithEmailAndPassword(
      name: event.name,
      password: event.password,
      email: event.email,
    );

    result.fold(
      (failure) {
        emit(
          RegisterWithEmailPasswordErrorState(failure.toLocalizedMessage()),
        );
      },
      (user) {
        emit(RegisterWithEmailPasswordSuccessState());
      },
    );
  }

  Future<void> _onContinueWithGoogleRequested(
    ContinueWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(ContinueWithGoogleLoadingState());
    final result = await _loginUseCase.continueWithGoogle(
      role: UserRoles.patient,
    );

    result.fold(
      (failure) {
        if (failure is CancelledByUserFailure) {
          // User aborted/cancelled: quietly stop loading and reset to initial state
          emit(AuthInitial());
          return;
        }
        emit(ContinueWithGoogleErrorState(failure.toLocalizedMessage()));
      },
      (user) {
        _userSessionManager.updateUser(user);
        emit(UserAuthenticatedState(user));
      },
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(LogoutLoadingState());

    var result = await _repository.logout();
    result.fold(
      (failure) => emit(LogoutErrorState(failure.toLocalizedMessage())),
      (_) {
        _userSessionManager.clearSession();
        emit(UserUnauthenticatedState());
      },
    );
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(ResetUSerPasswordLoadingState());

    final result = await _repository.resetPassword(email: event.email);

    result.fold(
      (failure) {
        emit(ResetUSerPasswordErrorState(failure.toLocalizedMessage()));
      },
      (_) {
        emit(ResetUserPasswordSuccessState());
      },
    );
  }

  void _onSessionClearedRequested(
    SessionClearedRequested event,
    Emitter<AuthState> emit,
  ) {
    if (state is! UserUnauthenticatedState) {
      emit(UserUnauthenticatedState());
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
