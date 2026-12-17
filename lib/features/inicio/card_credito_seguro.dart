import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/moeda.dart';
import '../../core/widgets/bloco_destaque.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/credito_seguro.dart';
import '../../domain/enums.dart';

/// Card de destaque "Pode gastar no crédito" (regra 5.1). O fundo diz de
/// longe se o dinheiro está seguro: **verde** quando o saldo em conta cobre o
/// cartão e as contas fixas, **coral** quando já passou (valor negativo), com
/// um selo escrito ("Seguro" / "Estourado") para não depender só da cor.
/// Mesmo padrão nos temas claro e escuro. Traz o valor grande, a barra do
/// quanto do saldo já está comprometido, as linhas do cálculo e as próximas
/// faturas no rodapé.
class CardCreditoSeguro extends ConsumerWidget {
  const CardCreditoSeguro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(creditoSeguroProvider);
    final tema = Theme.of(context);
    final negativo = r.negativo;
    final semDados =
        r.saldoContas <= 0 && (r.comprometidoCartao + r.fixosDescontados) == 0;
    final cores = semDados
        ? CoresDestaque.marca(context)
        : negativo
            ? CoresDestaque.perigo(context)
            : CoresDestaque.seguro(context);

    // Partes da barra, em relação ao saldo. Se o comprometido passa do saldo,
    // a barra fica cheia e as duas partes mantêm a proporção entre si.
    final usado = r.comprometidoCartao + r.fixosDescontados;
    final base = r.saldoContas > usado ? r.saldoContas : usado;
    final fracFaturas = base <= 0 ? 0.0 : r.comprometidoCartao / base;
    final fracFixos = base <= 0 ? 0.0 : r.fixosDescontados / base;

    return BlocoDestaque(
      cores: cores,
      onTap: () => _detalhes(context, r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pode gastar no crédito',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: cores.apoio,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (!semDados) ...[
                const SizedBox(width: 8),
                _SeloSituacao(negativo: negativo, cores: cores),
              ],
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
              // O fundo já diz se é seguro; o número fica sempre na cor do
              // texto do bloco, com "−" quando negativo.
              child: ValorMonetario(
                valor,
                corMoeda: cores.apoio,
                estilo: TextStyle(
                  fontSize: 36,
                  height: 1.15,
                  letterSpacing: -0.5,
                  color: cores.texto,
                ),
              ),
            ),
          ),
          if (!semDados) ...[
            const SizedBox(height: 4),
            Text(
              negativo
                  ? 'Você já passou do que tem em conta. Evite novas compras no crédito.'
                  : 'Seu saldo em conta cobre o que já está no cartão.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: cores.texto,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _BarraDupla(faturas: fracFaturas, fixos: fracFixos, cores: cores),
          const SizedBox(height: 12),
          if (semDados)
            Text(
              'Cadastre uma conta e informe o saldo para calcular.',
              style: tema.textTheme.bodySmall?.copyWith(color: cores.apoio),
            )
          else ...[
            _LinhaCalculo(
              cores: cores,
              cor: cores.barra,
              rotulo: r.modo == ModoParcelados.rigido
                  ? 'Tudo que falta pagar no cartão'
                  : 'Faturas em aberto',
              valor: r.comprometidoCartao,
            ),
            _LinhaCalculo(
              cores: cores,
              cor: cores.barraSecundaria,
              rotulo: 'Contas fixas até o vencimento',
              valor: r.fixosDescontados,
            ),
            _LinhaCalculo(
              cores: cores,
              rotulo: 'Saldo em conta',
              valor: r.saldoContas,
            ),
          ],
          if (r.modo == ModoParcelados.parcela &&
              r.comprometidoProximasFaturas > 0) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: cores.trilho),
            const SizedBox(height: 10),
            _RodapeProximas(valor: r.comprometidoProximasFaturas, cores: cores),
          ],
        ],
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

/// Selo "Seguro" (escudo com check) ou "Estourado" (alerta), em pílula
/// translúcida sobre o fundo colorido.
class _SeloSituacao extends StatelessWidget {
  const _SeloSituacao({required this.negativo, required this.cores});
  final bool negativo;
  final CoresDestaque cores;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            negativo ? Icons.warning_amber_rounded : Icons.verified_user_rounded,
            size: 15,
            color: cores.texto,
          ),
          const SizedBox(width: 5),
          Text(
            negativo ? 'Estourado' : 'Seguro',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: cores.texto,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra de comprometimento em dois tons sobre o trilho do bloco.
class _BarraDupla extends StatelessWidget {
  const _BarraDupla({required this.faturas, required this.fixos, required this.cores});
  final double faturas;
  final double fixos;
  final CoresDestaque cores;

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
                  Container(color: cores.trilho),
                  Container(
                    width: (w * (faturas + fixos) * t).clamp(0, w).toDouble(),
                    color: cores.barraSecundaria,
                  ),
                  Container(
                    width: (w * faturas * t).clamp(0, w).toDouble(),
                    color: cores.barra,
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
  const _LinhaCalculo({
    required this.cores,
    this.cor,
    required this.rotulo,
    required this.valor,
  });
  final CoresDestaque cores;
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
              border: cor == null ? Border.all(color: cores.apoio, width: 1.2) : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: cores.apoio),
            ),
          ),
          const SizedBox(width: 8),
          ValorMonetario(
            valor,
            estilo: TextStyle(fontSize: 13, color: cores.texto),
          ),
        ],
      ),
    );
  }
}

/// Rodapé "Próximas faturas · R$ X comprometidos" (modo por parcela).
class _RodapeProximas extends ConsumerWidget {
  const _RodapeProximas({required this.valor, required this.cores});
  final int valor;
  final CoresDestaque cores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final estilo = TextStyle(fontSize: 12.5, color: cores.apoio);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Os dois lados dividem a largura (2:3): numa linha só em telas
        // normais e sem estourar em telas estreitas com fonte grande.
        Flexible(
          flex: 2,
          child: Text('Próximas faturas', maxLines: 1, overflow: TextOverflow.ellipsis, style: estilo),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            '${Moeda.formatar(valor, ocultar: ocultar)} comprometidos',
            textAlign: TextAlign.right,
            style: ValorMonetario.tabular(TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: cores.texto,
            )),
          ),
        ),
      ],
    );
  }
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
