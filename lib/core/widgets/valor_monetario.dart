import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../formatadores/moeda.dart';
import '../theme/cores_lastro.dart';

/// Exibe um valor em R$: sinal, "R$" menor e em cor de apoio, número em
/// Inter 700 com algarismos tabulares (colunas alinhadas). Ex.: `− R$ 1.050,00`.
///
/// Respeita a configuração "ocultar valores" (`R$ •••`) sozinho.
///
/// Cores (identidade "ouro e grafite"): com [colorirPorSinal], positivo fica
/// verde com "+" (se [mostrarMais]) e negativo fica na cor normal com "−":
/// **gasto não é vermelho**. Coral só quando o contexto pede ([negativoEmCoral]:
/// estourou, saldo abaixo de zero). O sinal impresso garante que a cor nunca é
/// a única informação.
class ValorMonetario extends ConsumerWidget {
  const ValorMonetario(
    this.centavos, {
    super.key,
    this.estilo,
    this.colorirPorSinal = false,
    this.mostrarMais = false,
    this.negativoEmCoral = false,
    this.corMoeda,
    this.textAlign,
  });

  final int centavos;
  final TextStyle? estilo;
  final bool colorirPorSinal;
  final bool mostrarMais;

  /// Negativo em coral (só com [colorirPorSinal]): estouro, saldo negativo.
  final bool negativoEmCoral;

  /// Cor do "R$" quando o valor não está colorido. Padrão: `textoApoio`.
  /// Útil sobre o card grafite, que é escuro nos dois temas.
  final Color? corMoeda;
  final TextAlign? textAlign;

  /// Estilo com números tabulares, para usar também fora deste widget.
  static TextStyle tabular(TextStyle? base) => (base ?? const TextStyle())
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Tamanho do "R$" em relação ao número: ≈55% nos valores de destaque
  /// (como nos mockups); nas linhas de lista ele quase não encolhe, para não
  /// ficar ilegível.
  static double proporcaoMoeda(double tamanho) =>
      tamanho >= 24 ? 0.55 : (tamanho >= 18 ? 0.7 : 0.85);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocultar = ref.watch(ajustesProvider.select((a) => a.ocultarValores));
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    final base = tabular(estilo ?? tema.textTheme.bodyLarge)
        .copyWith(fontWeight: FontWeight.w700);
    final tamanho = base.fontSize ?? 16;

    Color? corValor;
    if (colorirPorSinal && !ocultar && centavos != 0) {
      if (centavos > 0) {
        corValor = cores.positivo;
      } else if (negativoEmCoral) {
        corValor = cores.negativo;
      }
    }
    final estiloNumero = corValor == null ? base : base.copyWith(color: corValor);
    // "R$" em cor de apoio nos valores maiores; nas linhas pequenas, na
    // mesma cor do número (mais legível).
    final destaque = tamanho >= 18;
    final estiloMoeda = estiloNumero.copyWith(
      fontSize: tamanho * proporcaoMoeda(tamanho),
      fontWeight: FontWeight.w600,
      color: corValor ?? corMoeda ?? (destaque ? cores.textoApoio : estiloNumero.color),
    );

    final sinal = ocultar
        ? ''
        : centavos < 0
            ? '− '
            : (mostrarMais && centavos > 0 ? '+ ' : '');
    final numero = ocultar
        ? '•••'
        : Moeda.formatar(centavos.abs()).replaceFirst('R\$ ', '');

    return Text.rich(
      TextSpan(
        children: [
          if (sinal.isNotEmpty) TextSpan(text: sinal, style: estiloNumero),
          TextSpan(text: 'R\$ ', style: estiloMoeda),
          TextSpan(text: numero, style: estiloNumero),
        ],
      ),
      style: estiloNumero,
      textAlign: textAlign,
    );
  }
}
