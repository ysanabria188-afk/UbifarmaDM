import 'package:flutter/material.dart';
import '../data/datos.dart';
import 'confirmacion_screen.dart';

class NuevoReporteScreen extends StatefulWidget {
  final Sede sede;
  const NuevoReporteScreen({super.key, required this.sede});
  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _detalle = TextEditingController();
  String _tipo = 'lleno';
  double _espera = 0;
  String? _error;

  static const _tipos = {
    'normal': 'Normal',
    'demorado': 'Demorado',
    'lleno': 'Lleno',
    'falta_medicamento': 'Falta medicamento',
    'queja': 'Queja',
  };

  void _enviar() {
    if (_detalle.text.trim().isEmpty) {
      setState(() => _error = 'Cuéntanos brevemente qué pasa');
      return;
    }
    final s = widget.sede;
    s.reportes.add(
        Reporte(_tipo, _detalle.text.trim(), _espera.round(), DateTime.now()));
    if (_tipo == 'normal' || _tipo == 'demorado' || _tipo == 'lleno') {
      s.estado = _tipo;
    }
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => ConfirmacionScreen(sede: s)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reportar en ${widget.sede.nombre}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('¿Qué quieres reportar?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _tipos.entries
                .map((e) => ChoiceChip(
                      label: Text(e.value),
                      selected: _tipo == e.key,
                      onSelected: (_) => setState(() => _tipo = e.key),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _detalle,
            maxLines: 3,
            decoration: InputDecoration(
                labelText: 'Detalle',
                hintText: 'Ej: fila hasta la puerta, no hay losartán',
                errorText: _error,
                border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          Text('Tiempo de espera: ${_espera.round()} min'),
          Slider(
            value: _espera,
            min: 0,
            max: 240,
            divisions: 16,
            label: '${_espera.round()} min',
            onChanged: (v) => setState(() => _espera = v),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar reporte')),
          ),
        ],
      ),
    );
  }
}