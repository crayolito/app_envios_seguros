class Cooperativa {
  String id;
  String nombre;
  String direccion;
  String telefono;
  String horarioAtencion;
  List<String> promociones;
  List<String> zonaCobertura;
  List<EnvioCooperativa> envios;

  Cooperativa({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.telefono,
    required this.horarioAtencion,
    required this.promociones,
    required this.zonaCobertura,
    required this.envios,
  });
}

class EnvioCooperativa {
  String id;
  String estado;
  DateTime fechaSalida;
  DateTime fechaLlegada;
  String nombreCliente;
  String telefonoCliente;
  int cantidadProductos;
  List<String> nombreProductos;
  double pesoTotal;
  double precioTotal;

  EnvioCooperativa({
    required this.id,
    required this.estado,
    required this.fechaSalida,
    required this.fechaLlegada,
    required this.nombreCliente,
    required this.telefonoCliente,
    required this.cantidadProductos,
    required this.nombreProductos,
    required this.pesoTotal,
    required this.precioTotal,
  });
}

final List<Cooperativa> cooperativas = [
  Cooperativa(
    id: 'COOP001',
    nombre: 'Cooperativa Andina Express',
    direccion: 'Av. Banzer #1234, Santa Cruz',
    telefono: '78543210',
    horarioAtencion: 'Lun - Sab: 8:00 - 18:00',
    promociones: [
      '10% de descuento por feriados',
      'Envío gratis por compras mayores a Bs 200',
    ],
    zonaCobertura: ['Santa Cruz', 'Cochabamba', 'La Paz'],
    envios: [
      EnvioCooperativa(
        id: 'EC001',
        estado: 'pendiente',
        fechaSalida: DateTime(2025, 8, 3),
        fechaLlegada: DateTime(2025, 8, 5),
        nombreCliente: 'Juan Pérez',
        telefonoCliente: '76543210',
        cantidadProductos: 3,
        nombreProductos: ['Zapatos', 'Ropa', 'Accesorios'],
        pesoTotal: 4.2,
        precioTotal: 35.0,
      ),
      EnvioCooperativa(
        id: 'EC002',
        estado: 'completado',
        fechaSalida: DateTime(2025, 7, 28),
        fechaLlegada: DateTime(2025, 7, 30),
        nombreCliente: 'María López',
        telefonoCliente: '71234567',
        cantidadProductos: 2,
        nombreProductos: ['Libros', 'Revistas'],
        pesoTotal: 2.0,
        precioTotal: 20.0,
      ),
      EnvioCooperativa(
        id: 'EC003',
        estado: 'cancelado',
        fechaSalida: DateTime(2025, 7, 25),
        fechaLlegada: DateTime(2025, 7, 26),
        nombreCliente: 'Carlos Rojas',
        telefonoCliente: '70112233',
        cantidadProductos: 1,
        nombreProductos: ['Licuadora'],
        pesoTotal: 6.5,
        precioTotal: 50.0,
      ),
      EnvioCooperativa(
        id: 'EC004',
        estado: 'pendiente',
        fechaSalida: DateTime(2025, 8, 2),
        fechaLlegada: DateTime(2025, 8, 4),
        nombreCliente: 'Ana Flores',
        telefonoCliente: '77665544',
        cantidadProductos: 2,
        nombreProductos: ['Juguetes', 'Pelotas'],
        pesoTotal: 3.0,
        precioTotal: 30.0,
      ),
      EnvioCooperativa(
        id: 'EC005',
        estado: 'completado',
        fechaSalida: DateTime(2025, 7, 15),
        fechaLlegada: DateTime(2025, 7, 17),
        nombreCliente: 'Luis Mendoza',
        telefonoCliente: '79887766',
        cantidadProductos: 4,
        nombreProductos: ['Medicamentos', 'Insumos médicos'],
        pesoTotal: 5.5,
        precioTotal: 60.0,
      ),
      EnvioCooperativa(
        id: 'EC006',
        estado: 'pendiente',
        fechaSalida: DateTime(2025, 8, 4),
        fechaLlegada: DateTime(2025, 8, 6),
        nombreCliente: 'Carmen Rivas',
        telefonoCliente: '79998877',
        cantidadProductos: 1,
        nombreProductos: ['Cartera'],
        pesoTotal: 1.0,
        precioTotal: 15.0,
      ),
    ],
  ),
  Cooperativa(
    id: 'COOP002',
    nombre: 'TransAndes Sur',
    direccion: 'Calle Sucre #456, Tarija',
    telefono: '76432100',
    horarioAtencion: 'Lun - Vie: 8:00 - 17:00',
    promociones: ['Envíos rápidos en menos de 24h'],
    zonaCobertura: ['Tarija', 'Potosí'],
    envios: [],
  ),
  Cooperativa(
    id: 'COOP003',
    nombre: 'Envía Express',
    direccion: 'Av. Blanco Galindo #880, Cochabamba',
    telefono: '70112244',
    horarioAtencion: 'Lun - Sab: 9:00 - 18:30',
    promociones: ['2x1 en envíos pequeños', 'Descuento para estudiantes'],
    zonaCobertura: ['Cochabamba', 'Santa Cruz', 'Sucre'],
    envios: [],
  ),
  Cooperativa(
    id: 'COOP004',
    nombre: 'Logística Altiplano',
    direccion: 'Calle Murillo #987, La Paz',
    telefono: '76550987',
    horarioAtencion: 'Lun - Vie: 8:00 - 16:00',
    promociones: ['Tarifa plana en el altiplano'],
    zonaCobertura: ['La Paz', 'Oruro', 'Potosí'],
    envios: [],
  ),
  Cooperativa(
    id: 'COOP005',
    nombre: 'Norte Cargo',
    direccion: 'Av. Trinidad #212, Trinidad',
    telefono: '77889900',
    horarioAtencion: 'Lun - Sab: 7:30 - 17:30',
    promociones: ['Entrega en el mismo día en rutas locales'],
    zonaCobertura: ['Beni', 'Pando'],
    envios: [],
  ),
  Cooperativa(
    id: 'COOP006',
    nombre: 'EcoTransporte',
    direccion: 'Calle Comercio #321, Sucre',
    telefono: '73012345',
    horarioAtencion: 'Lun - Vie: 8:30 - 17:00',
    promociones: ['Servicio ecológico sin plásticos'],
    zonaCobertura: ['Chuquisaca', 'Santa Cruz', 'Tarija'],
    envios: [],
  ),
];
