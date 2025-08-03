import 'package:app_caserito_envios/config/constant/color.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class BienvenidaScreen extends StatefulWidget {
  const BienvenidaScreen({super.key});

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

class _BienvenidaScreenState extends State<BienvenidaScreen>
    with TickerProviderStateMixin {
  late AnimationController _controladorLogo;
  late AnimationController _controladorTexto;
  late Animation<double> _animacionEscala;
  late Animation<double> _animacionFade;
  late Animation<double> _animacionRotacion;

  @override
  void initState() {
    super.initState();

    _controladorLogo = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _controladorTexto = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _animacionEscala = CurvedAnimation(
      parent: _controladorLogo,
      curve: Curves.elasticOut,
    );

    _animacionRotacion = Tween<double>(
      begin: -0.15,
      end: 0.15,
    ).chain(CurveTween(curve: Curves.elasticInOut)).animate(_controladorLogo);

    _animacionFade = CurvedAnimation(
      parent: _controladorTexto,
      curve: Curves.easeInOut,
    );

    _iniciarAnimaciones();
    _navegarDespuesDe2Segundos();
  }

  void _iniciarAnimaciones() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _controladorLogo.forward();
    await Future.delayed(const Duration(milliseconds: 350));
    _controladorTexto.forward();
  }

  void _navegarDespuesDe2Segundos() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      context.go('/ingreso');
    }
  }

  @override
  void dispose() {
    _controladorLogo.dispose();
    _controladorTexto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final ancho = size.width;
    final alto = size.height;

    return Scaffold(
      backgroundColor: kCuartoColor,
      body: Container(
        width: ancho,
        height: alto,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kCuartoColor, kSecondaryColor.withOpacity(0.85)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo animado con icono de dinero
              AnimatedBuilder(
                animation: _animacionRotacion,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _animacionRotacion.value,
                    child: ScaleTransition(
                      scale: _animacionEscala,
                      child: Container(
                        width: ancho * 0.26,
                        height: ancho * 0.26,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: kSecondaryColor.withOpacity(0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.attach_money_rounded,
                            color: kCuartoColor,
                            size: ancho * 0.15,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: alto * 0.06),

              // Título principal
              FadeTransition(
                opacity: _animacionFade,
                child: Text(
                  'Envíos Seguros',
                  style: GoogleFonts.poppins(
                    fontSize: ancho * 0.085,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color: kSecondaryColor.withOpacity(0.25),
                        blurRadius: 7,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: alto * 0.018),

              // Subtítulo
              FadeTransition(
                opacity: _animacionFade,
                child: Text(
                  'Tu dinero y tus envíos, siempre protegidos',
                  style: GoogleFonts.poppins(
                    fontSize: ancho * 0.045,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.92),
                    letterSpacing: 0.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: alto * 0.09),

              // Indicador de carga elegante
              FadeTransition(
                opacity: _animacionFade,
                child: SizedBox(
                  width: ancho * 0.09,
                  height: ancho * 0.09,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    backgroundColor: Colors.white.withOpacity(0.22),
                    strokeWidth: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
