import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatadores/data.dart';
import '../../core/formatadores/moeda.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/estado_vazio.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/banco.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/competencia.dart';
import '../../domain/enums.dart';
import '../../domain/investimentos.dart';
import '../../core/widgets/titulo_tela.dart';
import '../../core/widgets/chip_status.dart';
import '../../core/widgets/bloco_destaque.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/icones.dart';
import '../categorias/seletor_categoria.dart';

/// Investimentos (V2): patrimônio e evolução mensal, lista por tipo e metas.
class InvestimentosPage extends ConsumerWidget {
  const InvestimentosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carregado = ref.watch(investimentosProvider).hasValue;
    final investimentos = [for (final i in ref.watch(investimentosProvider).ou) if (i.ativo) i];
    final saldos = ref.watch(saldosInvestimentosProvider);
    final patrimonio = ref.watch(patrimonioProvider);
    final metas = [for (final m in ref.watch(metasProvider).ou) if (m.ativa) m];
    final progresso = ref.watch(progressoMetasProvider);
    final tema = Theme.of(context);

    // Carteira numa lista só, agrupada pela ordem dos tipos.
    final ordenados = [...investimentos]
      ..sort((a, b) => a.tipo.index.compareTo(b.tipo.index));

    return Scaffold(
      appBar: TituloTela.appBar(
        'Investimentos',
        actions: [
          AcaoTitulo(
            tooltip: 'Novo investimento',
            icone: Icons.add_rounded,
            onPressed: () => context.push(Rotas.novoInvestimento),
          ),
        ],
      ),
      body: !carregado
          ? const SizedBox.shrink()
          : investimentos.isEmpty && metas.isEmpty
              ? EstadoVazio(
                  icone: Icons.trending_up_rounded,
                  titulo: 'Nenhum investimento cadastrado',
                  mensagem: 'Cadastre sua reserva, CDB, tesouro ou ações para '
                      'acompanhar o patrimônio e as metas.',
                  acao: 'Novo investimento',
                  onAcao: () => context.push(Rotas.novoInvestimento),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
                  children: [
                    _CardPatrimonio(total: patrimonio),
                    const SizedBox(height: 12),
                    if (ordenados.isNotEmpty)
                      Card(
                        child: Column(
                          children: [
                            CabecalhoCard(
                              'Carteira',
                              direita: Text(
                                '${ordenados.length} '
                                '${ordenados.length == 1 ? 'investimento' : 'investimentos'}',
                                style: tema.textTheme.bodySmall
                                    ?.copyWith(color: context.coresLastro.textoApoio),
                              ),
                            ),
                            ...comDivisores([
                              for (final i in ordenados)
                                _LinhaInvestimento(
                                  investimento: i,
                                  saldo: saldos[i.id] ?? 0,
                                  patrimonio: patrimonio,
                                ),
                            ]),
                            const SizedBox(height: 6),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CabecalhoCard(
                              'Metas',
                              direita: LinkOuro(
                                'Nova meta',
                                onPressed: () => context.push(Rotas.novaMeta),
                              ),
                            ),
                            if (metas.isEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                child: Text(
                                  'Nenhuma meta ainda. Crie uma para saber quanto aportar por mês.',
                                  style: tema.textTheme.bodyMedium
                                      ?.copyWith(color: context.coresLastro.textoApoio),
                                ),
                              ),
                            ...comDivisores(
                              [
                                for (final m in metas)
                                  if (progresso[m.id] != null)
                                    _CartaoMeta(meta: m, progresso: progresso[m.id]!),
                              ],
                              recuo: 16,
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

/// Linha da carteira: ícone do tipo na cor da paleta, nome, tipo e % do
/// patrimônio, e o saldo à direita.
class _LinhaInvestimento extends StatelessWidget {
  const _LinhaInvestimento({
    required this.investimento,
    required this.saldo,
    required this.patrimonio,
  });
  final Investimento investimento;
  final int saldo;
  final int patrimonio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final pct = patrimonio > 0 ? ' · ${(saldo * 100 / patrimonio).round()}% do patrimônio' : '';
    return InkWell(
      onTap: () => context.push(Rotas.investimento(investimento.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            IconeCategoria(
              icone: iconeInvestimento(investimento.tipo),
              cor: corInvestimento(investimento.tipo),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    investimento.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${investimento.tipo.rotulo}$pct',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Saldos grandes reduzem a fonte em telas estreitas em vez de estourar.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: ValorMonetario(saldo, estilo: const TextStyle(fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Patrimônio no bloco grafite: total, aporte líquido do mês em verde e a
/// evolução mensal em linha ouro (área quase transparente).
class _CardPatrimonio extends ConsumerWidget {
  const _CardPatrimonio({required this.total});
  final int total;

  static const _texto = PaletaLastro.marfim;
  static const _apoio = PaletaLastro.apoioEscuro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mensal = ref.watch(patrimonioMensalProvider);
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final entradas = mensal.entries.toList();
    final temHistorico = entradas.any((e) => e.value != 0);
    final maximo = entradas.fold<int>(0, (m, e) => e.value > m ? e.value : m);
    const cor = PaletaLastro.ouro;
    final verde = CoresLastro.escuro.positivo;

    // Aportes − resgates com data no mês atual (só exibição).
    final hoje = DateTime.now();
    var aporteMes = 0;
    for (final m in ref.watch(movimentosInvProvider)) {
      if (m.data.year != hoje.year || m.data.month != hoje.month) continue;
      if (m.tipo == TipoMovimentoInvestimento.aporte) aporteMes += m.valor;
      if (m.tipo == TipoMovimentoInvestimento.resgate) aporteMes -= m.valor;
    }
    final nomeMes = FormatoData.mes(hoje);
    final pequeno = Theme.of(context).textTheme.bodySmall!.copyWith(color: _apoio, fontSize: 12.5);

    return BlocoDestaque(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patrimônio investido', style: pequeno.copyWith(fontSize: 13)),
          const SizedBox(height: 2),
          ValorMonetario(
            total,
            corMoeda: _apoio,
            estilo: const TextStyle(
              fontSize: 36,
              height: 1.15,
              color: _texto,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          if (aporteMes == 0)
            Text('Nenhum aporte em $nomeMes', style: pequeno)
          else
            Text.rich(TextSpan(style: pequeno, children: [
              TextSpan(
                text: '${aporteMes > 0 ? '+ ' : '− '}'
                    '${Moeda.formatar(aporteMes.abs(), ocultar: ocultar)}',
                style: TextStyle(
                  color: aporteMes > 0 ? verde : CoresLastro.escuro.negativo,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              TextSpan(text: aporteMes > 0 ? ' aportados em $nomeMes' : ' resgatados em $nomeMes'),
            ])),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: !temHistorico
                ? Center(
                    child: Text('A evolução mensal aparece depois do primeiro aporte.',
                        textAlign: TextAlign.center, style: pequeno),
                  )
                : LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maximo * 1.2,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        topTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: 2,
                            getTitlesWidget: (v, _) => Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(_mes(entradas[v.toInt()].key),
                                  style: pequeno.copyWith(fontSize: 11)),
                            ),
                          ),
                        ),
                      ),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => PaletaLastro.marfim,
                          getTooltipItems: (spots) => [
                            for (final s in spots)
                              LineTooltipItem(
                                '${FormatoData.mesAno(entradas[s.x.toInt()].key.primeiroDia)}\n'
                                '${Moeda.formatar(entradas[s.x.toInt()].value, ocultar: ocultar)}',
                                const TextStyle(
                                  color: PaletaLastro.grafite,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < entradas.length; i++)
                              FlSpot(i.toDouble(), entradas[i].value.toDouble()),
                          ],
                          isCurved: true,
                          curveSmoothness: 0.25,
                          color: cor,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [cor.withValues(alpha: 0.12), cor.withValues(alpha: 0)],
                            ),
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

  static String _mes(Competencia c) {
    const n = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];
    return n[c.mes - 1];
  }
}

class _CartaoMeta extends ConsumerWidget {
  const _CartaoMeta({required this.meta, required this.progresso});
  final Meta meta;
  final ProgressoMeta progresso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    String moeda(int v) => Moeda.formatar(v, ocultar: ocultar);
    final (rotulo, tom, icone) = switch (progresso.situacao) {
      SituacaoMeta.atingida => ('Atingida', TomStatus.positivo, Icons.emoji_events_rounded),
      SituacaoMeta.noRitmo => ('No ritmo', TomStatus.positivo, Icons.trending_up_rounded),
      SituacaoMeta.atrasada => ('Atrasada', TomStatus.alerta, Icons.schedule_rounded),
    };
    return InkWell(
      onTap: () => context.push(Rotas.editarMeta(meta.id)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(meta.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                ChipStatus(rotulo, tom: tom, icone: icone),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${moeda(progresso.atual)} de ${moeda(progresso.alvo)} · '
              '${(progresso.percentual * 100).round()}%',
              style: tema.textTheme.bodySmall?.copyWith(
                color: cores.textoApoio,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            // A barra da meta é sempre ouro (o que é "seu"); o status vai no chip.
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progresso.percentual),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  color: cores.ouro,
                  backgroundColor: cores.superficieElevada,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              progresso.situacao == SituacaoMeta.atingida
                  ? 'Meta alcançada. Parabéns!'
                  : 'Faltam ${moeda(progresso.aporteMensalNecessario)} por mês até '
                      '${FormatoData.dia(meta.prazo)} '
                      '(${progresso.mesesRestantes} ${progresso.mesesRestantes == 1 ? 'mês' : 'meses'})',
              style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio),
            ),
          ],
        ),
      ),
    );
  }
}
