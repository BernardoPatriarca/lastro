import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/moeda.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/credito_seguro.dart';
import '../../domain/enums.dart';

/// Card de destaque "Pode gastar no crédito" (regra 5.1): bloco grafite nos
/// dois temas, valor grande, barra do quanto do saldo já está comprometido
/// (faturas em ouro, contas fixas em ouro escuro), as linhas do cálculo com
/// bolinhas de legenda e as próximas faturas no rodapé.
class CardCreditoSeguro extends ConsumerWidget {
  const CardCreditoSeguro({super.key});

  // Cores fixas do bloco grafite: ele é escuro nos dois temas, então usa
  // sempre os tons do tema escuro.
  static const _texto = PaletaLastro.marfim;
  static const _apoio = PaletaLastro.apoioEscuro;
  static const _trilho = PaletaLastro.bordaEscura;
  static const _ouroFaturas = PaletaLastro.ouro;
  static const _ouroFixos = PaletaLastro.ouroEscuro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(creditoSeguroProvider);
    final tema = Theme.of(context);
    final negativo = r.negativo;
    final fundo = tema.brightness == Brightness.dark
        ? PaletaLastro.destaqueEscuro
        : PaletaLastro.destaqueClaro;
    final semDados =
        r.saldoContas <= 0 && (r.comprometidoCartao + r.fixosDescontados) == 0;

    // Partes da barra, em relação ao saldo. Se o comprometido passa do saldo,
    // a barra fica cheia e as duas partes mantêm a proporção entre si.
    final usado = r.comprometidoCartao + r.fixosDescontados;
    final base = r.saldoContas > usado ? r.saldoContas : usado;
    final fracFaturas = base <= 0 ? 0.0 : r.comprometidoCartao / base;
    final fracFixos = base <= 0 ? 0.0 : r.fixosDescontados / base;

    final raio = BorderRadius.circular(24);
    return Material(
      color: fundo,
      borderRadius: raio,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _detalhes(context, r),
        child: Stack(
          children: [
            // Dois círculos finos decorativos no canto superior direito.
            const Positioned(
              top: -46,
              right: -40,
              child: IgnorePointer(child: _Circulos()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        negativo ? Icons.warning_amber_rounded : Icons.shield_outlined,
                        size: 17,
                        color: negativo ? CoresLastro.escuro.negativo : _ouroFaturas,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pode gastar no crédito',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: _apoio,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: r.podeGastar, end: r.podeGastar),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (_, valor, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ValorMonetario(
                        valor,
                        // Positivo fica em marfim; negativo em coral com "−".
                        colorirPorSinal: negativo,
                        negativoEmCoral: true,
                        corMoeda: _apoio,
                        estilo: const TextStyle(
                          fontSize: 36,
                          height: 1.15,
                          letterSpacing: -0.5,
                          color: _texto,
                        ),
                      ),
                    ),
                  ),
                  if (negativo) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Você já passou do que tem em conta. Evite novas compras no crédito.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: CoresLastro.escuro.negativo,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _BarraDupla(faturas: fracFaturas, fixos: fracFixos),
                  const SizedBox(height: 12),
                  if (semDados)
                    Text(
                      'Cadastre uma conta e informe o saldo para calcular.',
                      style: tema.textTheme.bodySmall?.copyWith(color: _apoio),
                    )
                  else ...[
                    _LinhaCalculo(
                      cor: _ouroFaturas,
                      rotulo: r.modo == ModoParcelados.rigido
                          ? 'Tudo que falta pagar no cartão'
                          : 'Faturas em aberto',
                      valor: r.comprometidoCartao,
                    ),
                    _LinhaCalculo(
                      cor: _ouroFixos,
                      rotulo: 'Contas fixas até o vencimento',
                      valor: r.fixosDescontados,
                    ),
                    _LinhaCalculo(
                      rotulo: 'Saldo em conta',
                      valor: r.saldoContas,
                    ),
                  ],
                  if (r.modo == ModoParcelados.parcela &&
                      r.comprometidoProximasFaturas > 0) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: _trilho),
                    const SizedBox(height: 10),
                    _RodapeProximas(valor: r.comprometidoProximasFaturas),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _detalhes(BuildContext context, ResultadoCreditoSeguro r) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _DetalhesCredito(resultado: r),
    );
  }
}

