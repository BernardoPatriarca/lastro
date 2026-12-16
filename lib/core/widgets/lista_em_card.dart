import 'package:flutter/material.dart';

/// Intercala um divisor de 1 px entre os itens de uma lista dentro do mesmo
/// card. [recuo] alinha o divisor com o texto (depois do ícone de 40 px).
List<Widget> comDivisores(Iterable<Widget> itens, {double recuo = 68, double fim = 16}) {
  final lista = itens.toList();
  return [
    for (var i = 0; i < lista.length; i++) ...[
      if (i > 0) Divider(height: 1, indent: recuo, endIndent: fim),
      lista[i],
    ],
  ];
}

/// Cabeçalho de card: título 15/600 à esquerda e, à direita, um chip ou link.
class CabecalhoCard extends StatelessWidget {
  const CabecalhoCard(this.titulo, {super.key, this.direita, this.padding});

  final String titulo;
  final Widget? direita;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.titleSmall?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (direita != null) ...[const SizedBox(width: 8), direita!],
        ],
      ),
    );
  }
}

/// Link de texto em `primary` (ouro) para cabeçalhos e ações de linha
/// ("Orçamento", "Ver todos", "Pagar", "Confirmar").
class LinkOuro extends StatelessWidget {
  const LinkOuro(this.texto, {super.key, required this.onPressed});
  final String texto;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      child: Text(texto),
    );
  }
}
