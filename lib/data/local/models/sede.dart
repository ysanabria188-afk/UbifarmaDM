import 'package:cloud_firestore/cloud_firestore.dart';

class Sede {
  final String id;
  final String nombre;
  final String empresa; // audifarma | cruzverde
  final String direccion;
  final String abre; // "07:00"
  final String cierra; // "18:00"
  final List<int> dias; // 1 = lunes ... 7 = domingo
  final String horarioTexto;
  final bool abierto24h;
  final String estado; // normal | demorado | lleno
  final double lat;
  final double lng;
  final DateTime? ultimoReporte;
  final DateTime? estadoFecha;

  Sede({
    required this.id,
    required this.nombre,
    required this.empresa,
    required this.direccion,
    required this.abre,
    required this.cierra,
    required this.dias,
    required this.horarioTexto,
    required this.abierto24h,
    required this.estado,
    required this.lat,
    required this.lng,
    this.ultimoReporte,
    this.estadoFecha,
  });

  static List<int> _leerDias(dynamic v) {
    if (v is List) return v.map((e) => (e as num).toInt()).toList();
    if (v is String) {
      return v
          .split(',')
          .map((e) => int.tryParse(e.trim()))
          .whereType<int>()
          .toList();
    }
    return [];
  }

  factory Sede.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data()!;
    final gp = m['ubicacion'] as GeoPoint;
    return Sede(
      id: doc.id,
      nombre: m['nombre'] ?? '',
      empresa: m['empresa'] ?? '',
      direccion: m['direccion'] ?? '',
      abre: m['abre'] ?? '00:00',
      cierra: m['cierra'] ?? '00:00',
      dias: _leerDias(m['dias']),
      horarioTexto: m['horarioTexto'] ?? '',
      abierto24h: m['abierto24h'] == true || m['abierto24h'] == 'true',
      estado: m['estado'] ?? 'normal',
      lat: gp.latitude,
      lng: gp.longitude,
      ultimoReporte: (m['ultimoReporte'] as Timestamp?)?.toDate(),
      estadoFecha: (m['estadoFecha'] as Timestamp?)?.toDate(),
    );
  }

  int _minutos(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  /// ¿Está abierta ahora mismo?
  bool estaAbierta([DateTime? ahora]) {
    final t = ahora ?? DateTime.now();
    if (abierto24h) return true;
    if (!dias.contains(t.weekday)) return false;

    final m = t.hour * 60 + t.minute;
    final ab = _minutos(abre);
    var ci = _minutos(cierra);
    if (ci == 0) ci = 24 * 60; // "00:00" = medianoche

    if (ci > ab) return m >= ab && m < ci;
    return m >= ab || m < ci; // el horario cruza la medianoche
  }

  /// El estado solo vale el día en que se reportó; al día siguiente vuelve a normal
  String get estadoVigente {
    final f = estadoFecha;
    if (f == null) return 'normal';
    final h = DateTime.now();
    final esHoy = f.year == h.year && f.month == h.month && f.day == h.day;
    return esHoy ? estado : 'normal';
  }

  String get estadoMostrado => estaAbierta() ? estadoVigente : 'cerrado';

  String get nombreCompleto {
    final e = empresa == 'cruzverde'
        ? 'Cruz Verde'
        : empresa[0].toUpperCase() + empresa.substring(1);
    return '$e · $nombre';
  }

  String get ultimoReporteTexto {
    if (ultimoReporte == null) return 'Sin reportes todavía';
    final d = DateTime.now().difference(ultimoReporte!);
    if (d.inMinutes < 1) return 'Último reporte hace un momento';
    if (d.inMinutes < 60) return 'Último reporte hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'Último reporte hace ${d.inHours} h';
    return 'Último reporte hace ${d.inDays} d';
  }
}
