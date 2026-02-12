part of 'auth_cubit.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthLoaded extends AuthState {
  final String username;
  final String email;
  final String? imagePath;

  AuthLoaded({required this.username, required this.email, this.imagePath});
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
