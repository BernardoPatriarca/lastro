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
