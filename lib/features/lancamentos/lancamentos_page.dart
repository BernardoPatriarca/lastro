import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/formatadores/data.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/estado_vazio.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/widgets/seletor_mes.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/banco.dart';
import '../../data/derivados.dart';
import '../../domain/datas.dart';
import '../../domain/enums.dart';
import 'lancamento_util.dart';
import 'filtro_lancamentos.dart';
import 'filtros_sheet.dart';
import 'lancamento_acoes.dart';
import 'pendentes_secao.dart';
import '../../core/widgets/titulo_tela.dart';

class _CabecalhoDia {
  const _CabecalhoDia(this.data, this.total);
  final DateTime data;
  final int total;
}

/// Agrupa por dia (a lista já vem ordenada do mais recente para o mais antigo).
List<Object> agruparPorDia(List<Lancamento> lancs) {
  final saida = <Object>[];
  var i = 0;
  while (i < lancs.length) {
    final dia = lancs[i].data;
    var fim = i;
    var total = 0;
    while (fim < lancs.length && mesmoDia(lancs[fim].data, dia)) {
      total += contribuicaoDoDia(lancs[fim]);
      fim++;
    }
    saida.add(_CabecalhoDia(dia, total));
    saida.addAll(lancs.getRange(i, fim));
    i = fim;
  }
  return saida;
}

/// Grupos do dia (cabeçalho + lançamentos), montados de [agruparPorDia].
final _gruposProvider = Provider<List<(_CabecalhoDia, List<Lancamento>)>>((ref) {
  final grupos = <(_CabecalhoDia, List<Lancamento>)>[];
  for (final e in agruparPorDia(ref.watch(lancamentosFiltradosProvider))) {
    if (e is _CabecalhoDia) {
      grupos.add((e, <Lancamento>[]));
    } else {
      grupos.last.$2.add(e as Lancamento);
    }
  }
  return grupos;
});

class LancamentosPage extends ConsumerStatefulWidget {
  const LancamentosPage({super.key});

  @override
  ConsumerState<LancamentosPage> createState() => _LancamentosPageState();
}

class _LancamentosPageState extends ConsumerState<LancamentosPage> {
  late final _busca = TextEditingController(text: ref.read(filtroLancamentosProvider).busca);

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtro = ref.watch(filtroLancamentosProvider);
    final grupos = ref.watch(_gruposProvider);
    final totais = ref.watch(totaisDoMesProvider);

