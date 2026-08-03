import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String displayName;

  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

class AuthUpdateDisplayNameRequested extends AuthEvent {
  final String newDisplayName;

  const AuthUpdateDisplayNameRequested(this.newDisplayName);

  @override
  List<Object?> get props => [newDisplayName];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class InternalAuthUserChanged extends AuthEvent {
  final UserEntity? user;

  const InternalAuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}
