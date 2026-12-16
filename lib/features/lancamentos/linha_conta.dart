import 'package:flutter/material.dart';

import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/lista_em_card.dart';

/// Linha de "conta" (pendente, conta do mês): ícone, título/subtítulo e, à
/// direita, o valor com a ação (texto em ouro) embaixo. Não usa `ListTile` porque o
/// trailing largo estourava em telas estreitas ou com fonte grande.
class LinhaConta extends StatelessWidget {
  const LinhaConta({
    super.key,
    required this.leading,
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    this.corSubtitulo,
    this.acao,
    this.onAcao,
    this.onTap,
    this.riscado = false,
  });

  final Widget leading;
  final String titulo;
  final String subtitulo;
  final Color? corSubtitulo;
  final Widget valor;
  final String? acao;
  final VoidCallback? onAcao;
  final VoidCallback? onTap;
  final bool riscado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: riscado ? TextDecoration.lineThrough : null,
                      decorationColor: cores.textoApoio,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: corSubtitulo ?? cores.textoApoio,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: valor,
                  ),
                  // Ação ("Pagar", "Confirmar") como texto em ouro, não botão cheio.
                  if (acao != null) LinkOuro(acao!, onPressed: onAcao),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
