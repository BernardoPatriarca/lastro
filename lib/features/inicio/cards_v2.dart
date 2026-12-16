import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatadores/moeda.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/chip_status.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/alertas.dart';
import '../../domain/investimentos.dart';
import '../../domain/orcamento.dart';
import '../categorias/seletor_categoria.dart';
import '../orcamento/barra_orcamento.dart';

/// Alertas do momento (crédito, vencimentos, orçamento, metas, backup).
class AlertasCard extends ConsumerStatefulWidget {
  const AlertasCard({super.key});

  @override
  ConsumerState<AlertasCard> createState() => _AlertasCardState();
}

class _AlertasCardState extends ConsumerState<AlertasCard> {
  bool _todos = false;
  static const _visiveis = 3;

  void _abrir(Alerta a) {
    switch (a.destino) {
      case DestinoAlerta.credito:
      case DestinoAlerta.cartoes:
        context.go(Rotas.cartoes);
      case DestinoAlerta.lancamentos:
        context.go(Rotas.lancamentos);
      case DestinoAlerta.investimentos:
        context.go(Rotas.investimentos);
      case DestinoAlerta.orcamento:
        context.push(Rotas.orcamento);
      case DestinoAlerta.configuracoes:
        context.push(Rotas.configuracoes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertas = ref.watch(alertasProvider);
    if (alertas.isEmpty) return const SizedBox.shrink();
    final cores = context.coresLastro;
    final mostrados = _todos ? alertas : alertas.take(_visiveis).toList();

    (Color, Color) tom(NivelAlerta n) => switch (n) {
          NivelAlerta.critico => (cores.negativoSuave, cores.negativo),
          NivelAlerta.atencao => (cores.alertaSuave, cores.alerta),
          NivelAlerta.info => (cores.superficieElevada, cores.textoApoio),
        };
    IconData icone(NivelAlerta n) => switch (n) {
          NivelAlerta.critico => Icons.error_outline_rounded,
          NivelAlerta.atencao => Icons.warning_amber_rounded,
          NivelAlerta.info => Icons.info_outline_rounded,
        };
    final maisGrave = alertas.any((a) => a.nivel == NivelAlerta.critico)
        ? TomStatus.negativo
        : TomStatus.alerta;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CabecalhoCard(
              'Alertas',
              direita: ChipStatus('${alertas.length}', tom: maisGrave),
            ),
            ...comDivisores([
              for (final a in mostrados)
                InkWell(
                  onTap: () => _abrir(a),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: tom(a.nivel).$1,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(icone(a.nivel), size: 20, color: tom(a.nivel).$2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.titulo,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(a.detalhe,
                                  style: TextStyle(fontSize: 12, color: cores.textoApoio)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ]),
            if (alertas.length > _visiveis)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                child: TextButton.icon(
                  onPressed: () => setState(() => _todos = !_todos),
                  icon: Icon(_todos ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                  label: Text(_todos ? 'Mostrar menos' : 'Ver todos (${alertas.length - _visiveis} a mais)'),
                ),
              )
            else
              const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// "Projeção do mês": quanto o mês fecha no ritmo atual de gastos.
class ProjecaoCard extends ConsumerWidget {
  const ProjecaoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(projecaoDoMesProvider);
    if (p == null) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final cores = context.coresLastro;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Projeção do mês',
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleSmall
                            ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  if (p.passaDosGanhos)
                    // Encolhe em telas estreitas em vez de estourar a linha.
                    const Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ChipStatus('Passa dos ganhos', tom: TomStatus.negativo),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ValorMonetario(
                  p.projetado,
                  estilo: TextStyle(
                    fontSize: 24,
                    color: p.passaDosGanhos ? cores.negativo : null,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                p.gastoAteAgora == 0
                    ? 'Sem gastos até agora neste mês.'
                    : 'No ritmo atual você termina o mês gastando isso '
                        '(até hoje: ${Moeda.formatar(p.gastoAteAgora)}).',
                style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio),
              ),
              if (p.passaDosGanhos)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Isso passa dos ganhos do mês (${Moeda.formatar(p.ganhos)}).',
                    style: tema.textTheme.bodySmall?.copyWith(color: cores.negativo, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Top 5 categorias do mês, com barra de orçamento quando há limite.
class TopCategoriasCard extends ConsumerWidget {
  const TopCategoriasCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = ref.watch(topCategoriasProvider);
    final categorias = ref.watch(categoriasPorIdProvider);
    if (top.isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CabecalhoCard(
              'Top categorias do mês',
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 2),
              direita: LinkOuro('Orçamento', onPressed: () => context.push(Rotas.orcamento)),
            ),
            ...comDivisores([
              for (final t in top)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconeCategoria(categoria: categorias[t.categoriaId]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(categorias[t.categoriaId]?.nome ?? 'Categoria',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                          ValorMonetario(t.gasto,
                              estilo: tema.textTheme.bodyMedium?.copyWith(fontSize: 14)),
                        ],
                      ),
                      if (t.limite != null) ...[
                        const SizedBox(height: 8),
                        BarraOrcamento(gasto: t.gasto, limite: t.limite!, altura: 6),
                        const SizedBox(height: 4),
                        Text(
                          '${(percentualUsado(t.gasto, t.limite!) * 100).round()}% de ${Moeda.formatar(t.limite!)}',
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: corDoNivel(context, nivelOrcamento(t.gasto, t.limite!)),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ]),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// Progresso das metas ativas.
class MetasCard extends ConsumerWidget {
  const MetasCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progresso = ref.watch(progressoMetasProvider);
    final metas = [for (final m in ref.watch(metasProvider).ou) if (m.ativa) m];
    if (metas.isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final temAtrasada = metas.any((m) => progresso[m.id]?.situacao == SituacaoMeta.atrasada);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: InkWell(
          onTap: () => context.go(Rotas.investimentos),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Metas',
                          style: tema.textTheme.titleSmall
                              ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    temAtrasada
                        ? const ChipStatus('Atrasada', tom: TomStatus.alerta)
                        : const ChipStatus('No ritmo', tom: TomStatus.positivo),
                  ],
                ),
                const SizedBox(height: 8),
                for (final m in metas.take(3))
                  if (progresso[m.id] != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(m.nome,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              ),
                              Text('${(progresso[m.id]!.percentual * 100).round()}%',
                                  style: ValorMonetario.tabular(tema.textTheme.labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w700, color: cores.textoApoio))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progresso[m.id]!.percentual,
                              minHeight: 6,
                              // Meta é "sua": barra sempre em ouro.
                              color: cores.ouro,
                              backgroundColor: cores.borda,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
