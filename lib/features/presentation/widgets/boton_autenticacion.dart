import 'package:app_caserito_envios/config/constant/color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BotonAutenticacion extends StatelessWidget {
  final String textoBoton;
  final String? rutaImagen;
  final IconData? icono;
  final Color colorFondo;
  final Color colorTexto;
  final Color? colorBorde;
  final VoidCallback? alPresionar;

  const BotonAutenticacion({
    Key? key,
    required this.textoBoton,
    this.rutaImagen,
    this.icono,
    this.colorFondo = Colors.white,
    this.colorTexto = kPrimaryColor,
    this.colorBorde,
    this.alPresionar,
  }) : assert(
         rutaImagen != null || icono != null || true,
         'Debe proporcionar rutaImagen o icono',
       ),
       super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        width: size.width * 0.9,
        height: size.height * 0.06,
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: colorBorde ?? Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mostrar imagen o icono
            if (rutaImagen != null)
              Image.asset(rutaImagen!, width: size.width * 0.08)
            else if (icono != null)
              Icon(icono, color: colorTexto, size: size.width * 0.05),

            SizedBox(width: size.width * 0.02),

            Text(
              textoBoton,
              style: GoogleFonts.poppins(
                fontSize: size.width * 0.035,
                fontWeight: FontWeight.w600,
                color: colorTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
