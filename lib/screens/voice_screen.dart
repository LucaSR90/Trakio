import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    button: true,
                    label: 'Volver',
                    child: IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                    ),
                  ),
                ),
                Text(
                  'Capturar tarea',
                  style: textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const Spacer(flex: 1),
          SizedBox(
            height: 100,
            width: 200,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _AudioWavePainter(
                    progress: _waveController.value,
                    barColor: scheme.primary,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          _MicButton(onTap: () {}),
          const SizedBox(height: 18),
          Text(
            'Escuchando...',
            style: textTheme.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(flex: 2),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outline.withValues(alpha: 0.35)),
              ),
              child: Text(
                'Recordar llamar al cliente García el viernes a las 10am sobre la propuesta',
                style: textTheme.bodyLarge?.copyWith(
                  height: 1.55,
                  color: scheme.onSurface.withValues(alpha: 0.92),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Captura de voz no implementada en v1.0',
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: scheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: 'Iniciar captura de voz',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.heavyImpact();
            onTap();
          },
          customBorder: const CircleBorder(),
          child: Ink(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primary,
                  scheme.secondary,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.45),
                  blurRadius: 36,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(Icons.mic_rounded, color: scheme.onPrimary, size: 44),
          ),
        ),
      ),
    );
  }
}

class _AudioWavePainter extends CustomPainter {
  _AudioWavePainter({required this.progress, required this.barColor});

  final double progress;
  final Color barColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = barColor
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const barCount = 12;
    final spacing = size.width / barCount;
    final centerY = size.height / 2;

    for (var i = 0; i < barCount; i++) {
      final x = spacing * i + spacing / 2;
      final phase = i * 0.55 + progress * math.pi * 2;
      final h = size.height * (0.25 + 0.75 * (math.sin(phase) * 0.5 + 0.5));

      canvas.drawLine(
        Offset(x, centerY - h / 2),
        Offset(x, centerY + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AudioWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.barColor != barColor;
  }
}
