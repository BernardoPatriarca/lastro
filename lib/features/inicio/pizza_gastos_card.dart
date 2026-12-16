import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/moeda.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/resumo_mes.dart';
import '../../core/theme/cores_lastro.dart';

/// Gastos do mês por categoria: anel com o total no centro e legenda à
/// direita com o percentual (cores das categorias).
class PizzaGastosCard extends ConsumerStatefulWidget {
  const PizzaGastosCard({super.key});

  @override
  ConsumerState<PizzaGastosCard> createState() => _PizzaGastosCardState();
}

class _PizzaGastosCardState extends ConsumerState<PizzaGastosCard> {
  int _tocada = -1;

  @override
  Widget build(BuildContext context) {
    final fatias = limitarFatias(ref.watch(gastosPorCategoriaProvider), 6);
    final categorias = ref.watch(categoriasPorIdProvider);
    final tema = Theme.of(context);
    final total = fatias.fold<int>(0, (s, f) => s + f.valor);

    String nome(FatiaCategoria f) => f.categoriaId == idOutras
        ? 'Outras'
        : f.categoriaId == null
            ? 'Sem categoria'
            : categorias[f.categoriaId]?.nome ?? 'Categoria';
    Color cor(int i, FatiaCategoria f) {
      if (f.categoriaId == idOutras || f.categoriaId == null) return tema.colorScheme.outline;
      final c = categorias[f.categoriaId];
      return c != null ? Color(c.cor) : PaletaLastro.categorias[i % PaletaLastro.categorias.length];
    }

    final cores = context.coresLastro;
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final tocada = _tocada >= 0 && _tocada < fatias.length ? _tocada : -1;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CabecalhoCard('Gastos por categoria'),
          if (fatias.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Center(
                child: Text('Nenhum gasto neste mês — toque em + para adicionar.',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodyMedium?.copyWith(color: cores.textoApoio)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  // Anel (não pizza cheia) com o total do mês no centro.
                  SizedBox(
                    width: 128,
                    height: 128,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 46,
                            startDegreeOffset: -90,
                            pieTouchData: PieTouchData(
                              touchCallback: (evento, resposta) {
                                final i = resposta?.touchedSection?.touchedSectionIndex ?? -1;
                                if (i != _tocada && evento.isInterestedForInteractions) {
                                  setState(() => _tocada = i);
                                } else if (!evento.isInterestedForInteractions && _tocada != -1) {
                                  setState(() => _tocada = -1);
                                }
                              },
                            ),
                            sections: [
                              for (var i = 0; i < fatias.length; i++)
                                PieChartSectionData(
                                  value: fatias[i].valor.toDouble(),
                                  color: cor(i, fatias[i]),
                                  radius: i == tocada ? 16 : 12,
                                  showTitle: false,
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Moeda.compacto(
                                    tocada >= 0 ? fatias[tocada].valor : total,
                                    ocultar: ocultar,
                                  ),
                                  style: ValorMonetario.tabular(const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  )),
                                ),
                                Text(
                                  tocada >= 0 ? nome(fatias[tocada]) : 'no mês',
                                  style: TextStyle(fontSize: 10.5, color: cores.textoApoio),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  // Legenda à direita, com percentual.
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < fatias.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: cor(i, fatias[i]),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    nome(fatias[i]),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: i == tocada ? FontWeight.w700 : FontWeight.w400,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${(fatias[i].valor * 100 / total).round()}%',
                                  style: ValorMonetario.tabular(TextStyle(
                                    fontSize: 12.5,
                                    color: cores.textoApoio,
                                  )),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
