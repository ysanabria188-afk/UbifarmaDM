import 'package:cloud_firestore/cloud_firestore.dart';

class ReporteSede {
  final String id;
  final String sedeId;
  final String userId;
  final String tipo;
  final String detalle;
  final int esperaMin;
  final DateTime? fecha;

  ReporteSede({
    required this.id,
    required this.sedeId,
    required this.userId,
    required this.tipo,
    required this.detalle,
    required this.esperaMin,
    this.fecha,
  });

  factory ReporteSede.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data()!;
    return ReporteSede(
      id: doc.id,
      sedeId: m['sedeId'] ?? '',
      userId: m['userId'] ?? '',
      tipo: m['tipo'] ?? 'normal',
      detalle: m['detalle'] ?? '',
      esperaMin: (m['esperaMin'] as num?)?.toInt() ?? 0,
      fecha: (m['fecha'] as Timestamp?)?.toDate(),
    );
  }

  String get fechaTexto {
    if (fecha == null) return 'hace un momento';
    final d = DateTime.now().difference(fecha!);
    if (d.inMinutes < 1) return 'hace un momento';
    if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'hace ${d.inHours} h';
    return 'hace ${d.inDays} d';
  }
}
