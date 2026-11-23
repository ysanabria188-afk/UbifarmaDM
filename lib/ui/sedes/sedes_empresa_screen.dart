/* PANTALLA DE SEDES.mapa y lista
  LISTA:
     - Muestra las sedes registradas de una empresa
     - Presenta nombre, direccion, horario y ultimo reporte
     - Permite buscar por nombre o direccion
     - Permite filtrar por estado: normal, demorado, lleno,
       cerrado y favoritas
     - Permite guardar o quitar sedes de favoritos

  MAPA:
     - Utiliza Flutter Map para mostrar un mapa interactivo
     - Utiliza OpenStreetMap como proveedor de mapas
     - No necesita una API Key de Google Maps
     - Ubica cada sede mediante sus coordenadas geograficas
     - Permite acercar, alejar y desplazar el mapa
     - Ajusta automaticamente la vista para mostrar todas
       las sedes registradas
     - Permite seleccionar un marcador para consultar
       informacion de la sede

  CONEXION CON FIREBASE:
     - SedesService obtiene las sedes de la empresa
     - StreamBuilder escucha los datos recibidos
     - La interfaz se actualiza cuando cambian los datos
*/
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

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

const _zoomMin = 10.0;
const _zoomMax = 18.0;

Color _colorEstado(String e) {
  switch (e) {
    case 'lleno':
      return Paleta.rojo;
    case 'demorado':
      return Paleta.ambarDemorado;
    case 'cerrado':
      return Paleta.grisCerrado;
    default:
      return Paleta.limaEstado;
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

  const SedesEmpresaScreen({
    super.key,
    required this.empresa,
    required this.nombreEmpresa,
  });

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

  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;

  Color get _fondo => _oscuro ? Paleta.carbonFondo : Paleta.crema;

  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;

  Color get _secundario => _oscuro
      ? Paleta.carbonTextoSecundario
      : Paleta.marino.withValues(alpha: 0.65);

  Color get _colorTarjeta => _oscuro ? Paleta.carbonTarjeta : Colors.white;

  Color get _linea =>
      _oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.12);

  String _clave(Sede s) => '${widget.empresa}|${s.nombre}|${s.lat}|${s.lng}';

  @override
  void initState() {
    super.initState();

    _stream = SedesService().sedesPorEmpresa(widget.empresa);

    Favoritos.cargar();

    _reloj = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && !_verMapa) {
        setState(() {});
      }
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
      backgroundColor: _fondo,
      appBar: AppBar(
        title: Text(
          'Sedes ${widget.nombreEmpresa}',
          style: TextStyle(color: _texto, fontWeight: FontWeight.w800),
        ),
        backgroundColor: _fondo,
        foregroundColor: _texto,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final alto = constraints.maxHeight;

          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: _oscuro
                          ? Paleta.escamasOscuro
                          : Paleta.escamasClaro,
                      opacidad: 0.20,
                      centro: Offset(-ancho * 0.02, alto * 0.38),
                      radioX: ancho * 0.42,
                      radioY: alto * 0.19,
                      escala: (ancho / 390 * 0.62).clamp(0.5, 0.9).toDouble(),
                      semilla: 0,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: _oscuro
                          ? Paleta.escamasOscuro
                          : Paleta.escamasClaro,
                      opacidad: 0.20,
                      centro: Offset(ancho * 1.02, alto * 0.73),
                      radioX: ancho * 0.42,
                      radioY: alto * 0.19,
                      escala: (ancho / 390 * 0.62).clamp(0.5, 0.9).toDouble(),
                      semilla: 7919,
                      giro: 0.21,
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                        child: SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                icon: Icon(Icons.list),
                                label: Text('Lista'),
                              ),
                              ButtonSegment(
                                value: true,
                                icon: Icon(Icons.map),
                                label: Text('Mapa'),
                              ),
                            ],
                            selected: {_verMapa},
                            onSelectionChanged: (s) {
                              setState(() => _verMapa = s.first);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<Sede>>(
                      stream: _stream,
                      builder: (context, snap) {
                        final cargando =
                            snap.connectionState == ConnectionState.waiting;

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
            ],
          );
        },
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

          final okTexto =
              q.isEmpty ||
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
          'cerrado',
        ];

        return Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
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
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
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
                            color: sel ? Paleta.marino : _texto,
                          ),
                          selected: sel,
                          selectedColor: Paleta.lima,
                          checkmarkColor: Paleta.marino,
                          onSelected: (_) {
                            setState(() => _filtro = f);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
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
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        itemCount: sedes.length,
                        itemBuilder: (_, i) {
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1050),
                              child: _tarjeta(sedes[i]),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tarjeta(Sede s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _colorTarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _linea),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _mostrarResumen(context, s),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.nombre,
                        style: TextStyle(
                          color: _texto,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Insignia(estado: s.estadoMostrado),
                    _Estrella(clave: _clave(s)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 19,
                      color: _secundario,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        s.direccion,
                        style: TextStyle(
                          color: _texto,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 18,
                      color: _secundario,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.horarioTexto,
                        style: TextStyle(color: _secundario, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Divider(height: 1, color: _linea),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.update_rounded, size: 16, color: _secundario),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        s.ultimoReporteTexto,
                        style: TextStyle(color: _secundario, fontSize: 12),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: _secundario,
                    ),
                  ],
                ),
              ],
            ),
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
                      child: Text(s.nombreCompleto, style: t.titleMedium),
                    ),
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
                          builder: (_) => ReportarSedeScreen(sede: s),
                        ),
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
                          builder: (_) => ReportesSedeScreen(sede: s),
                        ),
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
                        'https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lng}',
                      ),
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
    final color = _colorEstado(estado);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        _textoEstado(estado),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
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
  final MapController _mapController = MapController();

  bool _mapaListo = false;

  List<Marker> get _marcadores {
    return widget.sedes.map((s) {
      final color = _colorEstado(s.estadoMostrado);

      return Marker(
        point: LatLng(s.lat, s.lng),
        width: 54,
        height: 62,
        alignment: Alignment.topCenter,
        child: Tooltip(
          message: '${s.nombre} · ${_textoEstado(s.estadoMostrado)}',
          child: GestureDetector(
            onTap: () => widget.onTap(s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 9,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_pharmacy_rounded,
                    color: Paleta.marino,
                    size: 21,
                  ),
                ),
                CustomPaint(
                  size: const Size(13, 9),
                  painter: _PuntaMarcador(color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  void _ajustarVista() {
    if (!_mapaListo || widget.sedes.isEmpty) return;

    if (widget.sedes.length == 1) {
      final sede = widget.sedes.first;

      _mapController.move(LatLng(sede.lat, sede.lng), 15);

      return;
    }

    final puntos = widget.sedes.map((s) => LatLng(s.lat, s.lng)).toList();

    final bounds = LatLngBounds.fromPoints(puntos);

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(75),
        maxZoom: 15,
      ),
    );
  }

  void _zoom(double incremento) {
    if (!_mapaListo) return;

    final camera = _mapController.camera;

    final nuevoZoom = (camera.zoom + incremento)
        .clamp(_zoomMin, _zoomMax)
        .toDouble();

    _mapController.move(camera.center, nuevoZoom);
  }

  @override
  void didUpdateWidget(covariant _MapaSedes oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.sedes != widget.sedes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ajustarVista();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    final tarjeta = oscuro ? Paleta.carbonTarjeta : Colors.white;

    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;

    final linea = oscuro ? Paleta.carbonLinea : const Color(0xFFE2E5E9);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.sedes.isNotEmpty
                    ? LatLng(widget.sedes.first.lat, widget.sedes.first.lng)
                    : const LatLng(4.6097, -74.0817),
                initialZoom: 12,
                minZoom: _zoomMin,
                maxZoom: _zoomMax,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _mapaListo = true;
                  _ajustarVista();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.flutter_application_1',
                  maxNativeZoom: 19,
                  tileProvider: CancellableNetworkTileProvider(),
                  tileDisplay: const TileDisplay.instantaneous(),
                  tileUpdateTransformer: TileUpdateTransformers.throttle(
                    const Duration(milliseconds: 200),
                  ),
                  evictErrorTileStrategy:
                      EvictErrorTileStrategy.notVisibleRespectMargin,
                ),
                MarkerLayer(markers: _marcadores),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('© OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),

          // Leyenda de estados.
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: tarjeta.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: linea),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESTADO DE LAS SEDES',
                    style: TextStyle(
                      color: texto,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _LeyendaItem(
                    color: Paleta.limaEstado,
                    texto: 'Normal',
                    textoColor: texto,
                  ),
                  const SizedBox(height: 6),
                  _LeyendaItem(
                    color: Paleta.rojo,
                    texto: 'Lleno',
                    textoColor: texto,
                  ),
                  const SizedBox(height: 6),
                  _LeyendaItem(
                    color: Paleta.ambarDemorado,
                    texto: 'Demorado',
                    textoColor: texto,
                  ),
                  const SizedBox(height: 6),
                  _LeyendaItem(
                    color: Paleta.grisCerrado,
                    texto: 'Cerrado',
                    textoColor: texto,
                  ),
                ],
              ),
            ),
          ),

          // Controles de zoom.
          Positioned(
            right: 14,
            bottom: 26,
            child: Column(
              children: [
                _ControlMapa(
                  icono: Icons.add_rounded,
                  colorFondo: tarjeta,
                  colorIcono: texto,
                  borde: linea,
                  tooltip: 'Acercar',
                  onTap: () => _zoom(1),
                ),
                const SizedBox(height: 8),
                _ControlMapa(
                  icono: Icons.remove_rounded,
                  colorFondo: tarjeta,
                  colorIcono: texto,
                  borde: linea,
                  tooltip: 'Alejar',
                  onTap: () => _zoom(-1),
                ),
                const SizedBox(height: 8),
                _ControlMapa(
                  icono: Icons.center_focus_strong_rounded,
                  colorFondo: Paleta.lima,
                  colorIcono: Paleta.marino,
                  borde: Paleta.lima,
                  tooltip: 'Ver todas las sedes',
                  onTap: _ajustarVista,
                ),
              ],
            ),
          ),

          // Contador de sedes.
          Positioned(
            left: 14,
            bottom: 26,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: tarjeta.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: linea),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Paleta.lima,
                    size: 19,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${widget.sedes.length} ${widget.sedes.length == 1 ? 'sede' : 'sedes'} en el mapa',
                    style: TextStyle(
                      color: texto,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PuntaMarcador extends CustomPainter {
  final Color color;

  const _PuntaMarcador({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final ui.Path path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _PuntaMarcador oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LeyendaItem extends StatelessWidget {
  final Color color;
  final String texto;
  final Color textoColor;

  const _LeyendaItem({
    required this.color,
    required this.texto,
    required this.textoColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          texto,
          style: TextStyle(
            color: textoColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ControlMapa extends StatelessWidget {
  final IconData icono;
  final Color colorFondo;
  final Color colorIcono;
  final Color borde;
  final String tooltip;
  final VoidCallback onTap;

  const _ControlMapa({
    required this.icono,
    required this.colorFondo,
    required this.colorIcono,
    required this.borde,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorFondo,
      borderRadius: BorderRadius.circular(13),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: borde),
            ),
            child: Icon(icono, color: colorIcono, size: 22),
          ),
        ),
      ),
    );
  }
}

//escamas

class _EscamasPainter extends CustomPainter {
  final Color color;
  final double opacidad;
  final Offset centro;
  final double radioX;
  final double radioY;
  final double escala;
  final int semilla;
  final double giro;

  const _EscamasPainter({
    required this.color,
    required this.centro,
    required this.radioX,
    required this.radioY,
    required this.escala,
    this.opacidad = 1.0,
    this.semilla = 0,
    this.giro = -0.21,
  });

  double _random(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paso = 20 * escala;
    final cosG = math.cos(giro);
    final sinG = math.sin(giro);

    final n = (math.max(radioX, radioY) * 1.3 / paso).ceil();
    final ui.Path camino = ui.Path();

    for (int j = -n; j <= n; j++) {
      for (int i = -n; i <= n; i++) {
        final seed = (j + n) * 1000 + (i + n) + semilla;

        final x = i * paso;
        final y = j * paso;
        final rx = x * cosG - y * sinG;
        final ry = x * sinG + y * cosG;

        final t0 = math.sqrt(
          math.pow(rx / radioX, 2) + math.pow(ry / radioY, 2),
        );

        final factor = (0.70 + 0.30 * t0.clamp(0.0, 1.2)).toDouble();

        var px = rx * factor;
        var py = ry * factor;

        final desorden = paso * (0.30 + 0.15 * (1 - t0.clamp(0.0, 1.0)));

        px += (_random(seed + 5) - 0.5) * desorden;
        py += (_random(seed + 9) - 0.5) * desorden;

        final dx = px / radioX;
        final dy = py / radioY;

        final ondulacion =
            0.08 * math.sin(dx * 5.1 + 1.3) * math.sin(dy * 4.3 + 0.4);

        final t = math.sqrt(dx * dx + dy * dy) + ondulacion;

        if (t >= 1) continue;

        var rad = (10.5 * escala * (1 - math.pow(t, 1.9))).toDouble();

        rad *= 0.7 + _random(seed + 21) * 0.6;

        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(centro.dx + px, centro.dy + py);

        if (centroPunto.dx < -20 ||
            centroPunto.dx > size.width + 20 ||
            centroPunto.dy < -20 ||
            centroPunto.dy > size.height + 20) {
          continue;
        }

        final lados = rad < 4.8 * escala ? 4 : 7;

        final giroPunto = lados == 4
            ? 0.3 + _random(seed + 33) * 0.5
            : _random(seed + 33) * 0.8;

        for (int lado = 0; lado < lados; lado++) {
          final angulo = giroPunto + lado * math.pi * 2 / lados;

          final irregularidad = lados == 4
              ? 1.0
              : 0.74 + _random(seed * 53 + lado) * 0.40;

          final punto = Offset(
            centroPunto.dx + math.cos(angulo) * rad * irregularidad,
            centroPunto.dy + math.sin(angulo) * rad * irregularidad,
          );

          if (lado == 0) {
            camino.moveTo(punto.dx, punto.dy);
          } else {
            camino.lineTo(punto.dx, punto.dy);
          }
        }

        camino.close();
      }
    }

    canvas.drawPath(
      camino,
      Paint()
        ..color = color.withValues(alpha: opacidad)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _EscamasPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.opacidad != opacidad ||
        oldDelegate.centro != centro ||
        oldDelegate.radioX != radioX ||
        oldDelegate.radioY != radioY ||
        oldDelegate.escala != escala ||
        oldDelegate.semilla != semilla ||
        oldDelegate.giro != giro;
  }
}
