import 'package:app_caserito_envios/config/blocs/auth/auth_bloc.dart';
import 'package:app_caserito_envios/config/constant/estilo_letras.dart';
import 'package:app_caserito_envios/config/router/app.router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

EstiloLetras? estiloLetras;

void main() {
  runApp(
    MultiBlocProvider(
      providers: [BlocProvider(create: (context) => AuthBloc())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    estiloLetras = EstiloLetras(context);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
