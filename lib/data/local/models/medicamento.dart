import 'package:cloud_firestore/cloud_firestore.dart';

/// Quita tildes y pasa a minúscula, para buscar y comparar nombres
String normalizarTexto(String s) {
  const de = 'áàäâãéèëêíìïîóòöôõúùüûñ';
  const a = 'aaaaaeeeeiiiiooooouuuun';
  var r = s.toLowerCase().trim();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], a[i]);
  }
  return r;
}

/// ID del documento a partir del nombre: evita medicamentos repetidos
String slugMedicamento(String s) =>
    normalizarTexto(s)
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

class MedicamentoItem {
  final String id;
  final String nombre;
  MedicamentoItem({required this.id, required this.nombre});

  factory MedicamentoItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    return MedicamentoItem(id: d.id, nombre: d.data()?['nombre'] ?? d.id);
  }
}

class DisponibilidadMed {
  final String medId;
  final bool disponible;
  final DateTime? fecha;
  DisponibilidadMed({
    required this.medId,
    required this.disponible,
    this.fecha,
  });

  factory DisponibilidadMed.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return DisponibilidadMed(
      medId: m['medId'] ?? '',
      disponible: m['disponible'] == true,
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
