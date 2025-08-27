import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
  }) : super(AuthInitial()) {
    AppLogger.auth('AuthBloc initialized');
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<GetCurrentUserRequested>(_onGetCurrentUserRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    AppLogger.auth('Login requested for email: ${event.email}');
    emit(AuthLoading());

    try {
      final result = await loginUseCase(event.email, event.password);

      if (result.isSuccess && result.data != null) {
        AppLogger.auth('Login successful for user: ${result.data!.email}');
        emit(AuthAuthenticated(result.data!));
      } else {
        final failure = result.failure;
        final errorMessage = failure?.message ?? 'Login failed';
        AppLogger.error('Login failed: $errorMessage');
        emit(AuthError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Login error: $e', e, stackTrace);
      emit(AuthError('Login failed: ${e.toString()}'));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    AppLogger.auth(
      'Registration requested for email: ${event.email}, name: ${event.name}',
    );
    emit(AuthLoading());

    try {
      final result = await registerUseCase(
        event.email,
        event.password,
        event.name,
      );

      if (result.isSuccess && result.data != null) {
        AppLogger.auth(
          'Registration successful for user: ${result.data!.email}',
        );
        emit(AuthAuthenticated(result.data!));
      } else {
        final failure = result.failure;
        final errorMessage = failure?.message ?? 'Registration failed';
        AppLogger.error('Registration failed: $errorMessage');
        emit(AuthError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Registration error: $e', e, stackTrace);
      emit(AuthError('Registration failed: ${e.toString()}'));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    AppLogger.auth('Logout requested');
    emit(AuthLoading());

    try {
      final result = await logoutUseCase();

      if (result.isSuccess) {
        AppLogger.auth('Logout successful');
        emit(AuthUnauthenticated());
      } else {
        final failure = result.failure;
        final errorMessage = failure?.message ?? 'Logout failed';
        AppLogger.error('Logout failed: $errorMessage');
        emit(AuthError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Logout error: $e', e, stackTrace);
      emit(AuthError('Logout failed: ${e.toString()}'));
    }
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    AppLogger.auth('Checking authentication status');
    emit(AuthLoading());

    try {
      final result = await getCurrentUserUseCase();

      if (result.isSuccess) {
        final user = result.data;
        if (user != null) {
          AppLogger.auth('User is authenticated: ${user.email}');
          emit(AuthAuthenticated(user));
        } else {
          AppLogger.auth('No authenticated user found');
          emit(AuthUnauthenticated());
        }
      } else {
        AppLogger.warning('Auth status check failed, assuming unauthenticated');
        emit(AuthUnauthenticated());
      }
    } catch (e, stackTrace) {
      AppLogger.error('Auth status check error: $e', e, stackTrace);
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onGetCurrentUserRequested(
    GetCurrentUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUserUseCase();

    if (result.isSuccess) {
      final user = result.data;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } else {
      final failure = result.failure;
      final errorMessage = failure?.message ?? 'Failed to get current user';
      emit(AuthError(errorMessage));
    }
  }
}
