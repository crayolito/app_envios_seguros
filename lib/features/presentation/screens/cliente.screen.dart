import 'dart:convert';
import 'dart:math';

import 'package:app_caserito_envios/config/blocs/auth/auth_bloc.dart';
import 'package:app_caserito_envios/config/constant/color.dart';
import 'package:app_caserito_envios/config/constant/estilo_letras.dart';
import 'package:app_caserito_envios/config/services/contrato_service.dart';
import 'package:app_caserito_envios/features/modelos/cliente.dart';
import 'package:app_caserito_envios/features/modelos/cooperativa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class ClienteScreen extends StatefulWidget {
  const ClienteScreen({super.key});

  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final estilo = EstiloLetras(context);

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        color: kTerciaryColor,
        child: Stack(
          children: [
            // Sección superior con información de la cooperativa
            SeccionSuperiorCliente(),
            // Sección inferior con lista de envíos
            SeccionInferiorCliente(),
          ],
        ),
      ),
    );
  }
}

class SeccionInferiorCliente extends StatefulWidget {
  const SeccionInferiorCliente({super.key});

  @override
  State<SeccionInferiorCliente> createState() => _SeccionInferiorClienteState();
}

class _SeccionInferiorClienteState extends State<SeccionInferiorCliente> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final estilo = EstiloLetras(context);

    Widget _construirIconoAccion(
      IconData icono,
      VoidCallback onTap, {
      bool tieneNotificacion = false,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kTerciaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: kSecondaryColor, size: 18),
            ),
            if (tieneNotificacion)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    Color _obtenerColorEstado(String estado) {
      switch (estado) {
        case 'pendiente':
          return Colors.orange;
        case 'completado':
          return Colors.green;
        case 'cancelado':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    IconData _obtenerIconoEstado(String estado) {
      switch (estado) {
        case 'pendiente':
          return Icons.schedule;
        case 'completado':
          return Icons.check_circle;
        case 'cancelado':
          return Icons.cancel;
        default:
          return Icons.info;
      }
    }

    String _obtenerMes(int mes) {
      final meses = [
        'Ene',
        'Feb',
        'Mar',
        'Abr',
        'May',
        'Jun',
        'Jul',
        'Ago',
        'Sep',
        'Oct',
        'Nov',
        'Dic',
      ];
      return meses[mes - 1];
    }

    String _formatearFecha(DateTime fecha) {
      return '${fecha.day} ${_obtenerMes(fecha.month)} ${fecha.year}';
    }

    void _cambiarEstadoNotificacion(
      NotificacionCliente notificacion,
      String nuevoEstado,
    ) {
      setState(() {
        notificacion.estado = nuevoEstado;
      });
    }

    // Función para formatear el estado de la notificación
    String _formatearEstadoNotificacion(String estado) {
      switch (estado) {
        case 'enviado':
          return 'Enviado';
        case 'pendiente':
          return 'Pendiente';
        case 'confirmado':
          return 'Confirmado';
        case 'rechazado':
          return 'Rechazado';
        default:
          return 'Desconocido';
      }
    }

    // Función para obtener el color del estado de la notificación
    Color _obtenerColorEstadoNotificacion(String estado) {
      switch (estado) {
        case 'enviado':
        case 'pendiente':
          return Colors.orange;
        case 'confirmado':
          return Colors.green;
        case 'rechazado':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    // Función para obtener el icono del estado de la notificación
    IconData _obtenerIconoEstadoNotificacion(String estado) {
      switch (estado) {
        case 'enviado':
        case 'pendiente':
          return Icons.schedule;
        case 'confirmado':
          return Icons.check_circle;
        case 'rechazado':
          return Icons.cancel;
        default:
          return Icons.info;
      }
    }

    void _mostrarMensajeConfirmacion(String mensaje) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mensaje,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }

    void _mostrarNotificacionEnvio(EnviosCliente envio) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(Icons.notifications, color: kSecondaryColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notificaciones del Envío #${envio.id}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300, // Aumenté la altura para los botones individuales
                child:
                    envio.notificaciones.isEmpty
                        ? Center(
                          child: Text(
                            'No hay notificaciones',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        )
                        : ListView.builder(
                          itemCount: envio.notificaciones.length,
                          itemBuilder: (context, index) {
                            final notif = envio.notificaciones[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _obtenerColorEstadoNotificacion(
                                    notif.estado,
                                  ).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Encabezado de la notificación
                                  Row(
                                    children: [
                                      Icon(
                                        _obtenerIconoEstadoNotificacion(
                                          notif.estado,
                                        ),
                                        color: _obtenerColorEstadoNotificacion(
                                          notif.estado,
                                        ),
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          notif.mensaje,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  // Fecha de la notificación
                                  Text(
                                    _formatearFecha(notif.fechaCreacion),
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  // Estado actual
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _obtenerColorEstadoNotificacion(
                                        notif.estado,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Estado: ${_formatearEstadoNotificacion(notif.estado)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: _obtenerColorEstadoNotificacion(
                                          notif.estado,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  // Botones de acción (solo para notificaciones no confirmadas)
                                  if (notif.estado == 'enviado' ||
                                      notif.estado == 'pendiente') ...[
                                    SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              _cambiarEstadoNotificacion(
                                                notif,
                                                'confirmado',
                                              );
                                              _mostrarMensajeConfirmacion(
                                                'Notificación confirmada',
                                              );
                                            },
                                            icon: Icon(Icons.check, size: 16),
                                            label: Text(
                                              'Confirmar',
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                vertical: 6,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              _cambiarEstadoNotificacion(
                                                notif,
                                                'rechazado',
                                              );
                                              _mostrarMensajeConfirmacion(
                                                'Notificación rechazada',
                                              );
                                            },
                                            icon: Icon(Icons.close, size: 16),
                                            label: Text(
                                              'Rechazar',
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                vertical: 6,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cerrar',
                    style: GoogleFonts.poppins(color: kSecondaryColor),
                  ),
                ),
              ],
            ),
      );
    }

    Widget _construirItemDetalle(String titulo, String valor) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              titulo,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              valor,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    List<LatLng> _decodificarPolyline(String encoded) {
      List<PointLatLng> result = PolylinePoints.decodePolyline(encoded);
      return result
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();
    }

    LatLngBounds _calcularBounds(
      LatLng origen,
      LatLng destino,
      List<LatLng> puntos,
    ) {
      double minLat = origen.latitude;
      double maxLat = origen.latitude;
      double minLng = origen.longitude;
      double maxLng = origen.longitude;

      // Incluir destino
      minLat = min(minLat, destino.latitude);
      maxLat = max(maxLat, destino.latitude);
      minLng = min(minLng, destino.longitude);
      maxLng = max(maxLng, destino.longitude);

      // Incluir todos los puntos de la ruta
      for (var punto in puntos) {
        minLat = min(minLat, punto.latitude);
        maxLat = max(maxLat, punto.latitude);
        minLng = min(minLng, punto.longitude);
        maxLng = max(maxLng, punto.longitude);
      }

      return LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );
    }

    // Función para obtener y dibujar la ruta
    Future<void> _dibujarRuta(
      GoogleMapController controller,
      LatLng origen,
      LatLng destino,
    ) async {
      try {
        // Obtener la ruta desde Google Directions API
        final String url =
            'https://maps.googleapis.com/maps/api/directions/json?'
            'origin=${origen.latitude},${origen.longitude}&'
            'destination=${destino.latitude},${destino.longitude}&'
            'key=AIzaSyA8E7sfmMkSDKDl-thYSxeVPzfiD374YNs';

        final response = await http.get(Uri.parse(url));
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final List<LatLng> puntosRuta = [];

          // Decodificar los puntos de la ruta
          final List<dynamic> steps = data['routes'][0]['legs'][0]['steps'];

          for (var step in steps) {
            final String polyline = step['polyline']['points'];
            final List<LatLng> puntos = _decodificarPolyline(polyline);
            puntosRuta.addAll(puntos);
          }

          // Ajustar la cámara para mostrar toda la ruta
          controller.animateCamera(
            CameraUpdate.newLatLngBounds(
              _calcularBounds(origen, destino, puntosRuta),
              50,
            ),
          );
        }
      } catch (e) {
        print('Error al obtener la ruta: $e');
      }
    }

    Widget _construirMapaRuta({
      required LatLng puntoPartida,
      required LatLng puntoLlegada,
    }) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              target: puntoPartida,
              zoom: 12,
            ),
            markers: {
              Marker(
                markerId: MarkerId('partida'),
                position: puntoPartida,
                infoWindow: InfoWindow(title: 'Punto de Partida'),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen,
                ),
              ),
              Marker(
                markerId: MarkerId('llegada'),
                position: puntoLlegada,
                infoWindow: InfoWindow(title: 'Punto de Llegada'),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
            },
            polylines: {
              Polyline(
                polylineId: PolylineId('ruta'),
                points: [], // Se llenará con los puntos de la ruta
                color: kSecondaryColor,
                width: 4,
              ),
            },
            onMapCreated: (GoogleMapController controller) {
              _dibujarRuta(controller, puntoPartida, puntoLlegada);
            },
          ),
        ),
      );
    }

    Widget _construirDetalleEnvio(EnviosCliente envio) {
      final size = MediaQuery.of(context).size;

      return Container(
        height: size.height * 0.8,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Barra superior
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCuartoColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Detalle del Envío #${envio.id}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
            ),
            // Contenido del detalle
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _construirItemDetalle(
                      'Cooperativa',
                      envio.nombreCooperativa,
                    ),
                    _construirItemDetalle('Estado', envio.estado.toUpperCase()),
                    _construirItemDetalle(
                      'Fecha de Salida',
                      _formatearFecha(envio.fechaSalida),
                    ),
                    _construirItemDetalle(
                      'Fecha de Llegada',
                      _formatearFecha(envio.fechaLlegada),
                    ),
                    _construirItemDetalle(
                      'Productos',
                      '${envio.cantidadProductos} items',
                    ),
                    _construirItemDetalle(
                      'Peso Total',
                      '${envio.pesoTotal} kg',
                    ),
                    _construirItemDetalle(
                      'Total Pagado',
                      'Bs ${envio.totalPagado}',
                    ),
                    SizedBox(height: 20),

                    // Lista de productos
                    if (envio.nombreProductos.isNotEmpty) ...[
                      Text(
                        'Productos:',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: kSecondaryColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      ...envio.nombreProductos.map(
                        (producto) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Text(
                                producto,
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                    ],

                    _construirMapaRuta(
                      puntoPartida: LatLng(
                        double.parse(envio.coordenadasSalida.split(',')[0]),
                        double.parse(envio.coordenadasSalida.split(',')[1]),
                      ), // Coordenadas de Santa Cruz
                      puntoLlegada: LatLng(
                        double.parse(envio.coordenadasLlegada.split(',')[0]),
                        double.parse(envio.coordenadasLlegada.split(',')[1]),
                      ), // Coordenadas de destino
                    ),

                    SizedBox(height: 20),

                    // Código QR (solo para envíos pendientes)
                    if (envio.estado == 'pendiente') ...[
                      Container(
                        width: size.width * 0.9,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kTerciaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Código QR',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: kSecondaryColor,
                              ),
                            ),
                            SizedBox(height: size.height * 0.02),
                            Container(
                              width: size.width * 0.5,
                              height: size.width * 0.5,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.asset(
                                'assets/codigo_qr_prueba.jpg',
                                width: size.width * 0.5,
                                height: size.width * 0.5,
                              ),
                            ),
                            SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(Icons.download),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kSecondaryColor,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    try {
                                      // 1. Verificar balance antes de crear escrow
                                      final balance =
                                          await ContratoServicio.obtenerBalanceSepolia(
                                            '0x742d35Cc6634C0532925a3b8D4C9db96C4b4d8b6',
                                          );
                                      print('💰 Balance actual: $balance ETH');

                                      // 2. Crear escrow con todos los parámetros optimizados
                                      final hashTransaccion =
                                          await ContratoServicio.crearEscrowCompleto(
                                            direccionContrato:
                                                '0x7b4907bAEE79824e2ca3066456d5dfabDd47b72f',
                                            clavePrivada:
                                                '0x36dee898c6a49ba5760514c3afd5184adb5967ede6bab459af9ff89e9140e694', // Tu clave privada
                                            direccionNegocio:
                                                envio.addressCooperativa,
                                            descripcion: envio.nombreProductos
                                                .join(', '),
                                            montoETH: 0.0001, // 0.01 ETH
                                          );

                                      print(
                                        '✅ Transacción completada: $hashTransaccion',
                                      );
                                    } catch (e) {
                                      print('❌ Error: $e');
                                    }
                                  },
                                  icon: Icon(Icons.payment),
                                  label: Text(
                                    'Confirmar Pago',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    void _mostrarDetalleEnvio(EnviosCliente envio) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => _construirDetalleEnvio(envio),
      );
    }

    Widget _construirTarjetaEnvio(
      Size size,
      EstiloLetras estilo,
      EnviosCliente envio,
    ) {
      Color colorEstado = _obtenerColorEstado(envio.estado);
      IconData iconoEstado = _obtenerIconoEstado(envio.estado);

      return Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Estado del envío
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorEstado.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(iconoEstado, color: colorEstado, size: 24),
            ),
            SizedBox(width: 16),
            // Información del envío
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Envío #${envio.id}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kSecondaryColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    envio.nombreCooperativa,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Llegada: ${_formatearFecha(envio.fechaLlegada)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            // Iconos de acción
            Column(
              children: [
                _construirIconoAccion(
                  Icons.info_outline,
                  () => _mostrarDetalleEnvio(envio),
                ),
                SizedBox(height: 8),
                _construirIconoAccion(
                  Icons.notifications_outlined,
                  () => _mostrarNotificacionEnvio(envio),
                  tieneNotificacion: envio.notificaciones.isNotEmpty,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Positioned(
      top: size.height * 0.45,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
        width: size.width,
        height: size.height * 0.55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: size.height * 0.02),
            Text(
              'Mis Envíos',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: kSecondaryColor,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: envios.length,
                itemBuilder: (context, indice) {
                  return _construirTarjetaEnvio(size, estilo, envios[indice]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SeccionSuperiorCliente extends StatefulWidget {
  const SeccionSuperiorCliente({super.key});

  @override
  State<SeccionSuperiorCliente> createState() => _SeccionSuperiorClienteState();
}

class _SeccionSuperiorClienteState extends State<SeccionSuperiorCliente> {
  final TextEditingController controladorBusqueda = TextEditingController();
  late AuthBloc authBloc;

  int _indiceCarrusel = 0;
  late PageController _controladorCarrusel;

  @override
  void initState() {
    super.initState();
    _controladorCarrusel = PageController(); // Inicializar el controlador
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    authBloc = BlocProvider.of<AuthBloc>(context);
  }

  @override
  void dispose() {
    _controladorCarrusel.dispose(); // Limpiar el controlador
    super.dispose();
  }

  Widget _construirBarraSuperior(Size size, EstiloLetras estilo) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // API Key pública
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.key, size: 16, color: kSecondaryColor),
              SizedBox(width: 6),
              SizedBox(
                width: 100,
                child: Text(
                  authBloc.state.cliente!.walletPublica.length > 10
                      ? '${authBloc.state.cliente!.walletPublica.substring(0, 10)}...'
                      : authBloc.state.cliente!.walletPublica,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  softWrap: false,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: kSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Iconos de notificación y detalles
        Row(
          children: [
            _construirIconoCircular(size, Icons.notifications_outlined, () {}),
            SizedBox(width: 12),
            _construirIconoCircular(size, Icons.info_outline, () {}),
          ],
        ),
      ],
    );
  }

  Widget _construirBarraBusqueda(Size size, EstiloLetras estilo) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controladorBusqueda,
              decoration: InputDecoration(
                hintText: 'Comercio o cooperativa...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                border: InputBorder.none,
                icon: Icon(Icons.search, color: kSecondaryColor),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kSecondaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.filter_list, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _construirCarruselCooperativas(Size size, EstiloLetras estilo) {
    return Container(
      height: size.height * 0.25,
      child: Column(
        children: [
          // Carrusel principal
          Expanded(
            child: PageView.builder(
              controller: _controladorCarrusel, // Agregar el controlador
              itemCount: cooperativas.length,
              onPageChanged: (indice) {
                setState(() {
                  _indiceCarrusel = indice; // Actualizar el índice
                });
              },
              itemBuilder: (context, indice) {
                return _construirTarjetaCooperativa(
                  size,
                  estilo,
                  cooperativas[indice],
                );
              },
            ),
          ),
          // Indicadores de página
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              cooperativas.length,
              (indice) => Container(
                margin: EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      _indiceCarrusel == indice
                          ? kSecondaryColor
                          : Colors.grey.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirIconoCircular(
    Size size,
    IconData icono,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icono, color: kSecondaryColor, size: 20),
      ),
    );
  }

  Widget _construirTarjetaCooperativa(
    Size size,
    EstiloLetras estilo,
    Cooperativa cooperativa,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(size.width * 0.2),
        ),
      ),
      child: Row(
        children: [
          // Información de la cooperativa
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cooperativa.nombre,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kSecondaryColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Text(
                    cooperativa.direccion,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    cooperativa.horarioAtencion,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kSecondaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      'Ver Detalles',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Imagen de la cooperativa
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(size.width * 0.2),
                ),
                image: DecorationImage(
                  image: AssetImage('assets/imagen-ingreso.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final estilo = EstiloLetras(context);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        width: size.width,
        height: size.height * 0.45,
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
        decoration: BoxDecoration(
          color: kCuartoColor,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(size.width * 0.32),
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: size.height * 0.05),
            _construirBarraSuperior(size, estilo),
            SizedBox(height: size.height * 0.02),
            _construirBarraBusqueda(size, estilo),
            SizedBox(height: size.height * 0.02),
            _construirCarruselCooperativas(size, estilo),
          ],
        ),
      ),
    );
  }
}
