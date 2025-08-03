import 'package:app_caserito_envios/features/presentation/screens/bienvenida.screen.dart';
import 'package:app_caserito_envios/features/presentation/screens/cliente.screen.dart';
import 'package:app_caserito_envios/features/presentation/screens/comerciante.screen.dart';
import 'package:app_caserito_envios/features/presentation/screens/ingreso.screen.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/bienvenida',
  routes: [
    GoRoute(
      path: '/bienvenida',
      builder: (context, state) => const BienvenidaScreen(),
    ),
    GoRoute(
      path: '/ingreso',
      builder: (context, state) => const IngresoScreen(),
    ),
    GoRoute(
      path: '/cliente',
      builder: (context, state) => const ClienteScreen(),
    ),
    // GoRoute(
    //   path: '/cooperativa',
    //   builder: (context, state) => MetaMaskWallet(),
    // ),
    GoRoute(
      path: '/comerciante',
      builder: (context, state) => const ComercianteScreen(),
    ),
  ],
);
