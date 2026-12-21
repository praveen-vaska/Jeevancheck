import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/authentication/domain/auth_repository.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  otpRequired,
  passwordResetSent,
  failure,
}

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
  });
  final String name;
  final String email;
  final String password;
  final String phone;
  @override
  List<Object?> get props => [name, email, password, phone];
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

class AuthOtpVerified extends AuthEvent {
  const AuthOtpVerified(this.otp);
  final String otp;
  @override
  List<Object?> get props => [otp];
}

class AuthForgotPasswordSubmitted extends AuthEvent {
  const AuthForgotPasswordSubmitted(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class AuthGuestModeRequested extends AuthEvent {
  const AuthGuestModeRequested();
}

class AuthTokenRefreshRequested extends AuthEvent {
  const AuthTokenRefreshRequested();
}

class AuthDeleteAccountRequested extends AuthEvent {
  const AuthDeleteAccountRequested();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.pendingEmail,
    this.message,
    this.isNewRegistration = false,
  });

  final AuthStatus status;
  final DemoUser? user;
  final String? pendingEmail;
  final String? message;
  final bool isNewRegistration;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    DemoUser? user,
    bool clearUser = false,
    String? pendingEmail,
    String? message,
    bool clearMessage = false,
    bool? isNewRegistration,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      pendingEmail: pendingEmail ?? this.pendingEmail,
      message: clearMessage ? null : (message ?? this.message),
      isNewRegistration: isNewRegistration ?? this.isNewRegistration,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        pendingEmail,
        message,
        isNewRegistration,
      ];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthSessionChecked>(_onCheckSession);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthOtpVerified>(_onVerifyOtp);
    on<AuthForgotPasswordSubmitted>(_onForgotPassword);
    on<AuthGuestModeRequested>(_onGuest);
    on<AuthTokenRefreshRequested>(_onRefreshToken);
    on<AuthDeleteAccountRequested>(_onDeleteAccount);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _repository;

  Future<void> _onCheckSession(
    AuthSessionChecked event,
    Emitter<AuthState> emit,
  ) async {
    final user = await _repository.getCurrentUser();
    if (user != null) {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isNewRegistration: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          isNewRegistration: false,
        ),
      );
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearMessage: true,
        isNewRegistration: false,
      ),
    );
    try {
      final user = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isNewRegistration: false,
          message: 'Signed in as ${user.name}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: e.toString().replaceFirst('FormatException: ', ''),
        ),
      );
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearMessage: true,
        isNewRegistration: false,
      ),
    );
    try {
      final user = await _repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
        phone: event.phone,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          pendingEmail: user.email,
          isNewRegistration: true,
          message: 'Account created! Let us tailor your health preferences.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: e.toString().replaceFirst('FormatException: ', ''),
        ),
      );
    }
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearMessage: true,
        isNewRegistration: false,
      ),
    );
    try {
      final user = await _repository.loginWithGoogle();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          message: 'Signed in with Google as ${user.name}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: e.toString().replaceFirst('FormatException: ', ''),
        ),
      );
    }
  }

  Future<void> _onVerifyOtp(
    AuthOtpVerified event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
    final ok = await _repository.verifyOtp(event.otp);
    if (ok) {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          message: 'Verification complete.',
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: 'Please enter a valid 6-digit numeric code.',
        ),
      );
    }
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
    try {
      await _repository.requestPasswordReset(event.email);
      emit(
        state.copyWith(
          status: AuthStatus.passwordResetSent,
          pendingEmail: event.email.trim(),
          message: 'Password reset instructions sent to ${event.email.trim()}.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: e.toString().replaceFirst('FormatException: ', ''),
        ),
      );
    }
  }

  Future<void> _onGuest(
    AuthGuestModeRequested event,
    Emitter<AuthState> emit,
  ) async {
    final guest = await _repository.continueAsGuest();
    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        user: guest,
        isNewRegistration: false,
        message: 'Browsing in demo guest mode.',
      ),
    );
  }

  Future<void> _onRefreshToken(
    AuthTokenRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.refreshSessionToken();
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
    await _repository.deleteAccount();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isNewRegistration: false,
        message: 'Account removed cleanly.',
      ),
    );
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isNewRegistration: false,
        message: 'Signed out cleanly.',
      ),
    );
  }
}
