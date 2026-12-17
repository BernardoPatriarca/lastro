import 'package:flutter/material.dart';

import '../theme/cores_lastro.dart';

/// Cores de um bloco de destaque. Cada bloco tem um fundo próprio (que não
/// segue a superfície do tema), então traz junto as cores de texto, apoio,
/// trilho de barra etc. que ficam legíveis sobre ele.
///
/// - [CoresDestaque.marca]: bloco da marca (patrimônio). Grafite no tema
///   escuro, ouro suave no tema claro.
/// - [CoresDestaque.seguro] / [CoresDestaque.perigo]: o "Pode gastar no
///   crédito", verde quando o saldo cobre o cartão e coral quando não cobre.
///   Mesmo padrão nos dois temas (no escuro os tons são um pouco mais fechados
///   para não ofuscar).
@immutable
class CoresDestaque {
  const CoresDestaque({
    required this.gradiente,
    required this.texto,
    required this.apoio,
    required this.trilho,
    required this.barra,
    required this.barraSecundaria,
    required this.positivo,
    required this.negativo,
    required this.circulos,
  });

  /// Fundo em degradê diagonal (do canto superior esquerdo ao inferior direito).
  final List<Color> gradiente;

  /// Texto principal e valores.
  final Color texto;

  /// Rótulos e textos de apoio.
  final Color apoio;

  /// Trilho das barras de progresso e divisores.
  final Color trilho;

  /// Cor principal das barras/linhas (ex.: faturas, linha do gráfico).
  final Color barra;

  /// Segundo tom das barras (ex.: contas fixas).
  final Color barraSecundaria;

  /// Valores que entraram (ex.: aporte do mês).
  final Color positivo;

  /// Valores que saíram ou estouraram.
  final Color negativo;

  /// Traço dos círculos decorativos.
  final Color circulos;

  /// Fundo "chapado" (primeira cor do degradê).
  Color get fundo => gradiente.first;

  static bool _escuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Bloco da marca: grafite no escuro, ouro suave no claro.
  static CoresDestaque marca(BuildContext context) => _escuro(context)
      ? CoresDestaque(
          gradiente: const [PaletaLastro.destaqueEscuro, PaletaLastro.destaqueEscuro],
          texto: PaletaLastro.marfim,
          apoio: PaletaLastro.apoioEscuro,
          trilho: PaletaLastro.bordaEscura,
          barra: PaletaLastro.ouro,
          barraSecundaria: PaletaLastro.ouroEscuro,
          positivo: CoresLastro.escuro.positivo,
          negativo: CoresLastro.escuro.negativo,
          circulos: PaletaLastro.marfim.withValues(alpha: 0.07),
        )
      : CoresDestaque(
          gradiente: const [Color(0xFFF7EDD6), Color(0xFFEFDDB4)],
          texto: PaletaLastro.textoClaro,
          apoio: const Color(0xFF6E5B33),
          trilho: const Color(0xFFE0CB98),
          barra: PaletaLastro.ouroEscuro,
          barraSecundaria: const Color(0xFFC2953F),
          positivo: CoresLastro.claro.positivo,
          negativo: CoresLastro.claro.negativo,
          circulos: PaletaLastro.ouroEscuro.withValues(alpha: 0.14),
        );

  /// Fundo verde: o saldo em conta cobre o que já está no cartão.
  static CoresDestaque seguro(BuildContext context) => _sobreCor(
        _escuro(context)
            ? const [Color(0xFF14513A), Color(0xFF1F7A52)]
            : const [Color(0xFF1E8A55), Color(0xFF35A971)],
      );

  /// Fundo coral: o cartão já passou do saldo em conta.
  static CoresDestaque perigo(BuildContext context) => _sobreCor(
        _escuro(context)
            ? const [Color(0xFF6E231C), Color(0xFFA6392D)]
            : const [Color(0xFFC0392E), Color(0xFFE0665A)],
      );

  /// Blocos de cor saturada: tudo em branco, com transparências.
  static CoresDestaque _sobreCor(List<Color> gradiente) => CoresDestaque(
        gradiente: gradiente,
        texto: Colors.white,
        apoio: Colors.white.withValues(alpha: 0.82),
        trilho: Colors.white.withValues(alpha: 0.22),
        barra: Colors.white,
        barraSecundaria: Colors.white.withValues(alpha: 0.6),
        positivo: Colors.white,
        negativo: Colors.white,
        circulos: Colors.white.withValues(alpha: 0.12),
      );
}

/// Bloco de destaque (o mesmo do "Pode gastar no crédito"): fundo próprio em
/// degradê ([cores], padrão [CoresDestaque.marca]), raio 24 e dois círculos
/// finos decorativos no canto. Dentro dele use as cores de [cores].
class BlocoDestaque extends StatelessWidget {
  const BlocoDestaque({
    super.key,
    required this.child,
    this.cores,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 16),
  });

  final Widget child;
  final CoresDestaque? cores;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = cores ?? CoresDestaque.marca(context);
    final raio = BorderRadius.circular(24);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      decoration: BoxDecoration(
        borderRadius: raio,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c.gradiente,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: raio,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                top: -46,
                right: -40,
                child: IgnorePointer(child: CirculosDecorativos(cor: c.circulos)),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dois círculos concêntricos de traço fino, bem apagados (decoração).
class CirculosDecorativos extends StatelessWidget {
  const CirculosDecorativos({super.key, required this.cor});

  final Color cor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 150,
      child: CustomPaint(painter: _PintorCirculos(cor)),
    );
  }
}

class _PintorCirculos extends CustomPainter {
  _PintorCirculos(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = cor;
    final centro = size.center(Offset.zero);
    canvas.drawCircle(centro, size.width / 2 - 1, p);
    canvas.drawCircle(centro, size.width / 2 - 26, p);
  }

  @override
  bool shouldRepaint(covariant _PintorCirculos old) => old.cor != cor;
}
