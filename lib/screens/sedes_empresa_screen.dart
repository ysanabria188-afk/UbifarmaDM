import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/sede.dart';
import '../data/sede_service.dart';
import 'reportar_sede_screen.dart';   
import 'reportes_sede_screen.dart';   

const _navy = Color(0xFF020F36);
const _crema = Color(0xFFFFFBE6);

Color _colorEstado(String e) {
  switch (e) {
    case 'lleno':
      return const Color(0xFF9B1C1C);
    case 'demorado':
      return const Color(0xFFFFC041);
    case 'cerrado':
      return const Color(0xFF6B7280);
    default:
      return const Color(0xFFB6F000);
  }
}

String _textoEstado(String e) {
  switch (e) {
    case 'lleno':
      return 'Lleno';
    case 'demorado':
      return 'Demorado';
    case 'cerrado':
      return 'Cerrado';
    default:
      return 'Normal';
  }
}

class SedesEmpresaScreen extends StatefulWidget {
  final String empresa;
  final String nombreEmpresa;
  const SedesEmpresaScreen(
      {super.key, required this.empresa, required this.nombreEmpresa});

  @override
  State<SedesEmpresaScreen> createState() => _SedesEmpresaScreenState();
}

class _SedesEmpresaScreenState extends State<SedesEmpresaScreen> {
  late final Stream<List<Sede>> _stream;
  Timer? _reloj;
  bool _verMapa = false;
  String _busqueda = '';
  String _filtro = 'todas';

  @override
  void initState() {
    super.initState();
    _stream = SedesService().sedesPorEmpresa(widget.empresa);
    _reloj = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _crema,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: Text('Sedes ${widget.nombreEmpresa}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, icon: Icon(Icons.list), label: Text('Lista')),
                ButtonSegment(value: true, icon: Icon(Icons.map), label: Text('Mapa')),
              ],
              selected: {_verMapa},
              onSelectionChanged: (s) => setState(() => _verMapa = s.first),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Sede>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final todas = snap.data!;
                if (_verMapa) {
                  return _MapaSedes(
                    sedes: todas,
                    onTap: (s) => _mostrarResumen(context, s),
                  );
                }
                return _lista(todas);
              },
            ),
          ),
        ],
      ),
    );
  }


  Widget _lista(List<Sede> todas) {
    final q = _busqueda.toLowerCase();
    final sedes = todas.where((s) {
      final okEstado = _filtro == 'todas' || s.estadoMostrado == _filtro;
      final okTexto = q.isEmpty ||
          s.nombre.toLowerCase().contains(q) ||
          s.direccion.toLowerCase().contains(q);
      return okEstado && okTexto;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            onChanged: (v) => setState(() => _busqueda = v),
            decoration: InputDecoration(
              hintText: 'Buscar sede o dirección',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _navy, width: 1.5),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: ['todas', 'normal', 'demorado', 'lleno', 'cerrado']
                .map((f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f == 'todas' ? 'Todas' : _textoEstado(f)),
                        selected: _filtro == f,
                        selectedColor: const Color(0xFFB6F000),
                        onSelected: (_) => setState(() => _filtro = f),
                      ),
                    ))
                .toList(),
          ),
        ),
        Expanded(
          child: sedes.isEmpty
              ? const Center(child: Text('No hay sedes con ese filtro'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: sedes.length,
                  itemBuilder: (_, i) => _tarjeta(sedes[i]),
                ),
        ),
      ],
    );
  }

  Widget _tarjeta(Sede s) {
    return GestureDetector(
      onTap: () => _mostrarResumen(context, s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _navy, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s.nombre,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                _Insignia(estado: s.estadoMostrado),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.direccion),
            Text(s.horarioTexto),
            const SizedBox(height: 6),
            Text(s.ultimoReporteTexto,
                style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  void _mostrarResumen(BuildContext context, Sede s) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s.nombreCompleto,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                _Insignia(estado: s.estadoMostrado),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.direccion),
            Text(s.horarioTexto),
            Text(s.ultimoReporteTexto),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.campaign),
                    label: const Text('Reportar'),
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ReportarSedeScreen(sede: s)),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.forum),
                    label: const Text('Ver reportes'),
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ReportesSedeScreen(sede: s)),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.directions),
                label: const Text('Cómo llegar'),
                onPressed: () => launchUrl(
                  Uri.parse(
                      'https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lng}'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}  

class _Insignia extends StatelessWidget {
  final String estado;
  const _Insignia({required this.estado});

  @override
  Widget build(BuildContext context) {
    final oscuro = estado == 'lleno' || estado == 'cerrado';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _colorEstado(estado),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _navy),
      ),
      child: Text(
        _textoEstado(estado),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: oscuro ? Colors.white : _navy,
        ),
      ),
    );
  }
}

class _MapaSedes extends StatelessWidget {
  final List<Sede> sedes;
  final void Function(Sede) onTap;
  const _MapaSedes({required this.sedes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final centro = sedes.isNotEmpty
        ? LatLng(sedes.first.lat, sedes.first.lng)
        : const LatLng(4.6097, -74.0817);

    return FlutterMap(
      options: MapOptions(initialCenter: centro, initialZoom: 12),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.ubifarma', // pon tu applicationId real
        ),
        MarkerLayer(
          markers: sedes
              .map((s) => Marker(
                    point: LatLng(s.lat, s.lng),
                    width: 48,
                    height: 48,
                    child: GestureDetector(
                      onTap: () => onTap(s),
                      child: Icon(Icons.location_on,
                          size: 48, color: _colorEstado(s.estadoMostrado)),
                    ),
                  ))
              .toList(),
        ),
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }
}
