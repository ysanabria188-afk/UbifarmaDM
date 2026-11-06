import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

class SplashScreen extends StatefulWidget {
  final Widget destino;
  const SplashScreen({super.key, required this.destino});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final FileLoader _fileLoader;
  bool _navegado = false;

  @override
  void initState() {
    super.initState();
    _fileLoader = FileLoader.fromAsset(
      'assets/splash.riv',
      riveFactory: Factory.rive,
    );
    _iniciar();
  }

  Future<void> _iniciar() async {
    await Future.wait([
      Future.delayed(const Duration(seconds: 5)),
    ]);
    _irAlDestino();
  }

  void _irAlDestino() {
    if (_navegado || !mounted) return;
    _navegado = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => widget.destino),
    );
  }

  @override
  void dispose() {
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFBE6),
      body: Center(
        child: SizedBox(
          width: 280,
          height: 280,
          child: RiveWidgetBuilder(
            fileLoader: _fileLoader,
            builder: (context, state) => switch (state) {
              RiveLoading() => const SizedBox.shrink(),
              RiveFailed() => const SizedBox.shrink(),
              RiveLoaded() => RiveWidget(
                  controller: state.controller,
                  fit: Fit.contain,
                ),
            },
          ),
        ),
      ),
    );
  }
}