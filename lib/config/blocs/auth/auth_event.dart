import 'package:app_caserito_envios/config/services/wallet_service.dart';
import 'package:equatable/equatable.dart';

class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class InitCliente extends AuthEvent {
  final WalletData wallet;

  const InitCliente({required this.wallet});
}
