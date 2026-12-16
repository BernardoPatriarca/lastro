import 'package:flutter/material.dart';

import '../theme/cores_lastro.dart';

/// Tom de um [ChipStatus].
enum TomStatus { positivo, negativo, alerta, ouro, neutro }

/// Chip de status (pago, pendente, atrasado, no ritmo, atrasada…): fundo
/// suave e texto na cor do tom, raio 8. O texto sempre diz o status (a cor
/// nunca é a única informação).
class ChipStatus extends StatelessWidget {
  const ChipStatus(this.texto, {super.key, this.tom = TomStatus.neutro, this.icone});

  final String texto;
  final TomStatus tom;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final cores = context.coresLastro;
    final (fundo, frente) = switch (tom) {
      TomStatus.positivo => (cores.positivoSuave, cores.positivo),
      TomStatus.negativo => (cores.negativoSuave, cores.negativo),
      TomStatus.alerta => (cores.alertaSuave, cores.alerta),
      TomStatus.ouro => (cores.ouroSuave, cores.ouro),
      TomStatus.neutro => (cores.superficieElevada, cores.textoApoio),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 13, color: frente),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: frente,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
