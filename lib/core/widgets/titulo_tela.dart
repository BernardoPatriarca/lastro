import 'package:flutter/material.dart';

import '../theme/cores_lastro.dart';
import '../theme/tema.dart';

/// Título das abas principais: Fraunces 600 grande, à esquerda, com um
/// subtítulo opcional em cima (ex.: a data por extenso no Início).
///
/// Use como `title:` de um [AppBar] criado por [TituloTela.appBar], que já
/// ajusta a altura da barra quando há subtítulo.
class TituloTela extends StatelessWidget {
  const TituloTela(this.titulo, {super.key, this.subtitulo});

  final String titulo;
  final String? subtitulo;

  /// AppBar padrão das abas principais.
  static AppBar appBar(
    String titulo, {
    String? subtitulo,
    List<Widget>? actions,
  }) =>
      AppBar(
        toolbarHeight: subtitulo == null ? 68 : 80,
        title: TituloTela(titulo, subtitulo: subtitulo),
        actions: [...?actions, const SizedBox(width: 12)],
      );

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subtitulo != null)
          Text(
            subtitulo!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: TemaLastro.fonte,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.coresLastro.textoApoio,
            ),
          ),
        Text(
          titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TemaLastro.estiloTitulo(esquema.onSurface, tamanho: 28),
        ),
      ],
    );
  }
}

/// Ação da barra de título: botão quadrado de 40 px com fundo de card.
class AcaoTitulo extends StatelessWidget {
  const AcaoTitulo({
    super.key,
    required this.icone,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icone;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Número pequeno no canto (ex.: filtros ativos); nulo ou 0 esconde.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    Widget icon = Icon(icone, size: 21);
    if (badge != null && badge! > 0) {
      icon = Badge(label: Text('$badge'), child: icon);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
        style: IconButton.styleFrom(
          fixedSize: const Size(40, 40),
          minimumSize: const Size(40, 40),
          padding: EdgeInsets.zero,
          backgroundColor: tema.colorScheme.surfaceContainerLow,
          foregroundColor: tema.colorScheme.onSurface,
          side: claro ? BorderSide(color: tema.colorScheme.outlineVariant) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