    return Scaffold(
      appBar: TituloTela.appBar(
        'Lançamentos',
        actions: [
          AcaoTitulo(
            tooltip: 'Filtros',
            icone: Icons.tune_rounded,
            badge: filtro.quantidade,
            onPressed: () => abrirFiltros(context, ref),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Busca por descrição, sempre à mão.
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: TextField(
                controller: _busca,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar por descrição',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  suffixIcon: filtro.busca.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _busca.clear();
                            ref.read(filtroLancamentosProvider.notifier).busca('');
                          },
                        ),
                ),
                onChanged: ref.read(filtroLancamentosProvider.notifier).busca,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: ChipsFiltro()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: Row(
                children: [
                  _Resumo('Ganhos', totais.ganhos, positivo: true),
                  const SizedBox(width: 12),
                  _Resumo('Gastos', totais.gastos, positivo: false),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: PendentesSecao()),
          if (grupos.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EstadoVazio(
                icone: filtro.ativo
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_outlined,
                titulo: filtro.ativo
                    ? 'Nada encontrado com esses filtros'
                    : 'Nenhum lançamento neste mês',
                mensagem: filtro.ativo
                    ? 'Tente limpar a busca ou os filtros.'
                    : 'Toque em + para adicionar.',
              ),
            )
          else
            SliverList.builder(
              itemCount: grupos.length,
              itemBuilder: (context, i) {
                final (dia, lancs) = grupos[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Cabecalho(dia),
                      Card(
                        child: Column(
                          children: comDivisores([
                            for (final l in lancs)
                              LinhaLancamentoDispensavel(
                                key: ValueKey(l.id),
                                lancamento: l,
                              ),
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

/// Filtros como chips roláveis. O primeiro mostra o mês (toque para trocar);
/// os outros ligam/desligam atalhos do filtro (gastos, ganhos, crédito) e
/// mostram os filtros escolhidos na folha (categoria, conta, cartão).
class ChipsFiltro extends ConsumerWidget {
  const ChipsFiltro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(filtroLancamentosProvider);
    final ctl = ref.read(filtroLancamentosProvider.notifier);
    final mes = ref.watch(mesSelecionadoProvider);
    final categorias = ref.watch(categoriasPorIdProvider);
    final contas = ref.watch(contasPorIdProvider);
    final cartoes = ref.watch(cartoesPorIdProvider);

    void alternarTipo(TipoLancamento t) {
      final tipos = {...f.tipos};
      tipos.contains(t) ? tipos.remove(t) : tipos.add(t);
      ctl.definir(f.copiar(tipos: tipos));
    }

    final nomeMes = DateFormat('MMMM', 'pt_BR').format(mes.primeiroDia);
    final chips = <Widget>[
      _Chip(
        rotulo: nomeMes[0].toUpperCase() + nomeMes.substring(1) +
            (mes.primeiroDia.year == DateTime.now().year ? '' : ' ${mes.primeiroDia.year}'),
        selecionado: true,
        icone: Icons.expand_more_rounded,
        onTap: () => _escolherMes(context),
      ),
      _Chip(
        rotulo: 'Gastos',
        selecionado: f.tipos.contains(TipoLancamento.gasto),
        onTap: () => alternarTipo(TipoLancamento.gasto),
      ),
      _Chip(
        rotulo: 'Ganhos',
        selecionado: f.tipos.contains(TipoLancamento.ganho),
        onTap: () => alternarTipo(TipoLancamento.ganho),
      ),
      _Chip(
        rotulo: 'Crédito',
        selecionado: f.forma == FormaPagamento.credito,
        onTap: () => ctl.definir(f.copiar(
          forma: () => f.forma == FormaPagamento.credito ? null : FormaPagamento.credito,
        )),
      ),
      if (f.forma != null && f.forma != FormaPagamento.credito)
        _Chip(
          rotulo: f.forma!.rotulo,
          selecionado: true,
          icone: Icons.close_rounded,
          onTap: () => ctl.definir(f.copiar(forma: () => null)),
        ),
      if (f.categoriaId != null)
        _Chip(
          rotulo: categorias[f.categoriaId]?.nome ?? 'Categoria',
          selecionado: true,
          icone: Icons.close_rounded,
          onTap: () => ctl.definir(f.copiar(categoriaId: () => null)),
        ),
      if (f.contaId != null)
        _Chip(
          rotulo: contas[f.contaId]?.nome ?? 'Conta',
          selecionado: true,
          icone: Icons.close_rounded,
          onTap: () => ctl.definir(f.copiar(contaId: () => null)),
        ),
      if (f.cartaoId != null)
        _Chip(
          rotulo: cartoes[f.cartaoId]?.nome ?? 'Cartão',
          selecionado: true,
          icone: Icons.close_rounded,
          onTap: () => ctl.definir(f.copiar(cartaoId: () => null)),
        ),
      _Chip(
        rotulo: 'Mais filtros',
        selecionado: false,
        icone: Icons.tune_rounded,
        onTap: () => abrirFiltros(context, ref),
      ),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => Center(child: chips[i]),
      ),
    );
  }

  /// Folha com o seletor de mês (setas e "voltar ao mês atual").
  void _escolherMes(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Mês',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const SeletorMes(),
              Text('Toque no nome do mês para voltar ao mês atual.',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodySmall
                      ?.copyWith(color: ctx.coresLastro.textoApoio)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip de filtro: ouro suave quando ligado.
class _Chip extends StatelessWidget {
  const _Chip({required this.rotulo, required this.selecionado, required this.onTap, this.icone});
  final String rotulo;
  final bool selecionado;
  final VoidCallback onTap;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final cores = context.coresLastro;
    final frente = selecionado ? esquema.onPrimaryContainer : esquema.onSurface;
    return Material(
      color: selecionado ? esquema.primaryContainer : esquema.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selecionado ? Colors.transparent : cores.borda),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(rotulo,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selecionado ? FontWeight.w600 : FontWeight.w500,
                    color: frente,
                  )),
              if (icone != null) ...[
                const SizedBox(width: 4),
                Icon(icone, size: 16, color: frente),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo(this.rotulo, this.valor, {required this.positivo});
  final String rotulo;
  final int valor;
  final bool positivo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rotulo,
                  style: tema.textTheme.bodySmall?.copyWith(color: context.coresLastro.textoApoio)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ValorMonetario(
                  positivo ? valor : -valor,
                  colorirPorSinal: valor != 0,
                  mostrarMais: true,
                  estilo: const TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho(this.dia);
  final _CabecalhoDia dia;

  /// "HOJE, 16 DEZ", "ONTEM, 15 DEZ", "SEG, 14 DEZ".
  static String rotuloDia(DateTime d) {
    final hoje = soData(DateTime.now());
    final String prefixo;
    if (mesmoDia(d, hoje)) {
      prefixo = 'Hoje';
    } else if (mesmoDia(d, hoje.subtract(const Duration(days: 1)))) {
      prefixo = 'Ontem';
    } else {
      prefixo = DateFormat('EEE', 'pt_BR').format(d).replaceAll('.', '');
    }
    return '$prefixo, ${FormatoData.diaMesCurto(d)}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.coresLastro;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rotuloDia(dia.data),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: cores.textoApoio,
              ),
            ),
          ),
          if (dia.total != 0)
            ValorMonetario(
              dia.total,
              mostrarMais: true,
              estilo: TextStyle(fontSize: 12, color: cores.textoApoio),
            ),
        ],
      ),
    );
  }
}
