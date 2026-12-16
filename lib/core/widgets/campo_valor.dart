import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../formatadores/moeda.dart';

/// Formata a digitação como centavos: digitar `1234` mostra `12,34`.
class FormatadorCentavos extends TextInputFormatter {
  const FormatadorCentavos({this.maxDigitos = 11});
  final int maxDigitos;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue antigo, TextEditingValue novo) {
    var digitos = novo.text.replaceAll(RegExp(r'\D'), '');
    if (digitos.length > maxDigitos) digitos = digitos.substring(0, maxDigitos);
    final centavos = int.tryParse(digitos) ?? 0;
    final texto = digitos.isEmpty ? '' : _formatar(centavos);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }

  static String _formatar(int centavos) =>
      Moeda.formatar(centavos).replaceFirst('R\$ ', '');
}

/// Controlador que expõe o valor digitado em centavos.
class ControladorValor extends TextEditingController {
  ControladorValor({int centavos = 0})
      : super(text: centavos == 0 ? '' : _inicial(centavos));

  static String _inicial(int c) => Moeda.formatar(c).replaceFirst('R\$ ', '');

  int get centavos => Moeda.interpretar(text) ?? 0;

  set centavos(int v) => text = v == 0 ? '' : _inicial(v);
}

/// Campo de valor em R$, com teclado numérico e entrada em centavos.
class CampoValor extends StatelessWidget {
  const CampoValor({
    super.key,
    required this.controller,
    this.rotulo = 'Valor',
    this.autofocus = false,
    this.grande = false,
    this.validator,
    this.onChanged,
    this.cor,
  });

  final ControladorValor controller;
  final String rotulo;
  final bool autofocus;
  final bool grande;
  final String? Function(String?)? validator;
  final ValueChanged<int>? onChanged;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = grande
        // Valor de destaque do lançamento rápido: 46/700, com "R$" menor.
        ? TextStyle(
            fontSize: 46,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
            color: cor ?? tema.colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
        : tema.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          );
    if (grande) return _grande(context, estilo!);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: const [FormatadorCentavos()],
      style: estilo,
      validator: validator,
      onChanged: onChanged == null ? null : (_) => onChanged!(controller.centavos),
      decoration: InputDecoration(
        labelText: rotulo,
        hintText: '0,00',
        prefixText: 'R\$ ',
        prefixStyle: estilo?.copyWith(color: cor ?? tema.colorScheme.onSurfaceVariant),
        filled: true,
      ),
    );
  }

  /// Versão de destaque: "R$" pequeno colado ao valor e o conjunto centralizado.
  /// O campo ocupa só a largura do texto digitado (medida a cada tecla), para
  /// que o "R$" acompanhe o número em vez de ficar preso na margem.
  Widget _grande(BuildContext context, TextStyle estilo) {
    final tema = Theme.of(context);
    final estiloMoeda = estilo.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: tema.colorScheme.onSurfaceVariant,
    );
    final escala = MediaQuery.textScalerOf(context);
    // O validador fica num FormField em volta: assim a mensagem de erro
    // aparece centralizada embaixo, e não espremida na largura do campo.
    return FormField<String>(
      validator: validator == null ? null : (_) => validator!(controller.text),
      builder: (estado) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _linhaGrande(context, estilo, estiloMoeda, escala, estado),
          if (estado.hasError)
            Text(
              estado.errorText!,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.error),
            ),
        ],
      ),
    );
  }

  Widget _linhaGrande(
    BuildContext context,
    TextStyle estilo,
    TextStyle estiloMoeda,
    TextScaler escala,
    FormFieldState<String> estado,
  ) {
    final tema = Theme.of(context);
    return LayoutBuilder(
      builder: (context, limites) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final texto = controller.text.isEmpty ? '0,00' : controller.text;
          final medida = TextPainter(
            text: TextSpan(text: texto, style: estilo),
            textDirection: TextDirection.ltr,
            textScaler: escala,
            maxLines: 1,
          )..layout();
          final moeda = TextPainter(
            text: TextSpan(text: 'R\$ ', style: estiloMoeda),
            textDirection: TextDirection.ltr,
            textScaler: escala,
            maxLines: 1,
          )..layout();
          // Folga para o cursor; nunca passa da largura disponível.
          final largura = (medida.width + 24)
              .clamp(0.0, (limites.maxWidth - moeda.width).clamp(40.0, double.infinity))
              .toDouble();
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('R\$ ', style: estiloMoeda),
              SizedBox(
                width: largura,
                child: TextFormField(
                  controller: controller,
                  autofocus: autofocus,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [FormatadorCentavos()],
                  style: estilo,
                  onChanged: (_) {
                    if (estado.hasError) estado.validate();
                    onChanged?.call(controller.centavos);
                  },
                  decoration: InputDecoration(
                    hintText: '0,00',
                    hintStyle: estilo.copyWith(
                      color: tema.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    ),
                    isDense: true,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
