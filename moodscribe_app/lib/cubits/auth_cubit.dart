import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_service.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(AuthInitial());

  Future<void> loadUser() async {
    emit(AuthLoading());
    try {
      final data = await _authService.getUserDetails();
      if (data != null) {
        emit(
          AuthLoaded(
            username: data['username'] ?? 'Friend',
            email: data['email'] ?? '',
            imagePath: data['imagePath'],
          ),
        );
      } else {
        emit(AuthInitial());
      }
    } catch (e) {
      emit(AuthError("Failed to load profile"));
    }
  }

  Future<bool> updateProfile(
    String username,
    String email, {
    String? imagePath,
  }) async {
    emit(AuthLoading());
    final success = await _authService.updateProfile(
      username,
      email,
      imagePath: imagePath,
    );

    if (success) {
      await loadUser();
      return true;
    } else {
      await loadUser();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    emit(AuthInitial());
  }
}
