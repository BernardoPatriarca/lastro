import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatadores/data.dart';
import '../../core/router/app_router.dart';
import '../../core/widgets/estado_vazio.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/banco.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/competencia.dart';
import '../../domain/enums.dart';
import '../../domain/fatura.dart';
import '../lancamentos/lancamento_acoes.dart';
import 'cartao_visual.dart';
import 'pagar_fatura.dart';
import '../../core/widgets/chip_status.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/theme/tema.dart';

/// Detalhe do cartão: fatura atual (e navegação para as futuras/passadas),
/// lançamentos e parcelas, datas e botão "Pagar fatura".
class CartaoDetalhePage extends ConsumerStatefulWidget {
  const CartaoDetalhePage({super.key, required this.id});
  final int id;

  @override
  ConsumerState<CartaoDetalhePage> createState() => _CartaoDetalhePageState();
}

class _CartaoDetalhePageState extends ConsumerState<CartaoDetalhePage> {
  Competencia? _comp;

  @override
  Widget build(BuildContext context) {
    final resumo = ref
        .watch(resumosCartaoProvider)
        .where((r) => r.cartao.id == widget.id)
        .firstOrNull;
    if (resumo == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(cartoesProvider).hasValue
            ? const EstadoVazio(
                icone: Icons.credit_card_off_rounded,
                titulo: 'Cartão não encontrado',
              )
            : const SizedBox.shrink(),
      );
    }

    final cartao = resumo.cartao;
    final faturas = [
      for (final f in ref.watch(faturasProvider).ou)
        if (f.cartaoId == cartao.id) f,
    ];
    final totais = ref.watch(totaisFaturasProvider);
    final atual = resumo.ciclo.competencia;
    final comp = _comp ?? atual;

    // Limites da navegação: da fatura mais antiga até a mais distante.
    final comps = [for (final f in faturas) Competencia.parse(f.competencia)]..sort();
    final minimo = comps.isEmpty || atual < comps.first ? atual : comps.first;
    final maximo = comps.isEmpty || atual.somarMeses(1) > comps.last
        ? atual.somarMeses(1)
        : comps.last;

    final ciclo = cicloDaCompetencia(
      comp,
      diaFechamento: cartao.diaFechamento,
      diaVencimento: cartao.diaVencimento,
    );
    final fatura = faturas.where((f) => f.competencia == comp.chave).firstOrNull;
    final total = fatura == null ? 0 : (totais[fatura.id] ?? 0);
    final status = fatura == null
        ? statusEfetivo(StatusFatura.aberta, ciclo.dataFechamento, DateTime.now())
        : (fatura.status == StatusFatura.paga
            ? StatusFatura.paga
            : statusEfetivo(StatusFatura.aberta, fatura.dataFechamento, DateTime.now()));
    final lancs = fatura == null
        ? const <Lancamento>[]
        : [
            for (final l in ref.watch(lancamentosProvider).ou)
              if (l.faturaId == fatura.id) l,
          ];

    // Status de qualquer competência (com ou sem fatura criada).
    StatusFatura statusDe(Competencia c) {
      final f = faturas.where((f) => f.competencia == c.chave).firstOrNull;
      if (f?.status == StatusFatura.paga) return StatusFatura.paga;
      final fechamento = f?.dataFechamento ??
          cicloDaCompetencia(c,
                  diaFechamento: cartao.diaFechamento, diaVencimento: cartao.diaVencimento)
              .dataFechamento;
      return statusEfetivo(StatusFatura.aberta, fechamento, DateTime.now());
    }

