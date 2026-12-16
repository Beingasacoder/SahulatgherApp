import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/auth_service.dart';
import 'package:sahulatgher/core/services/firestore_service.dart';
import 'package:sahulatgher/models/firebase/user_model.dart';

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

final firebaseUserProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges;
});

final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.read(firestoreServiceProvider).userStream(user.uid);
});

final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

enum AuthStatus { idle, loading, codeSent, success, error }

class AuthState {
  const AuthState({
    this.status = AuthStatus.idle,
    this.verificationId,
    this.errorMessage,
    this.phoneNumber,
  });

  final AuthStatus status;
  final String? verificationId;
  final String? errorMessage;
  final String? phoneNumber;

  AuthState copyWith({
    AuthStatus? status,
    String? verificationId,
    String? errorMessage,
    String? phoneNumber,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      verificationId: verificationId ?? this.verificationId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}

// ---------------------------------------------------------------------------
// ViewModel
// ---------------------------------------------------------------------------

class AuthViewModel extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthService get _authService => ref.read(authServiceProvider);
  FirestoreService get _firestoreService => ref.read(firestoreServiceProvider);

  String _bannedPhoneErrorMessage() {
    final isUrdu = ref.read(appStringsProvider).isUrdu;
    return isUrdu
        ? 'یہ فون نمبر ایڈمن کی طرف سے مستقل طور پر بین ہے۔'
        : 'This phone number is permanently banned by Admin.';
  }

  /// Send an OTP to [phoneNumber] (must include country code, e.g. '+923001234567').
  Future<void> sendOtp(String phoneNumber) async {
    state = state.copyWith(
      status: AuthStatus.loading,
      phoneNumber: phoneNumber,
      clearError: true,
    );

    try {
      final banned = await _authService.isPhoneBanned(phoneNumber);
      if (banned) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: _bannedPhoneErrorMessage(),
        );
        return;
      }
    } catch (_) {
      // Proceed only if check failed transiently; Firestore rules allow public read.
    }

    await _authService.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      onCodeSent: (String verificationId, int? resendToken) {
        state = state.copyWith(
          status: AuthStatus.codeSent,
          verificationId: verificationId,
        );
      },
      onError: (String error) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: error,
        );
      },
      onAutoVerified: (PhoneAuthCredential credential) async {
        // Auto-retrieval (Android) — sign in immediately
        try {
          final result = await _authService.signInWithCredential(credential);
          if (result != null) {
            state = state.copyWith(status: AuthStatus.success);
          }
        } catch (e) {
          state = state.copyWith(
            status: AuthStatus.error,
            errorMessage: e.toString(),
          );
        }
      },
    );
  }

  /// Verify the user-entered [smsCode] and sign in.
  /// Returns [UserCredential] on success, null on failure.
  Future<UserCredential?> verifyOtp(String smsCode) async {
    final vId = state.verificationId;
    if (vId == null || vId.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Verification ID not found. Please request OTP again.',
      );
      return null;
    }

    state = state.copyWith(status: AuthStatus.loading, clearError: true);

    try {
      final phone = state.phoneNumber;
      if (phone != null && await _authService.isPhoneBanned(phone)) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: _bannedPhoneErrorMessage(),
        );
        return null;
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: vId,
        smsCode: smsCode,
      );
      final result = await _authService.signInWithCredential(credential);
      state = state.copyWith(status: AuthStatus.success);
      return result;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message ?? 'OTP verification failed',
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  /// Save the selected [role] for [uid] / [phone] to Firestore.
  Future<void> saveUserRole(String uid, String phone, String role) async {
    try {
      await _firestoreService.saveUser(uid: uid, phone: phone, role: role);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Reset auth state back to idle
  void reset() {
    state = const AuthState();
  }

  /// Sign out the current user and reset state to idle
  Future<void> signOut() async {
    await _authService.signOut();
    state = const AuthState();
  }
}
