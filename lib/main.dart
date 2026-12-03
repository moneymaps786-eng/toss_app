import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const HeadsOrTailsApp());
}

class HeadsOrTailsApp extends StatelessWidget {
  const HeadsOrTailsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heads or Tails',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late final AnimationController _controller;
  late final Animation<double> _progress;

  bool _showHeading = true;
  bool _isFlipping = false;
  bool _hasFlipped = false;
  bool _isHeads = true;
  String? _result;

  static const int _halfTurns = 8;
  static const double _tossHeight = 160;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _flip() async {
    if (_isFlipping) return;
    final bool landsHeads = _random.nextBool();
    setState(() {
      _showHeading = false;
      _isFlipping = true;
      _result = null;
    });
    _controller.reset();
    await _controller.forward();
    if (!mounted) return;
    setState(() {
      _isHeads = landsHeads;
      _isFlipping = false;
      _hasFlipped = true;
      _result = landsHeads ? 'Heads' : 'Tails';
    });
  }

  void _reset() {
    _controller.stop();
    _controller.reset();
    setState(() {
      _showHeading = true;
      _isFlipping = false;
      _hasFlipped = false;
      _isHeads = true;
      _result = null;
    });
  }

  Widget _buildCoinFace(bool heads) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: heads ? [Colors.amber.shade300, Colors.amber.shade700] : [Colors.grey.shade300, Colors.grey.shade600],
        ),
        border: Border.all(color: heads ? Colors.amber.shade900 : Colors.grey.shade800, width: 6),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 6))],
      ),
      child: Center(
        child: Icon(heads ? Icons.face : Icons.eco, size: 80, color: heads ? Colors.amber.shade900 : Colors.grey.shade800),
      ),
    );
  }

  Widget _buildCoin() {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final double t = _progress.value;
        final double dy = -4 * _tossHeight * t * (1 - t);
        final double angle = t * _halfTurns * pi;
        bool showHeads;
        if (_isFlipping) {
          final int halfTurnsDone = (angle / pi).floor();
          showHeads = halfTurnsDone.isEven ? _isHeads : !_isHeads;
        } else {
          showHeads = _isHeads;
        }
        final bool isBackSide = ((angle / (pi / 2)).floor() % 2 == 1) && _isFlipping;
        final Matrix4 transform = Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateX(angle);
        final double scale = 1 + 0.25 * sin(t * pi);

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Transform(
              alignment: Alignment.center,
              transform: transform,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateX(isBackSide ? pi : 0),
                child: _buildCoinFace(showHeads),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coin Flip'),
        actions: [IconButton(icon: const Icon(Icons.home), onPressed: _reset)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              SizedBox(
                height: 80,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: _showHeading ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Text('Heads or Tails', style: textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary)),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCoin(),
                    const SizedBox(height: 48),
                    SizedBox(
                      height: 48,
                      child: AnimatedOpacity(
                        opacity: _result == null ? 0 : 1,
                        duration: const Duration(milliseconds: 300),
                        child: Text(_result ?? '', style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _isFlipping ? null : _flip,
                  child: Text(_hasFlipped ? 'Flip Again' : 'Flip', style: textTheme.titleMedium?.copyWith(color: scheme.onPrimary)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
