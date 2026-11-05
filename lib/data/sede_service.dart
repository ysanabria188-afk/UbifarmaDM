import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'reporte_sede.dart';
import 'sede.dart';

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
      lista.sort((a, b) => (b.fecha ?? DateTime.now())
          .compareTo(a.fecha ?? DateTime.now()));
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

  // Edita un reporte propio (tipo, detalle y espera). La fecha no cambia.
  Future<void> editarReporte({
    required ReporteSede reporte,
    required String tipo,
    required String detalle,
    required int esperaMin,
  }) async {
    _verificarAutor(reporte);
    await _db.collection('reportes').doc(reporte.id).update({
      'tipo': tipo,
      'detalle': detalle,
      'esperaMin': esperaMin,
    });
    await _recalcularEstadoSede(reporte.sedeId);
  }

  // Borra un reporte propio.
  Future<void> borrarReporte(ReporteSede reporte) async {
    _verificarAutor(reporte);
    await _db.collection('reportes').doc(reporte.id).delete();
    await _recalcularEstadoSede(reporte.sedeId);
  }

  // Comprobación en la app. La seguridad real está en las reglas de Firestore.
  void _verificarAutor(ReporteSede r) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid != r.userId) {
      throw Exception('Solo puedes modificar tus propios reportes');
    }
  }

  // Después de editar o borrar, el estado de la sede pasa a ser el del
  // reporte de estado (normal/demorado/lleno) más reciente que quede.
  // Si no queda ninguno, vuelve a 'normal'.
  Future<void> _recalcularEstadoSede(String sedeId) async {
    final snap = await _db
        .collection('reportes')
        .where('sedeId', isEqualTo: sedeId)
        .get();
    final conEstado = snap.docs
        .map((d) => ReporteSede.fromDoc(d))
        .where((r) =>
            ['normal', 'demorado', 'lleno'].contains(r.tipo) &&
            r.fecha != null)
        .toList()
      ..sort((a, b) => b.fecha!.compareTo(a.fecha!));

    final sedeRef = _db.collection('sedes').doc(sedeId);
    if (conEstado.isEmpty) {
      await sedeRef.update({
        'estado': 'normal',
        'estadoFecha': FieldValue.delete(),
      });
    } else {
      final ultimo = conEstado.first;
      await sedeRef.update({
        'estado': ultimo.tipo,
        'estadoFecha': Timestamp.fromDate(ultimo.fecha!),
      });
    }
  }
}