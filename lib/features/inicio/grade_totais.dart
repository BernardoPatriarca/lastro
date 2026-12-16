import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/moeda.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';

/// Saldo atual total das contas, em destaque discreto.
class CardSaldoContas extends ConsumerWidget {
  const CardSaldoContas({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saldo = ref.watch(saldoTotalProvider);
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cores.superficieElevada,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.account_balance_wallet_outlined, size: 20, color: cores.ouro),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saldo nas contas',
                        style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio)),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ValorMonetario(
                        saldo,
                        colorirPorSinal: saldo < 0,
                        negativoEmCoral: true,
                        estilo: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cores.textoApoio),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ganhos, Gastos, Investido e Saldo do mês (mês selecionado), em grade 2×2.
/// Cor só quando tem significado: ganhos e saldo positivo em verde com "+",
/// investido em ouro, gastos na cor normal com "−".
class GradeTotais extends ConsumerWidget {
  const GradeTotais({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(totaisDoMesProvider);
    final projecao = ref.watch(projecaoDoMesProvider);
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final cores = context.coresLastro;
    final qtdGanhos = ref
        .watch(lancamentosDoMesProvider)
        .where((l) => l.tipo == TipoLancamento.ganho)
        .length;

    String pct(double v) {
      final p = v * 100;
      return '${p.toStringAsFixed(p == p.roundToDouble() ? 0 : 1).replaceAll('.', ',')}%';
    }

    // "No ritmo": quanto sobra dos ganhos se os gastos seguirem o ritmo atual
    // (só no mês corrente, quando há projeção). Só exibição.
    final sobraNoRitmo = projecao == null ? null : t.ganhos - projecao.projetado;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MiniCard(
                rotulo: 'Ganhos',
                valor: t.ganhos,
                mostrarMais: true,
                colorir: true,
                legenda: qtdGanhos == 1 ? '1 lançamento' : '$qtdGanhos lançamentos',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniCard(
                rotulo: 'Gastos',
                valor: t.gastos, // como no mockup: sem sinal, cor normal
                legenda: t.ganhos > 0 ? '${pct(t.gastos / t.ganhos)} dos ganhos' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MiniCard(
                rotulo: 'Investido',
                valor: t.investido,
                cor: cores.ouro,
                legenda: t.ganhos > 0 ? 'Poupança de ${pct(t.taxaPoupanca)}' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniCard(
                rotulo: 'Saldo do mês',
                valor: t.saldo,
                mostrarMais: true,
                colorir: true,
                legenda: sobraNoRitmo == null
                    ? 'ganhos − gastos'
                    : 'No ritmo: ${Moeda.comSinal(sobraNoRitmo, ocultar: ocultar).replaceFirst('-', '− ').replaceFirst('+', '+ ')}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.rotulo,
    required this.valor,
    this.mostrarMais = false,
    this.colorir = false,
    this.cor,
    this.legenda,
  });
  final String rotulo;
  final int valor;
  final bool mostrarMais;
  final bool colorir;
  final Color? cor;
  final String? legenda;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rotulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ValorMonetario(
                valor,
                colorirPorSinal: colorir,
                mostrarMais: mostrarMais,
                negativoEmCoral: colorir,
                corMoeda: cor,
                estilo: TextStyle(fontSize: 18, color: cor),
              ),
            ),
            if (legenda != null) ...[
              const SizedBox(height: 3),
              Text(legenda!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: cores.textoApoio,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

/// Taxa de poupança do mês: investido ÷ ganhos.
class CardTaxaPoupanca extends ConsumerWidget {
  const CardTaxaPoupanca({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(totaisDoMesProvider);
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final pct = (t.taxaPoupanca * 100);
    final texto = t.ganhos <= 0
        ? 'Sem ganhos neste mês'
        : '${Moeda.formatar(t.investido)} de ${Moeda.formatar(t.ganhos)} ganhos';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Taxa de poupança',
                      style: tema.textTheme.titleSmall
                          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                Text(
                  '${pct.toStringAsFixed(pct == pct.roundToDouble() ? 0 : 1).replaceAll('.', ',')}%',
                  style: ValorMonetario.tabular(tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cores.ouro,
                  )),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: t.taxaPoupanca.clamp(0, 1).toDouble()),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: cores.ouro,
                  backgroundColor: cores.borda,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(texto, style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio)),
          ],
        ),
      ),
    );
  }
}