/// Barra de comprometimento em dois tons de ouro sobre o trilho grafite.
class _BarraDupla extends StatelessWidget {
  const _BarraDupla({required this.faturas, required this.fixos});
  final double faturas;
  final double fixos;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, t, _) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 7,
          child: LayoutBuilder(
            builder: (_, c) {
              final w = c.maxWidth;
              return Stack(
                children: [
                  Container(color: CardCreditoSeguro._trilho),
                  Container(
                    width: (w * (faturas + fixos) * t).clamp(0, w).toDouble(),
                    color: CardCreditoSeguro._ouroFixos,
                  ),
                  Container(
                    width: (w * faturas * t).clamp(0, w).toDouble(),
                    color: CardCreditoSeguro._ouroFaturas,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Linha do cálculo: bolinha de legenda (cheia na cor da barra ou vazada),
/// rótulo e valor.
class _LinhaCalculo extends StatelessWidget {
  const _LinhaCalculo({this.cor, required this.rotulo, required this.valor});
  final Color? cor;
  final String rotulo;
  final int valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: cor,
              shape: BoxShape.circle,
              border: cor == null
                  ? Border.all(color: CardCreditoSeguro._apoio, width: 1.2)
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: CardCreditoSeguro._apoio),
            ),
          ),
          const SizedBox(width: 8),
          ValorMonetario(
            valor,
            estilo: const TextStyle(fontSize: 13, color: CardCreditoSeguro._texto),
          ),
        ],
      ),
    );
  }
}

/// Rodapé "Próximas faturas · R$ X comprometidos" (modo por parcela).
class _RodapeProximas extends ConsumerWidget {
  const _RodapeProximas({required this.valor});
  final int valor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    const estilo = TextStyle(fontSize: 12.5, color: CardCreditoSeguro._apoio);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Os dois lados dividem a largura (2:3): numa linha só em telas
        // normais e sem estourar em telas estreitas com fonte grande.
        const Flexible(
          flex: 2,
          child: Text('Próximas faturas', maxLines: 1, overflow: TextOverflow.ellipsis, style: estilo),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            '${Moeda.formatar(valor, ocultar: ocultar)} comprometidos',
            textAlign: TextAlign.right,
            style: ValorMonetario.tabular(const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: PaletaLastro.ouroClaro,
            )),
          ),
        ),
      ],
    );
  }
}

/// Dois círculos concêntricos de traço fino, bem apagados (decoração).
class _Circulos extends StatelessWidget {
  const _Circulos();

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

class _DetalhesCredito extends StatelessWidget {
  const _DetalhesCredito({required this.resultado});
  final ResultadoCreditoSeguro resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = resultado;
    Widget linha(
      String rotulo,
      int valor, {
      bool menos = false,
      bool forte = false,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              menos ? '− $rotulo' : rotulo,
              style: forte
                  ? tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    )
                  : tema.textTheme.bodyMedium,
            ),
          ),
          ValorMonetario(
            valor,
            colorirPorSinal: forte,
            negativoEmCoral: true,
            estilo: forte
                ? tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : tema.textTheme.bodyMedium,
          ),
        ],
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Como é calculado',
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Toda compra no crédito precisa já ter o dinheiro em conta para '
              'pagá-la, nunca o salário que ainda vai entrar.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            linha('Saldo das contas no crédito seguro', r.saldoContas),
            linha(
              r.modo == ModoParcelados.rigido
                  ? 'Tudo que falta pagar no cartão (inclui parcelas futuras)'
                  : 'Faturas abertas e fechadas não pagas',
              r.comprometidoCartao,
              menos: true,
            ),
            linha('Contas fixas pendentes', r.fixosDescontados, menos: true),
            const Divider(height: 20),
            linha('Pode gastar no crédito', r.podeGastar, forte: true),
            if (r.modo == ModoParcelados.parcela) ...[
              const SizedBox(height: 8),
              Text(
                'Comprometido nas próximas faturas (não descontado): '
                '${Moeda.formatar(r.comprometidoProximasFaturas)}',
                style: tema.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Ajuste o modo em Mais › Configurações › Crédito seguro.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
