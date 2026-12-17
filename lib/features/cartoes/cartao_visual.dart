import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatadores/data.dart';
import '../../core/formatadores/moeda.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/valor_monetario.dart';
import '../../data/derivados.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';

/// Cartão "de verdade": chapado na cor do cartão (sem degradê), com um círculo
/// grande e sutil no canto, chip dourado, fatura atual em destaque e, no
/// rodapé, datas de fechamento/vencimento e o disponível.
class CartaoVisual extends ConsumerWidget {
  const CartaoVisual({super.key, required this.resumo, this.onTap});

  final ResumoCartao resumo;
  final VoidCallback? onTap;

  // As cores de cartão (sóbrias ou vivas) são escuras o bastante para texto
  // claro: texto em marfim e apoio em marfim translúcido, que funciona sobre
  // qualquer uma delas (um cinza fixo sumiria nas cores vivas).
  static const _texto = PaletaLastro.marfim;
  static final _apoio = PaletaLastro.marfim.withValues(alpha: 0.72);
  // Disponível negativo: coral bem claro, legível até no cartão vermelho
  // (o valor também traz o "−").
  static const _negativo = Color(0xFFFFC4BA);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final ciclo = resumo.ciclo;
    final status = switch (resumo.faturaAtual?.status) {
      StatusFatura.fechada => 'fechada',
      StatusFatura.paga => 'paga',
      _ => 'aberta',
    };
    final pequeno = tema.textTheme.bodySmall!.copyWith(color: _apoio, fontSize: 12.5);
    final destaque = pequeno.copyWith(color: _texto, fontWeight: FontWeight.w600);

    return Opacity(
      opacity: resumo.cartao.ativo ? 1 : 0.6,
      child: Material(
        color: Color(resumo.cartao.cor),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Círculo decorativo, bem sutil, no canto inferior direito.
              Positioned(
                right: -70,
                bottom: -120,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PaletaLastro.ouro.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            resumo.cartao.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: _texto,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (!resumo.cartao.ativo)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Text('inativo', style: pequeno),
                          ),
                        const _ChipDourado(),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Fatura de ${FormatoData.mes(ciclo.competencia.primeiroDia)} · $status',
                      style: pequeno,
                    ),
                    const SizedBox(height: 2),
                    ValorMonetario(
                      resumo.totalFaturaAtual,
                      estilo: const TextStyle(
                        color: _texto,
                        fontSize: 28,
                        letterSpacing: -0.5,
                      ),
                      corMoeda: _apoio,
                    ),
                    Text(
                      'Usado ${Moeda.formatar(resumo.usado, ocultar: ocultar)} de '
                      '${Moeda.formatar(resumo.cartao.limite, ocultar: ocultar)}',
                      style: pequeno.copyWith(fontSize: 11.5),
                    ),
                    const SizedBox(height: 22),
                    // Fecha/vence à esquerda, disponível à direita; quebra em
                    // duas linhas se não couber (telas estreitas, fonte grande).
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text.rich(TextSpan(style: pequeno, children: [
                          const TextSpan(text: 'Fecha '),
                          TextSpan(text: FormatoData.diaMes(ciclo.dataFechamento), style: destaque),
                          const TextSpan(text: ' · vence '),
                          TextSpan(text: FormatoData.diaMes(ciclo.dataVencimento), style: destaque),
                        ])),
                        Text.rich(TextSpan(style: pequeno, children: [
                          const TextSpan(text: 'Disponível '),
                          TextSpan(
                            text: Moeda.formatar(resumo.disponivel, ocultar: ocultar),
                            style: destaque.copyWith(
                              color: resumo.disponivel < 0 ? _negativo : _texto,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ])),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip retangular dourado (com a faixa inferior um pouco mais escura).
class _ChipDourado extends StatelessWidget {
  const _ChipDourado();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.64, 0.64],
          colors: [PaletaLastro.ouro, Color(0xFFC2953F)],
        ),
      ),
    );
  }
}
