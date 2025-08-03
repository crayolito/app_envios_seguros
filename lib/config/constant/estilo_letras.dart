import 'package:app_caserito_envios/config/constant/color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EstiloLetras {
  BuildContext context;
  EstiloLetras(this.context);

  Size get size => MediaQuery.of(context).size;

  TextStyle get tituloBienvenida => GoogleFonts.poppins(
    fontSize: size.width * 0.05,
    fontWeight: FontWeight.w600,
    color: kSecondaryColor,
  );

  TextStyle get body => Theme.of(context).textTheme.bodyLarge!;
  TextStyle get caption => Theme.of(context).textTheme.bodySmall!;
  TextStyle get button => Theme.of(context).textTheme.labelLarge!;
  TextStyle get headline => Theme.of(context).textTheme.headlineLarge!;
  TextStyle get subtitle => Theme.of(context).textTheme.titleMedium!;
}
