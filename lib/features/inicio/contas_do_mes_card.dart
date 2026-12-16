import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/data.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/chip_status.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../data/servicos/servico_cartao.dart';
import '../../data/servicos/servicos.dart';
import '../../domain/datas.dart';
import '../../domain/resumo_mes.dart';
import '../cartoes/pagar_fatura.dart';
import '../categorias/seletor_categoria.dart';
import '../lancamentos/lancamento_acoes.dart';
import '../lancamentos/linha_conta.dart';
import '../lancamentos/pendentes_secao.dart';

/// "Contas do mês": faturas e contas fixas que vencem no mês — pago × falta
/// pagar, com atalho para pagar.
class ContasDoMesCard extends ConsumerWidget {
  const ContasDoMesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contas = ref.watch(contasDoMesProvider);
    final resumo = resumirContasDoMes(contas);
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final pagas = contas.where((c) => c.paga).length;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CabecalhoCard(
            'Contas do mês',
            direita: contas.isEmpty
                ? null
                : ChipStatus(
                    '$pagas de ${contas.length} ${contas.length == 1 ? 'paga' : 'pagas'}',
                    tom: pagas == contas.length ? TomStatus.positivo : TomStatus.neutro,
                  ),
          ),
          if (contas.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                'Nenhuma conta ou fatura vence neste mês.',
                style: tema.textTheme.bodyMedium?.copyWith(color: cores.textoApoio),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                children: [
                  Expanded(child: _Total('Pago', resumo.pago, cores.positivo)),
                  Expanded(child: _Total('Falta pagar', resumo.falta, null)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: resumo.percentualPago,
                  minHeight: 6,
                  color: cores.positivo,
                  backgroundColor: cores.borda,
                ),
              ),
            ),
            ...comDivisores([for (final c in contas) _Linha(conta: c)]),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final int valor;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo,
            style: tema.textTheme.bodySmall?.copyWith(color: context.coresLastro.textoApoio)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: ValorMonetario(valor,
              corMoeda: cor, estilo: TextStyle(fontSize: 17, color: cor)),
        ),
      ],
    );
  }
}

class _Linha extends ConsumerWidget {
  const _Linha({required this.conta});
  final ContaDoMes conta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cores = context.coresLastro;
    final atrasada = !conta.paga && conta.vencimento.isBefore(soData(DateTime.now()));
    final cor = conta.paga
        ? cores.positivo
        : atrasada
            ? cores.negativo
            : cores.textoApoio;

    return LinhaConta(
      leading: IconeCategoria(
        icone: conta.paga
            ? Icons.check_rounded
            : conta.ehFatura
                ? Icons.credit_card_outlined
                : Icons.receipt_long_outlined,
        cor: cor,
      ),
      titulo: conta.descricao,
      riscado: conta.paga,
      subtitulo: conta.paga
          ? 'Paga · venc. ${FormatoData.dia(conta.vencimento)}'
          : atrasada
              ? 'Atrasada · venceu ${FormatoData.dia(conta.vencimento)}'
              : 'Vence ${FormatoData.dia(conta.vencimento)}',
      corSubtitulo: atrasada ? cores.negativo : null,
      valor: ValorMonetario(conta.valor, estilo: const TextStyle(fontSize: 14)),
      acao: !conta.paga && conta.podePagar ? 'Pagar' : null,
      onAcao: () => _pagar(context, ref),
    );
  }

  Future<void> _pagar(BuildContext context, WidgetRef ref) async {
    final id = conta.referenciaId;
    if (id == null) return;
    final dao = ref.read(bancoProvider);
    if (conta.ehFatura) {
      final fatura = await dao.cartoesDao.faturaPorId(id);
      if (fatura == null) return;
      final cartao = await dao.cartoesDao.obter(fatura.cartaoId);
      if (cartao == null || !context.mounted) return;
      await pagarFaturaDialog(context, ref, cartao, fatura, conta.valor);
      return;
    }
    final o = await dao.compromissosDao.ocorrencia(id);
    if (o == null) return;
    final c = await dao.compromissosDao.compromisso(o.compromissoId);
    if (c == null || !context.mounted) return;
    int? contaId = c.contaId;
    int? valor;
    if (contaId == null) {
      final r = await dialogoConfirmacao(
        context,
        ref,
        titulo: 'Pagar ${c.descricao}',
        rotulo: 'Pagar',
        valorInicial: o.valor,
      );
      if (r == null) return;
      contaId = r.contaId;
      valor = r.valor;
    }
    try {
      await ref
          .read(servicoCompromissoProvider)
          .pagarOcorrencia(o, contaId: contaId, valor: valor);
      if (context.mounted) mostrarAviso(context, 'Pagamento registrado');
    } on OperacaoInvalida catch (e) {
      if (context.mounted) mostrarAviso(context, e.mensagem);
    }
  }
}
