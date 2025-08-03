import 'package:app_caserito_envios/features/modelos/cliente.dart';
import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final Cliente? cliente;

  const AuthState({this.cliente});

  AuthState copyWith({Cliente? cliente}) {
    return AuthState(cliente: cliente ?? this.cliente);
  }

  @override
  List<Object?> get props => [cliente];
}
