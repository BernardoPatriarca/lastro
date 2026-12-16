import 'package:flutter/material.dart';

import '../theme/cores_lastro.dart';

/// Bloco grafite de destaque (o mesmo do "Pode gastar no crédito"): escuro
/// nos dois temas, raio 24 e dois círculos finos decorativos no canto.
/// Dentro dele use sempre os tons do tema escuro (marfim / apoio escuro).
class BlocoDestaque extends StatelessWidget {
  const BlocoDestaque({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final fundo = Theme.of(context).brightness == Brightness.dark
        ? PaletaLastro.destaqueEscuro
        : PaletaLastro.destaqueClaro;
    return Material(
      color: fundo,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            const Positioned(
              top: -46,
              right: -40,
              child: IgnorePointer(child: CirculosDecorativos()),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Dois círculos concêntricos de traço fino, bem apagados (decoração).
class CirculosDecorativos extends StatelessWidget {
  const CirculosDecorativos({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 150,
      child: CustomPaint(painter: _PintorCirculos()),
    );
  }
}

class _PintorCirculos extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = PaletaLastro.marfim.withValues(alpha: 0.07);
    final centro = size.center(Offset.zero);
    canvas.drawCircle(centro, size.width / 2 - 1, p);
    canvas.drawCircle(centro, size.width / 2 - 26, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
