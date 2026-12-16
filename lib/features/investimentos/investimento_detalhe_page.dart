import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/icones.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/theme/tema.dart';
import '../../core/widgets/lista_em_card.dart';
import '../categorias/seletor_categoria.dart';

import '../../core/formatadores/data.dart';
import '../../core/router/app_router.dart';
import '../../core/widgets/estado_vazio.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/banco.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../data/servicos/servicos.dart';
import '../../domain/enums.dart';
import 'movimento_dialog.dart';

/// Detalhe do investimento: saldo, histórico de movimentos e as ações
/// Aporte, Resgate e Atualizar saldo.
class InvestimentoDetalhePage extends ConsumerWidget {
  const InvestimentoDetalhePage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inv = ref.watch(investimentosProvider).ou.where((i) => i.id == id).firstOrNull;
    final tema = Theme.of(context);
    if (inv == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EstadoVazio(
          icone: Icons.search_off_rounded,
          titulo: 'Investimento não encontrado',
        ),
      );
    }
    final saldo = ref.watch(saldosInvestimentosProvider)[id] ?? 0;
    final movs = [
      for (final m in ref.watch(movimentosInvestimentoProvider).ou)
        if (m.investimentoId == id) m,
    ]..sort((a, b) {
        final c = b.data.compareTo(a.data);
        return c != 0 ? c : b.id.compareTo(a.id);
      });

    Widget acao(IconData icone, String rotulo, AcaoInvestimento a) => Expanded(
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            onPressed: () => abrirMovimentoInvestimento(context, ref, inv, a, saldoAtual: saldo),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icone),
                const SizedBox(height: 2),
                Text(rotulo, style: const TextStyle(fontSize: 12), maxLines: 1),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(inv.nome,
            style: TemaLastro.estiloTitulo(tema.colorScheme.onSurface, tamanho: 24)),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Rotas.editarInvestimento(id)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconeCategoria(
                        icone: iconeInvestimento(inv.tipo),
                        cor: corInvestimento(inv.tipo),
                        tamanho: 32,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(inv.tipo.rotulo,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodyMedium
                                ?.copyWith(color: context.coresLastro.textoApoio)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ValorMonetario(saldo, estilo: const TextStyle(fontSize: 32, letterSpacing: -0.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              acao(Icons.add_circle_outline_rounded, 'Aporte', AcaoInvestimento.aporte),
              const SizedBox(width: 8),
              acao(Icons.remove_circle_outline_rounded, 'Resgate', AcaoInvestimento.resgate),
              const SizedBox(width: 8),
              acao(Icons.published_with_changes_rounded, 'Atualizar saldo',
                  AcaoInvestimento.atualizarSaldo),
            ],
          ),
          const SizedBox(height: 20),
          if (movs.isEmpty)
            const SizedBox(
              height: 240,
              child: EstadoVazio(
                icone: Icons.history_rounded,
                titulo: 'Nenhum movimento ainda',
                mensagem: 'Faça um aporte ou atualize o saldo para começar.',
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  const CabecalhoCard('Histórico'),
                  ...comDivisores([for (final m in movs) _LinhaMovimento(movimento: m)]),
                  const SizedBox(height: 4),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LinhaMovimento extends ConsumerWidget {
  const _LinhaMovimento({required this.movimento});
  final MovimentoInvestimento movimento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final m = movimento;
    final (titulo, icone, cor, sinal) = switch (m.tipo) {
      TipoMovimentoInvestimento.aporte =>
        ('Aporte', Icons.south_west_rounded, context.coresLastro.positivo, 1),
      TipoMovimentoInvestimento.resgate =>
        ('Resgate', Icons.north_east_rounded, context.coresLastro.negativo, -1),
      TipoMovimentoInvestimento.atualizacaoSaldo =>
        ('Saldo atualizado para', Icons.published_with_changes_rounded, context.coresLastro.ouro, 0),
    };
    return Dismissible(
      key: ValueKey('m${m.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: tema.colorScheme.error.withValues(alpha: 0.9),
        child: Icon(Icons.delete_rounded, color: tema.colorScheme.onError),
      ),
      confirmDismiss: (_) async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Excluir movimento?'),
            content: Text(m.lancamentoId != null
                ? 'O lançamento na conta também será excluído.'
                : 'O saldo será recalculado sem esta atualização.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(80, 44)),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
        if (ok != true) return false;
        await ref.read(servicoInvestimentoProvider).excluirMovimento(m);
        return true;
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: IconeCategoria(icone: icone, cor: cor),
        title: Text(titulo),
        subtitle: Text(FormatoData.dia(m.data)),
        trailing: ValorMonetario(
          m.valor,
          mostrarMais: sinal != 0,
          estilo: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
