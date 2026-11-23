import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../local/models/medicamento.dart';
import '../local/models/sede.dart';

class MedicamentosService {
  final _db = FirebaseFirestore.instance;

  // Lista general de medicamentos (la misma para todas las sedes)
  Stream<List<MedicamentoItem>> catalogo() {
    return _db.collection('medicamentos').snapshots().map((s) {
      final l = s.docs.map((d) => MedicamentoItem.fromDoc(d)).toList();
      l.sort(
        (a, b) =>
            normalizarTexto(a.nombre).compareTo(normalizarTexto(b.nombre)),
      );
      return l;
    });
  }

  // Reportes de disponibilidad de UNA sede, por medicamento
  Stream<Map<String, DisponibilidadMed>> disponibilidadDeSede(String sedeId) {
    return _db
        .collection('disponibilidad')
        .where('sedeId', isEqualTo: sedeId)
        .snapshots()
        .map((s) {
          final m = <String, DisponibilidadMed>{};
          for (final d in s.docs) {
            final x = DisponibilidadMed.fromDoc(d);
            m[x.medId] = x;
          }
          return m;
        });
  }

  Future<User> _usuario() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (user == null) throw Exception('No se pudo identificar al usuario');
    return user;
  }

  /// Devuelve true si lo creó, false si ya existía
  Future<bool> agregarMedicamento(String nombre) async {
    final limpio = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
    final id = slugMedicamento(limpio);
    if (limpio.length < 2 || id.isEmpty) {
      throw Exception('Escribe un nombre válido');
    }
    final user = await _usuario();
    final ref = _db.collection('medicamentos').doc(id);
    if ((await ref.get()).exists) return false;
    await ref.set({
      'nombre': limpio,
      'creadoPor': user.uid,
      'fecha': FieldValue.serverTimestamp(),
    });
    return true;
  }

  Future<void> reportarDisponibilidad({
    required Sede sede,
    required MedicamentoItem med,
    required bool disponible,
  }) async {
    final user = await _usuario();
    final batch = _db.batch();

    batch.set(_db.collection('disponibilidad').doc('${sede.id}__${med.id}'), {
      'sedeId': sede.id,
      'medId': med.id,
      'medNombre': med.nombre,
      'disponible': disponible,
      'userId': user.uid,
      'fecha': FieldValue.serverTimestamp(),
    });

    // Si no hay, también queda como reporte "Falta medicamento"
    if (!disponible) {
      batch.set(_db.collection('reportes').doc(), {
        'sedeId': sede.id,
        'userId': user.uid,
        'tipo': 'falta_medicamento',
        'detalle': med.nombre,
        'esperaMin': 0,
        'fecha': FieldValue.serverTimestamp(),
      });
      batch.update(_db.collection('sedes').doc(sede.id), {
        'ultimoReporte': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}
