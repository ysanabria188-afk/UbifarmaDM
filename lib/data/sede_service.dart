import 'package:cloud_firestore/cloud_firestore.dart';
import 'sede.dart';

class SedesService {
  final _db = FirebaseFirestore.instance;

  // Todas las sedes (para el mapa general)
  Stream<List<Sede>> sedesStream() {
    return _db.collection('sedes').snapshots().map((s) {
      final lista = s.docs.map((d) => Sede.fromDoc(d)).toList();
      lista.sort((a, b) => a.nombre.compareTo(b.nombre));
      return lista;
    });
  }

  // Solo las de una empresa: 'audifarma' o 'cruzverde'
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
}