    int totalDe(Competencia c) {
      final f = faturas.where((f) => f.competencia == c.chave).firstOrNull;
      return f == null ? 0 : (totais[f.id] ?? 0);
    }

    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          cartao.nome,
          style: TemaLastro.estiloTitulo(tema.colorScheme.onSurface, tamanho: 24),
        ),
        actions: [
          IconButton(
            tooltip: 'Editar cartão',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Rotas.editarCartao(cartao.id)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          CartaoVisual(resumo: resumo),
          const SizedBox(height: 16),
          // Faturas anteriores, atual e futuras: um chip por mês, com o valor.
          _ChipsFaturas(
            competencias: [
              for (var c = minimo; c <= maximo; c = c.somarMeses(1)) c,
            ],
            selecionada: comp,
            atual: atual,
            statusDe: statusDe,
            totalDe: totalDe,
            onSelecionar: (c) => setState(() => _comp = c == atual ? null : c),
          ),
          const SizedBox(height: 12),
          _ResumoFatura(
            comp: comp,
            total: total,
            ciclo: ciclo,
            status: status,
            fatura: fatura,
          ),
          const SizedBox(height: 12),
          if (lancs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: EstadoVazio(
                icone: Icons.receipt_long_rounded,
                titulo: 'Nenhuma compra nesta fatura',
                mensagem: 'Toque em + e escolha "Crédito" para lançar uma compra.',
              ),
            )
          else
            Card(
              child: Column(
                children: comDivisores([
                  for (final l in lancs)
                    LinhaLancamentoDispensavel(key: ValueKey(l.id), lancamento: l),
                ]),
              ),
            ),
          if (status != StatusFatura.paga) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: fatura == null || total <= 0
                  ? null
                  : () => pagarFaturaDialog(context, ref, cartao, fatura, total),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Pagar fatura'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Faixa rolável de chips "Nov · paga / R$ 1.640,12"; a selecionada em ouro
/// suave. Ao abrir (e ao trocar), rola até deixar a selecionada visível.
class _ChipsFaturas extends StatefulWidget {
  const _ChipsFaturas({
    required this.competencias,
    required this.selecionada,
    required this.atual,
    required this.statusDe,
    required this.totalDe,
    required this.onSelecionar,
  });

  final List<Competencia> competencias;
  final Competencia selecionada;
  final Competencia atual;
  final StatusFatura Function(Competencia) statusDe;
  final int Function(Competencia) totalDe;
  final ValueChanged<Competencia> onSelecionar;

  @override
  State<_ChipsFaturas> createState() => _ChipsFaturasState();
}

class _ChipsFaturasState extends State<_ChipsFaturas> {
  final _chaveSelecionada = GlobalKey();

  @override
  void initState() {
    super.initState();
    _mostrarSelecionada();
  }

  @override
  void didUpdateWidget(_ChipsFaturas antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.selecionada != widget.selecionada) _mostrarSelecionada();
  }

  void _mostrarSelecionada() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _chaveSelecionada.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.5, duration: const Duration(milliseconds: 200));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final c in widget.competencias) ...[
            if (c != widget.competencias.first) const SizedBox(width: 8),
            _chip(context, tema, cores, c),
          ],
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, ThemeData tema, CoresLastro cores, Competencia c) {
    final on = c == widget.selecionada;
    final mes = FormatoData.mesCurto(c.primeiroDia) +
        (c.ano != DateTime.now().year ? '/${c.ano % 100}' : '');
    // Status só nas faturas até a atual; as futuras mostram só o mês.
    final rotulo = c <= widget.atual
        ? '$mes · ${switch (widget.statusDe(c)) {
            StatusFatura.aberta => 'aberta',
            StatusFatura.fechada => 'fechada',
            StatusFatura.paga => 'paga',
          }}'
        : mes;
    final corTexto = on ? tema.colorScheme.onPrimaryContainer : cores.textoApoio;
    final corValor = on ? tema.colorScheme.onPrimaryContainer : tema.colorScheme.onSurface;
    return Material(
      key: on ? _chaveSelecionada : null,
      color: on ? tema.colorScheme.primaryContainer : tema.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: on || tema.brightness == Brightness.dark
            ? BorderSide.none
            : BorderSide(color: cores.borda),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => widget.onSelecionar(c),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rotulo, style: tema.textTheme.bodySmall?.copyWith(color: corTexto, fontSize: 12.5)),
              const SizedBox(height: 2),
              ValorMonetario(
                widget.totalDe(c),
                estilo: TextStyle(fontSize: 13, color: corValor),
                corMoeda: corValor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumoFatura extends StatelessWidget {
  const _ResumoFatura({
    required this.comp,
    required this.total,
    required this.ciclo,
    required this.status,
    required this.fatura,
  });
  final Competencia comp;
  final int total;
  final CicloFatura ciclo;
  final StatusFatura status;
  final Fatura? fatura;

  @override
  Widget build(BuildContext context) {
    final chip = switch (status) {
      StatusFatura.aberta => const ChipStatus('Aberta', tom: TomStatus.ouro),
      StatusFatura.fechada => const ChipStatus('Fechada', tom: TomStatus.alerta),
      StatusFatura.paga => const ChipStatus('Paga', tom: TomStatus.positivo),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CabecalhoCard(
              'Fatura de ${FormatoData.mesAno(comp.primeiroDia)}',
              direita: chip,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            ValorMonetario(total, estilo: const TextStyle(fontSize: 26)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _Dado('Fecha em', FormatoData.dia(ciclo.dataFechamento))),
                Expanded(child: _Dado('Vence em', FormatoData.dia(ciclo.dataVencimento))),
                if (fatura?.dataPagamento != null)
                  Expanded(child: _Dado('Paga em', FormatoData.dia(fatura!.dataPagamento!))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo,
            style: tema.textTheme.labelSmall?.copyWith(color: context.coresLastro.textoApoio)),
        Text(valor, style: tema.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
