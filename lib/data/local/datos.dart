class Reporte {
  final String tipo; // lleno, demorado, normal, falta_medicamento, queja
  final String detalle;
  final int esperaMin;
  final DateTime fecha;
  Reporte(this.tipo, this.detalle, this.esperaMin, this.fecha);
}

class Sede {
  final String nombre, direccion, gestora, horario;
  String estado; // normal, demorado, lleno
  final List<Reporte> reportes;
  Sede(
    this.nombre,
    this.direccion,
    this.gestora,
    this.horario,
    this.estado,
    this.reportes,
  );
}

class Testimonio {
  final String autor, texto, sede;
  Testimonio(this.autor, this.texto, this.sede);
}

String hace(DateTime f) {
  final m = DateTime.now().difference(f).inMinutes;
  if (m < 1) return 'hace un momento';
  if (m < 60) return 'hace $m min';
  return 'hace ${m ~/ 60} h';
}

final List<Sede> sedes = [
  Sede(
    'Sede Centro',
    'Calle 10 # 5-20',
    'Gestora Salud Ya',
    'Lun-Vie 7:00-17:00',
    'lleno',
    [
      Reporte(
        'lleno',
        'Fila hasta la puerta',
        120,
        DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      Reporte(
        'falta_medicamento',
        'No hay losartán 50 mg',
        0,
        DateTime.now().subtract(const Duration(minutes: 40)),
      ),
    ],
  ),
  Sede(
    'Sede Norte',
    'Carrera 15 # 100-30',
    'Gestora Salud Ya',
    'Lun-Sáb 8:00-16:00',
    'demorado',
    [
      Reporte(
        'demorado',
        'Sistema lento, esperé 1 hora',
        60,
        DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ],
  ),
  Sede(
    'Sede Sur',
    'Avenida 68 # 40-12',
    'Farmacia Vida',
    'Lun-Vie 7:00-15:00',
    'normal',
    [],
  ),
];

final List<Testimonio> testimonios = [
  Testimonio(
    'María P.',
    'Llegué y la fila era de 2 horas. Con la app me habría ahorrado el viaje.',
    'Sede Centro',
  ),
  Testimonio(
    'Carlos R.',
    'Me entregaron el medicamento incompleto y nadie avisó.',
    'Sede Norte',
  ),
];
