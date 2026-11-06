import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/local/favoritos.dart';
import '../../data/local/models/sede.dart';
import '../../data/services/sede_service.dart';
import '../theme/app_theme.dart';
import '../reportes/reportar_sede_screen.dart';
import '../reportes/reportes_sede_screen.dart';

// Límites de zoom del mapa. Si hay sedes en otras ciudades, baja el mínimo (p. ej. 6.0).
const _zoomMin = 10.0;
const _zoomMax = 18.0;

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
  late Stream<List<Sede>> _stream;
  Timer? _reloj;
  final _ctlBusqueda = TextEditingController();
  bool _verMapa = false;
  String _busqueda = '';
  String _filtro = 'todas';

  /// Identifica una sede para guardarla como favorita.
  /// Si tu clase Sede tiene un id propio, cámbialo aquí por s.id.
  String _clave(Sede s) => '${widget.empresa}|${s.nombre}|${s.lat}|${s.lng}';

  @override
  void initState() {
    super.initState();
    _stream = SedesService().sedesPorEmpresa(widget.empresa);
    Favoritos.cargar();
    // Solo refresca cuando se ve la lista, para no redibujar el mapa cada minuto.
    _reloj = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && !_verMapa) setState(() {});
    });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _ctlBusqueda.dispose();
    super.dispose();
  }

  void _reintentar() {
    setState(() {
      _stream = SedesService().sedesPorEmpresa(widget.empresa);
    });
  }

  Future<void> _actualizar() async {
    _reintentar();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  void _quitarFiltros() {
    _ctlBusqueda.clear();
    setState(() {
      _busqueda = '';
      _filtro = 'todas';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sedes ${widget.nombreEmpresa}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                      value: false, icon: Icon(Icons.list), label: Text('Lista')),
                  ButtonSegment(
                      value: true, icon: Icon(Icons.map), label: Text('Mapa')),
                ],
                selected: {_verMapa},
                onSelectionChanged: (s) => setState(() => _verMapa = s.first),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Sede>>(
              stream: _stream,
              builder: (context, snap) {
                final cargando = snap.connectionState == ConnectionState.waiting;
                if (snap.hasError && !cargando) {
                  return _Mensaje(
                    icono: Icons.wifi_off,
                    titulo: 'No pudimos cargar las sedes',
                    texto: 'Revisa tu conexión a internet e inténtalo de nuevo.',
                    boton: 'Reintentar',
                    onBoton: _reintentar,
                  );
                }
                if (!snap.hasData) {
                  return const _Cargando();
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
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoritas,
      builder: (context, favs, _) {
        final q = _busqueda.toLowerCase();
        final sedes = todas.where((s) {
          final okEstado = switch (_filtro) {
            'todas' => true,
            'favoritas' => favs.contains(_clave(s)),
            _ => s.estadoMostrado == _filtro,
          };
          final okTexto = q.isEmpty ||
              s.nombre.toLowerCase().contains(q) ||
              s.direccion.toLowerCase().contains(q);
          return okEstado && okTexto;
        }).toList();

        final hayFavoritas = todas.any((s) => favs.contains(_clave(s)));
        final Widget vacio;
        if (todas.isEmpty) {
          vacio = const _Mensaje(
            icono: Icons.storefront_outlined,
            titulo: 'Aún no hay sedes',
            texto: 'Esta empresa todavía no tiene sedes registradas.',
          );
        } else if (_filtro == 'favoritas' && !hayFavoritas) {
          vacio = _Mensaje(
            icono: Icons.star_border,
            titulo: 'Aún no tienes sedes favoritas',
            texto: 'Pulsa la estrella de una sede para guardarla aquí.',
            boton: 'Ver todas',
            onBoton: _quitarFiltros,
          );
        } else {
          vacio = _Mensaje(
            icono: Icons.search_off,
            titulo: 'No hay sedes con ese filtro',
            texto: 'Prueba con otra búsqueda o quita los filtros.',
            boton: 'Quitar filtros',
            onBoton: _quitarFiltros,
          );
        }

        const filtros = [
          'todas',
          'favoritas',
          'normal',
          'demorado',
          'lleno',
          'cerrado'
        ];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _ctlBusqueda,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _busqueda = v),
                decoration: decoracionCampo(
                  context,
                  etiqueta: 'Buscar sede o dirección',
                  icono: Icons.search,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: filtros.map((f) {
                  final sel = _filtro == f;
                  final etiqueta = switch (f) {
                    'todas' => 'Todas',
                    'favoritas' => 'Mis sedes',
                    _ => _textoEstado(f),
                  };
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(etiqueta),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: sel ? Paleta.marino : null,
                      ),
                      selected: sel,
                      selectedColor: Paleta.lima,
                      checkmarkColor: Paleta.marino,
                      onSelected: (_) => setState(() => _filtro = f),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _actualizar,
                child: sedes.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 380),
                            child: vacio,
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: sedes.length,
                        itemBuilder: (_, i) => _tarjeta(sedes[i]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tarjeta(Sede s) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _mostrarResumen(context, s),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(s.nombre, style: t.titleSmall)),
                  const SizedBox(width: 8),
                  _Insignia(estado: s.estadoMostrado),
                  _Estrella(clave: _clave(s)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.direccion, style: t.bodyMedium),
                    Text(s.horarioTexto, style: t.bodyMedium),
                    const SizedBox(height: 6),
                    Text(s.ultimoReporteTexto,
                        style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarResumen(BuildContext context, Sede s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final t = Theme.of(sheetCtx).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(s.nombreCompleto, style: t.titleMedium)),
                    const SizedBox(width: 8),
                    _Insignia(estado: s.estadoMostrado),
                    _Estrella(clave: _clave(s)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(s.direccion, style: t.bodyLarge),
                Text(s.horarioTexto, style: t.bodyLarge),
                Text(s.ultimoReporteTexto, style: t.bodyLarge),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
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
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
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
      },
    );
  }
}

/// Estrella para guardar o quitar una sede de "Mis sedes".
class _Estrella extends StatelessWidget {
  final String clave;
  const _Estrella({required this.clave});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoritas,
      builder: (context, favs, _) {
        final es = favs.contains(clave);
        return IconButton(
          tooltip: es ? 'Quitar de Mis sedes' : 'Guardar en Mis sedes',
          isSelected: es,
          color: Theme.of(context).colorScheme.primary,
          icon: const Icon(Icons.star_border),
          selectedIcon: const Icon(Icons.star),
          onPressed: () => Favoritos.alternar(clave),
        );
      },
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Cargando sedes…', style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String texto;
  final String? boton;
  final VoidCallback? onBoton;
  const _Mensaje({
    required this.icono,
    required this.titulo,
    required this.texto,
    this.boton,
    this.onBoton,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: c.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(titulo, style: t.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(texto, style: t.bodyLarge, textAlign: TextAlign.center),
            if (boton != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onBoton, child: Text(boton!)),
            ],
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
    final fondoOscuro = estado == 'lleno' || estado == 'cerrado';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _colorEstado(estado),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface),
      ),
      child: Text(
        _textoEstado(estado),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: fondoOscuro ? Colors.white : Paleta.marino,
        ),
      ),
    );
  }
}

class _MapaSedes extends StatefulWidget {
  final List<Sede> sedes;
  final void Function(Sede) onTap;
  const _MapaSedes({required this.sedes, required this.onTap});

  @override
  State<_MapaSedes> createState() => _MapaSedesState();
}

class _MapaSedesState extends State<_MapaSedes> {
  // Las opciones se crean una sola vez y los marcadores solo se rehacen
  // cuando llegan datos nuevos de las sedes, no en cada redibujado.
  late final MapOptions _opciones = MapOptions(
    initialCenter: widget.sedes.isNotEmpty
        ? LatLng(widget.sedes.first.lat, widget.sedes.first.lng)
        : const LatLng(4.6097, -74.0817),
    initialZoom: 12,
    minZoom: _zoomMin,
    maxZoom: _zoomMax,
    // Sin rotación: la app no la necesita y evita gestos en conflicto al hacer zoom.
    interactionOptions: const InteractionOptions(
      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
    ),
  );

  late List<Marker> _marcadores = _construirMarcadores();

  @override
  void didUpdateWidget(covariant _MapaSedes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.sedes, widget.sedes)) {
      _marcadores = _construirMarcadores();
    }
  }

  List<Marker> _construirMarcadores() {
    return widget.sedes
        .map((s) => Marker(
              point: LatLng(s.lat, s.lng),
              width: 48,
              height: 48,
              child: Semantics(
                button: true,
                label: '${s.nombre}, ${_textoEstado(s.estadoMostrado)}',
                child: GestureDetector(
                  onTap: () => widget.onTap(s),
                  child: Icon(Icons.location_on,
                      size: 48, color: _colorEstado(s.estadoMostrado)),
                ),
              ),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: _opciones,
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // Debe coincidir con el applicationId de android/app/build.gradle.kts
          userAgentPackageName: 'com.example.flutter_application_1',
          maxNativeZoom: 19,
          // Cancela las peticiones de tiles que ya no se ven al mover o hacer zoom.
          tileProvider: CancellableNetworkTileProvider(),
          // Sin animación de aparición: menos trabajo por cuadro al hacer zoom.
          tileDisplay: const TileDisplay.instantaneous(),
          // Al hacer zoom rápido, pide tiles como máximo cada 200 ms.
          tileUpdateTransformer: TileUpdateTransformers.throttle(
              const Duration(milliseconds: 200)),
          // Si un tile falla, se reintenta cuando vuelve a quedar a la vista.
          evictErrorTileStrategy: EvictErrorTileStrategy.notVisibleRespectMargin,
        ),
        MarkerLayer(markers: _marcadores),
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }
}