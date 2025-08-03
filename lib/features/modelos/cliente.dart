class Cliente {
  String id;
  String telefono;
  String nombre;
  String email;
  String tipoUsuario;
  String walletPublica;
  String walletPrivada;

  Cliente({
    required this.id,
    required this.telefono,
    required this.nombre,
    required this.email,
    required this.tipoUsuario,
    required this.walletPublica,
    required this.walletPrivada,
  });
}

class EnviosCliente {
  String id;
  String estado;
  DateTime fechaSalida;
  DateTime fechaLlegada;
  String nombreCooperativa;
  int cantidadProductos;
  List<String> nombreProductos;
  double pesoTotal;
  List<NotificacionCliente> notificaciones;
  double totalPagado;
  Duration tiempoFalta;
  String coordenadasSalida;
  String coordenadasLlegada;
  String addressCooperativa;

  EnviosCliente({
    required this.id,
    required this.estado,
    required this.fechaSalida,
    required this.fechaLlegada,
    required this.nombreCooperativa,
    required this.cantidadProductos,
    required this.nombreProductos,
    required this.pesoTotal,
    required this.notificaciones,
    required this.totalPagado,
    required this.tiempoFalta,
    required this.coordenadasSalida,
    required this.coordenadasLlegada,
    required this.addressCooperativa,
  });
}

class NotificacionCliente {
  String id;
  String mensaje;
  DateTime fechaCreacion;
  String estado;

  NotificacionCliente({
    required this.id,
    required this.mensaje,
    required this.fechaCreacion,
    required this.estado,
  });
}

