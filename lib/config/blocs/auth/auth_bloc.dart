import 'package:app_caserito_envios/features/modelos/cliente.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<InitCliente>(_onInitCliente);
  }

  Future<void> _onInitCliente(
    InitCliente event,
    Emitter<AuthState> emit,
  ) async {
    // 🎲 Generar datos aleatorios pero usar wallet auténtica
    final nombres = [
      'Carlos Mendoza',
      'Ana Rodríguez',
      'Luis Fernández',
      'María González',
      'Roberto Silva',
      'Patricia López',
      'Diego Morales',
      'Carmen Vargas',
      'Fernando Torres',
      'Isabel Castro',
    ];

    final emails = [
      'carlos.mendoza@email.com',
      'ana.rodriguez@email.com',
      'luis.fernandez@email.com',
      'maria.gonzalez@email.com',
      'roberto.silva@email.com',
      'patricia.lopez@email.com',
      'diego.morales@email.com',
      'carmen.vargas@email.com',
      'fernando.torres@email.com',
      'isabel.castro@email.com',
    ];

    final telefonos = [
      '76543210',
      '76543211',
      '76543212',
      '76543213',
      '76543214',
      '76543215',
      '76543216',
      '76543217',
      '76543218',
      '76543219',
    ];

    // 🎯 Seleccionar datos aleatorios
    final indiceAleatorio =
        DateTime.now().millisecondsSinceEpoch % nombres.length;

    final cliente = Cliente(
      id: event.wallet.publicAddress,
      telefono: telefonos[indiceAleatorio],
      nombre: nombres[indiceAleatorio],
      email: emails[indiceAleatorio],
      tipoUsuario: 'cliente',
      walletPublica: event.wallet.publicAddress,
      walletPrivada: event.wallet.privateKey ?? '',
    );

    print(
      "Testing de ingreso a la aplicacion: ${cliente.nombre} ${cliente.telefono} ${cliente.email} ${cliente.tipoUsuario} ${cliente.walletPublica} ${cliente.walletPrivada} ",
    );

    emit(state.copyWith(cliente: cliente));
  }
}
