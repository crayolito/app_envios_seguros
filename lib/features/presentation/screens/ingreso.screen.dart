import 'package:app_caserito_envios/config/blocs/auth/auth_bloc.dart';
import 'package:app_caserito_envios/config/blocs/auth/auth_event.dart'; // ✅ Añadir esta importación
import 'package:app_caserito_envios/config/constant/color.dart';
import 'package:app_caserito_envios/config/services/wallet_service.dart';
import 'package:app_caserito_envios/features/presentation/widgets/boton_autenticacion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

enum TipoIngreso { cliente, cooperativa, comerciante }

class IngresoScreen extends StatefulWidget {
  const IngresoScreen({super.key});

  @override
  State<IngresoScreen> createState() => _IngresoScreenState();
}

class _IngresoScreenState extends State<IngresoScreen> {
  TipoIngreso tipoIngreso = TipoIngreso.cliente;
  TextEditingController controladorTelefono = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final authBloc = BlocProvider.of<AuthBloc>(context);

    Future<void> mostrarDialogoIngresarWallet(BuildContext context) async {
      final controladorClavePublica = TextEditingController();
      final size = MediaQuery.of(context).size;

      return showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Conectar Wallet',
              style: GoogleFonts.poppins(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.w600,
                color: kPrimaryColor,
              ),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text(
                    'Pega tu clave pública de wallet:',
                    style: GoogleFonts.poppins(
                      fontSize: size.width * 0.035,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: controladorClavePublica,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: '0x1234567890abcdef...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(size.width * 0.03),
                        hintStyle: GoogleFonts.poppins(
                          fontSize: size.width * 0.032,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: size.width * 0.032,
                        color: kPrimaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text(
                  'Cancelar',
                  style: GoogleFonts.poppins(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Conectar',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () async {
                  final clavePublica = controladorClavePublica.text.trim();

                  if (clavePublica.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Por favor ingresa tu clave pública'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  Navigator.of(context).pop(); // Cerrar diálogo principal

                  // Mostrar loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => Center(
                          child: CircularProgressIndicator(
                            color: kPrimaryColor,
                          ),
                        ),
                  );

                  try {
                    // Obtener datos de la wallet
                    final datosWallet = await WalletData.fromPublicAddress(
                      clavePublica,
                    );

                    print(
                      'datosWallet: ${datosWallet.publicAddress} ${datosWallet.privateKey}',
                    );

                    // ✅ Cerrar loading ANTES de navegar
                    Navigator.of(context).pop(); // Cerrar loading

                    // ✅ Añadir evento al bloc ANTES de navegar
                    authBloc.add(InitCliente(wallet: datosWallet));

                    // ✅ Navegar DESPUÉS de todas las operaciones con el contexto
                    context.go('/cliente');
                  } catch (e) {
                    // ✅ Cerrar loading ANTES de mostrar error
                    Navigator.of(context).pop(); // Cerrar loading

                    // ✅ Mostrar error y dejar que el usuario intente de nuevo
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder:
                          (context) => AlertDialog(
                            title: Text('Error de Conexión'),
                            content: Text(
                              'No se pudo conectar la wallet. Verifica la clave pública e intenta de nuevo.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('OK'),
                              ),
                            ],
                          ),
                    );
                  }
                },
              ),
            ],
          );
        },
      );
    }

    /// ✅ Verificar código y crear wallet
    Future<void> _verificarYCrearWallet(
      BuildContext context,
      String codigoIngresado,
      String codigoCorrecto,
    ) async {
      if (codigoIngresado == codigoCorrecto) {
        // 🛡️ Crear wallet simple
        final wallet = await WalletData.crearWalletLocal();

        authBloc.add(InitCliente(wallet: wallet));

        Navigator.pop(context); // Cerrar modal

        // ✅ Mostrar éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Wallet creada: ${wallet.publicAddress.substring(0, 10)}...',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // �� Navegar a cliente
        context.go('/cliente');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Código incorrecto'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    /// 🎯 Modal simple para verificar código
    void _mostrarModalVerificacion(
      BuildContext context,
      String codigoCorrecto,
      String telefono,
    ) {
      final controladorCodigo = TextEditingController();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              title: Text(
                'Verificar Código',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Ingresa el código enviado a $telefono'),
                  SizedBox(height: 16),
                  TextField(
                    controller: controladorCodigo,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      hintText: '123456',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed:
                      () => _verificarYCrearWallet(
                        context,
                        controladorCodigo.text,
                        codigoCorrecto,
                      ),
                  child: Text('Verificar'),
                ),
              ],
            ),
      );
    }

    /// 🚀 Función simplificada: Envía código por WhatsApp y abre modal
    Future<void> _enviarCodigoYVerificar(String numeroTelefono) async {
      try {
        // �� Generar código de 6 dígitos
        final codigo =
            (DateTime.now().millisecondsSinceEpoch % 900000 + 100000)
                .toString();

        // 📱 Construir URL de WhatsApp
        final mensaje = Uri.encodeComponent(
          '🔐 Tu código de verificación es: $codigo\n\n⚠️ No lo compartas. ⏰ Válido 5 min.',
        );
        final numeroLimpio = numeroTelefono.replaceAll(RegExp(r'[^\d]'), '');
        final urlWhatsapp = 'https://wa.me/$numeroLimpio?text=$mensaje';

        // �� Abrir WhatsApp
        await launchUrl(Uri.parse(urlWhatsapp));

        // 🎯 Mostrar modal de verificación con el mismo código
        _mostrarModalVerificacion(context, codigo, numeroTelefono);
      } catch (e) {
        print('❌ Error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error enviando código'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.height),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    width: size.width,
                    height: size.height * 0.45,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/imagen-ingreso.jpg'),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.5),
                          BlendMode.darken,
                        ),
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(25),
                        bottomRight: Radius.circular(25),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: size.height * 0.04,
                          left: size.width * 0.19,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // La E con estilo especial
                              Row(
                                children: [
                                  Text(
                                    'E',
                                    style: GoogleFonts.poppins(
                                      fontSize: size.width * 0.1,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          offset: Offset(2, 2),
                                          blurRadius: 4,
                                          color: Colors.black.withOpacity(0.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // "nvios" con estilo normal
                                  Text(
                                    'nvios',
                                    style: GoogleFonts.poppins(
                                      fontSize: size.width * 0.08,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Seguros',
                                    style: GoogleFonts.poppins(
                                      fontSize: size.width * 0.05,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Icon(
                                    Icons.attach_money_sharp,
                                    color: Colors.white,
                                    size: size.width * 0.08,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: size.height * 0.08,
                          right: size.width * 0.05,
                          child: Text(
                            'Ahora no',
                            style: GoogleFonts.poppins(
                              fontSize: size.width * 0.04,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: size.height * 0.02,
                          left: size.width * 0.27,
                          child: Row(
                            children: [
                              Positioned(
                                bottom: size.height * 0.02,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TipoUsuarioIcono(
                                      icono: Icons.person,
                                      titulo: 'Cliente',
                                      estaSeleccionado:
                                          tipoIngreso == TipoIngreso.cliente,
                                      onTap: () {
                                        setState(() {
                                          tipoIngreso = TipoIngreso.cliente;
                                        });
                                        context.go('/cliente');
                                      },
                                      size: size.width,
                                    ),
                                    TipoUsuarioIcono(
                                      icono: Icons.local_shipping,
                                      titulo: 'Cooper.',
                                      estaSeleccionado:
                                          tipoIngreso ==
                                          TipoIngreso.cooperativa,
                                      onTap: () {
                                        setState(() {
                                          tipoIngreso = TipoIngreso.cooperativa;
                                        });
                                        context.go('/cooperativa');
                                      },
                                      size: size.width,
                                    ),
                                    TipoUsuarioIcono(
                                      icono: Icons.store,
                                      titulo: 'Comerci.',
                                      estaSeleccionado:
                                          tipoIngreso ==
                                          TipoIngreso.comerciante,
                                      onTap: () {
                                        setState(() {
                                          tipoIngreso = TipoIngreso.comerciante;
                                        });
                                        context.go('/comerciante');
                                      },
                                      size: size.width,
                                    ),
                                  ],
                                ),
                              ),
                              // ... existing code ...
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: size.height * 0.47,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: size.width,
                    height: size.height * 0.3,
                    decoration: BoxDecoration(color: kTerciaryColor),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: size.height * 0.02),
                        Text(
                          'Elige como quieres ingresar',
                          style: GoogleFonts.poppins(
                            fontSize: size.width * 0.06,
                            fontWeight: FontWeight.w700,
                            color: kPrimaryColor,
                          ),
                        ),
                        SizedBox(height: size.height * 0.03),
                        // Ingreso número de teléfono con bandera boliviana
                        Container(
                          width: size.width * 0.9,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.04,
                                ),
                                height: size.height * 0.06,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: kCuartoColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(25),
                                    bottomLeft: Radius.circular(25),
                                  ),
                                ),
                                child: Text(
                                  '🇧🇴',
                                  style: TextStyle(fontSize: size.width * 0.04),
                                ),
                              ),
                              SizedBox(width: size.width * 0.02),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: size.width * 0.03,
                                  ),
                                  child: TextField(
                                    controller: controladorTelefono,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      hintText: 'Número de teléfono',
                                      border: InputBorder.none,
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: size.width * 0.035,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                    style: GoogleFonts.poppins(
                                      fontSize: size.width * 0.035,
                                      color: kPrimaryColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: size.height * 0.02),

                        BotonAutenticacion(
                          textoBoton: 'Conectar con MetaMask',
                          rutaImagen: 'assets/logo_metamask.png',
                          colorFondo: Colors.white,
                          colorTexto: kPrimaryColor,
                          alPresionar: () {
                            mostrarDialogoIngresarWallet(context);
                          },
                        ),

                        SizedBox(height: size.height * 0.02),

                        // Botón Google
                        BotonAutenticacion(
                          textoBoton: 'Continuar con Google',
                          rutaImagen: 'assets/logo_google.png',
                          colorFondo: Colors.white,
                          colorTexto: kPrimaryColor,
                          alPresionar: () async {},
                        ),

                        SizedBox(height: size.height * 0.02),

                        // Botón Facebook
                        BotonAutenticacion(
                          textoBoton: 'Iniciar sesión',
                          colorFondo: kCuartoColor,
                          colorTexto: Colors.white,
                          colorBorde: kPrimaryColor,
                          alPresionar: () {
                            _enviarCodigoYVerificar(controladorTelefono.text);
                          },
                        ),
                        // Mensaje
                        SizedBox(height: size.height * 0.04),
                        Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: size.width * 0.05,
                          ),
                          padding: EdgeInsets.all(size.width * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: size.width * 0.03,
                                color: Colors.grey.shade600,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(text: 'Al elegir ingresar con '),
                                TextSpan(
                                  text: 'Google, Facebook, MetaMask',
                                  style: GoogleFonts.poppins(
                                    fontSize: size.width * 0.03,
                                    fontWeight: FontWeight.w600,
                                    color: kPrimaryColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' o número de celular, aceptas los ',
                                ),
                                TextSpan(
                                  text: 'términos y condiciones',
                                  style: GoogleFonts.poppins(
                                    fontSize: size.width * 0.03,
                                    fontWeight: FontWeight.w600,
                                    color: kCuartoColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                TextSpan(text: ' de uso y la '),
                                TextSpan(
                                  text: 'política de privacidad',
                                  style: GoogleFonts.poppins(
                                    fontSize: size.width * 0.03,
                                    fontWeight: FontWeight.w600,
                                    color: kCuartoColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                TextSpan(text: ' de '),
                                TextSpan(
                                  text: 'Envíos Seguros.',
                                  style: GoogleFonts.poppins(
                                    fontSize: size.width * 0.03,
                                    fontWeight: FontWeight.w700,
                                    color: kPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TipoUsuarioIcono extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final bool estaSeleccionado;
  final VoidCallback? onTap;
  final double size;

  const TipoUsuarioIcono({
    super.key,
    required this.icono,
    required this.titulo,
    required this.estaSeleccionado,
    this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: size * 0.05),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(size * 0.02),
              decoration: BoxDecoration(
                color:
                    estaSeleccionado
                        ? kCuartoColor.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      estaSeleccionado
                          ? kCuartoColor.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                icono,
                size: size * 0.06,
                color: estaSeleccionado ? kCuartoColor : Colors.white,
              ),
            ),
            SizedBox(height: size * 0.005),
            Text(
              titulo,
              style: GoogleFonts.poppins(
                fontSize: size * 0.03,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
