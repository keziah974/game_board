import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final AuthRepository authRepository;

  StreamSubscription? _authSubscription;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthUpdateDisplayNameRequested>(_onAuthUpdateDisplayNameRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<InternalAuthUserChanged>(_onInternalAuthUserChanged);

    // Écoute dynamique du flux d'authentification (fonctionne aussi en mode hors ligne)
    _authSubscription = authRepository.authStateChanges.listen((user) {
      add(InternalAuthUserChanged(user));
    });
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await getCurrentUserUseCase(NoParams());
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    } catch (_) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await loginUseCase(
        LoginParams(email: event.email, password: event.password),
      );
      emit(Authenticated(user));
    } catch (e) {
      final errorMessage =
          e is Failure ? e.message : 'Une erreur inattendue est survenue.';
      emit(AuthFailureState(errorMessage));
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await registerUseCase(
        RegisterParams(
          email: event.email,
          password: event.password,
          displayName: event.displayName,
        ),
      );
      emit(Authenticated(user));
    } catch (e) {
      final errorMessage =
          e is Failure ? e.message : 'Une erreur inattendue est survenue.';
      emit(AuthFailureState(errorMessage));
    }
  }

  Future<void> _onAuthUpdateDisplayNameRequested(
    AuthUpdateDisplayNameRequested event,
    Emitter<AuthState> emit,
  ) async {
    final trimmedName = event.newDisplayName.trim();
    if (trimmedName.isEmpty) return;

    // Émission optimiste instantanée pour l'UI (0 ms de latence hors ligne)
    if (state is Authenticated) {
      final current = (state as Authenticated).user;
      final optimisticUser = UserModel(
        id: current.id,
        email: current.email,
        displayName: trimmedName,
        photoUrl: current.photoUrl,
        createdAt: current.createdAt,
      );
      emit(Authenticated(optimisticUser));
    }

    try {
      final updatedUser =
          await authRepository.updateDisplayName(trimmedName);
      emit(Authenticated(updatedUser));
    } catch (_) {}
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await logoutUseCase(NoParams());
      emit(const Unauthenticated());
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  void _onInternalAuthUserChanged(
    InternalAuthUserChanged event,
    Emitter<AuthState> emit,
  ) {
    if (event.user != null) {
      emit(Authenticated(event.user!));
    } else {
      if (state is! AuthFailureState) {
        emit(const Unauthenticated());
      }
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
