import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../local/models/reporte_sede.dart';
import '../local/models/sede.dart';

class SedesService {
  final _db = FirebaseFirestore.instance;

  Stream<List<Sede>> sedesStream() {
    return _db.collection('sedes').snapshots().map((s) {
      final lista = s.docs.map((d) => Sede.fromDoc(d)).toList();
      lista.sort((a, b) => a.nombre.compareTo(b.nombre));
      return lista;
    });
  }

  Stream<List<Sede>> sedesPorEmpresa(String empresa) {
    return _db
        .collection('sedes')
        .where('empresa', isEqualTo: empresa)
        .snapshots()
        .map((s) {
          final lista = s.docs.map((d) => Sede.fromDoc(d)).toList();
          lista.sort((a, b) => a.nombre.compareTo(b.nombre));
          return lista;
        });
  }

  // Reportes de una sede, del más nuevo al más viejo
  Stream<List<ReporteSede>> reportesDeSede(String sedeId) {
    return _db
        .collection('reportes')
        .where('sedeId', isEqualTo: sedeId)
        .snapshots()
        .map((s) {
          final lista = s.docs.map((d) => ReporteSede.fromDoc(d)).toList();
          lista.sort(
            (a, b) => (b.fecha ?? DateTime.now()).compareTo(
              a.fecha ?? DateTime.now(),
            ),
          );
          return lista;
        });
  }

  // Guarda el reporte y actualiza el estado del día de la sede
  Future<void> reportar({
    required String sedeId,
    required String tipo,
    String detalle = '',
    int esperaMin = 0,
  }) async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (user == null) throw Exception('No se pudo identificar al usuario');

    final batch = _db.batch();

    batch.set(_db.collection('reportes').doc(), {
      'sedeId': sedeId,
      'userId': user.uid,
      'tipo': tipo,
      'detalle': detalle,
      'esperaMin': esperaMin,
      'fecha': FieldValue.serverTimestamp(),
    });

    final cambios = <String, dynamic>{
      'ultimoReporte': FieldValue.serverTimestamp(),
    };
    if (['normal', 'demorado', 'lleno'].contains(tipo)) {
      cambios['estado'] = tipo;
      cambios['estadoFecha'] = FieldValue.serverTimestamp();
    }
    batch.update(_db.collection('sedes').doc(sedeId), cambios);

    await batch.commit();
  }
}