final List<EnviosCliente> envios = [
  EnviosCliente(
    id: 'E001',
    estado: 'pendiente',
    fechaSalida: DateTime(2025, 8, 1, 10),
    fechaLlegada: DateTime(2025, 8, 5, 16),
    nombreCooperativa: 'Cooperativa Andina',
    cantidadProductos: 2,
    nombreProductos: ['Smartphone', 'Cable cargador'],
    pesoTotal: 0.8,
    totalPagado: 55.0,
    tiempoFalta: Duration(days: 2),
    coordenadasSalida: '-17.783320, -63.182140',
    coordenadasLlegada: '-16.500000, -68.150000',
    notificaciones: [
      NotificacionCliente(
        id: 'N001',
        mensaje: 'Envío registrado con éxito.',
        fechaCreacion: DateTime(2025, 8, 1, 11),
        estado: 'enviado',
      ),
      NotificacionCliente(
        id: 'N002',
        mensaje: 'En preparación para el despacho.',
        fechaCreacion: DateTime(2025, 8, 2, 8),
        estado: 'enviado',
      ),
      NotificacionCliente(
        id: 'N003',
        mensaje: 'Listo para salir de Santa Cruz.',
        fechaCreacion: DateTime(2025, 8, 3, 9),
        estado: 'pendiente',
      ),
    ],
    addressCooperativa: '0x12171025674336864e164d90C539676dC5169fC4',
  ),
  EnviosCliente(
    id: 'E002',
    estado: 'pendiente',
    fechaSalida: DateTime(2025, 8, 2),
    fechaLlegada: DateTime(2025, 8, 6),
    nombreCooperativa: 'Express Norte',
    cantidadProductos: 1,
    nombreProductos: ['Audífonos Bluetooth'],
    pesoTotal: 0.3,
    totalPagado: 35.0,
    tiempoFalta: Duration(days: 3),
    coordenadasSalida: '-17.644448, -63.135418',
    coordenadasLlegada: '-17.421100, -66.177100',
    notificaciones: [
      NotificacionCliente(
        id: 'N004',
        mensaje: 'Preparando paquete para despacho.',
        fechaCreacion: DateTime(2025, 8, 2, 9),
        estado: 'pendiente',
      ),
    ],
    addressCooperativa: '0x77B7f7E65BDcF87958B99a1Adb1ADBa6F388f2aa',
  ),
  EnviosCliente(
    id: 'E003',
    estado: 'completado',
    fechaSalida: DateTime(2025, 7, 20),
    fechaLlegada: DateTime(2025, 7, 22),
    nombreCooperativa: 'Veloz Andino',
    cantidadProductos: 3,
    nombreProductos: ['Ropa', 'Cargador portátil', 'Pendrive'],
    pesoTotal: 2.1,
    totalPagado: 42.0,
    tiempoFalta: Duration.zero,
    coordenadasSalida: '-17.770000, -63.180000',
    coordenadasLlegada: '-21.535000, -64.734000',
    notificaciones: [
      NotificacionCliente(
        id: 'N005',
        mensaje: 'Envío entregado correctamente.',
        fechaCreacion: DateTime(2025, 7, 22, 13),
        estado: 'completado',
      ),
    ],
    addressCooperativa: '0x12171025674336864e164d90C539676dC5169fC4',
  ),
  EnviosCliente(
    id: 'E004',
    estado: 'cancelado',
    fechaSalida: DateTime(2025, 7, 15),
    fechaLlegada: DateTime(2025, 7, 16),
    nombreCooperativa: 'SurCargo',
    cantidadProductos: 1,
    nombreProductos: ['Tablet'],
    pesoTotal: 0.6,
    totalPagado: 50.0,
    tiempoFalta: Duration.zero,
    coordenadasSalida: '-17.761970, -63.173550',
    coordenadasLlegada: '-19.045000, -65.259000',
    notificaciones: [],
    addressCooperativa: '0x12171025674336864e164d90C539676dC5169fC4',
  ),
  EnviosCliente(
    id: 'E005',
    estado: 'pendiente',
    fechaSalida: DateTime(2025, 8, 3),
    fechaLlegada: DateTime(2025, 8, 7),
    nombreCooperativa: 'NorteEnvios',
    cantidadProductos: 2,
    nombreProductos: ['Perfume', 'Kit de maquillaje'],
    pesoTotal: 1.4,
    totalPagado: 38.0,
    tiempoFalta: Duration(days: 4),
    coordenadasSalida: '-17.810002, -63.141000',
    coordenadasLlegada: '-14.835000, -64.902000',
    notificaciones: [
      NotificacionCliente(
        id: 'N006',
        mensaje: 'Solicitud de envío recibida.',
        fechaCreacion: DateTime(2025, 8, 3),
        estado: 'pendiente',
      ),
      NotificacionCliente(
        id: 'N007',
        mensaje: 'Envío en espera de asignación de unidad.',
        fechaCreacion: DateTime(2025, 8, 4),
        estado: 'pendiente',
      ),
      NotificacionCliente(
        id: 'N008',
        mensaje: 'Próximo a salir de Santa Cruz.',
        fechaCreacion: DateTime(2025, 8, 5),
        estado: 'enviado',
      ),
    ],
    addressCooperativa: '0x77B7f7E65BDcF87958B99a1Adb1ADBa6F388f2aa',
  ),
  EnviosCliente(
    id: 'E006',
    estado: 'completado',
    fechaSalida: DateTime(2025, 7, 10),
    fechaLlegada: DateTime(2025, 7, 12),
    nombreCooperativa: 'LogiRapid',
    cantidadProductos: 2,
    nombreProductos: ['Herramientas eléctricas', 'Cinta métrica'],
    pesoTotal: 5.5,
    totalPagado: 60.0,
    tiempoFalta: Duration.zero,
    coordenadasSalida: '-17.739999, -63.195500',
    coordenadasLlegada: '-11.000000, -68.750000',
    notificaciones: [
      NotificacionCliente(
        id: 'N009',
        mensaje: 'Producto entregado en destino.',
        fechaCreacion: DateTime(2025, 7, 12, 14),
        estado: 'completado',
      ),
    ],
    addressCooperativa: '0x12171025674336864e164d90C539676dC5169fC4',
  ),
  EnviosCliente(
    id: 'E007',
    estado: 'pendiente',
    fechaSalida: DateTime(2025, 8, 2),
    fechaLlegada: DateTime(2025, 8, 6),
    nombreCooperativa: 'EcoCargo',
    cantidadProductos: 2,
    nombreProductos: ['Medicamentos', 'Termómetro digital'],
    pesoTotal: 0.9,
    totalPagado: 48.0,
    tiempoFalta: Duration(days: 2),
    coordenadasSalida: '-17.797301, -63.169367',
    coordenadasLlegada: '-17.966700, -67.106400',
    notificaciones: [
      NotificacionCliente(
        id: 'N010',
        mensaje: 'Envío en camino a Cochabamba.',
        fechaCreacion: DateTime(2025, 8, 4),
        estado: 'enviado',
      ),
      NotificacionCliente(
        id: 'N011',
        mensaje: 'Unidad se encuentra en tránsito.',
        fechaCreacion: DateTime(2025, 8, 5),
        estado: 'enviado',
      ),
      NotificacionCliente(
        id: 'N012',
        mensaje: 'Llegada estimada en menos de 24h.',
        fechaCreacion: DateTime(2025, 8, 5, 18),
        estado: 'enviado',
      ),
    ],
    addressCooperativa: '0x77B7f7E65BDcF87958B99a1Adb1ADBa6F388f2aa',
  ),
];
