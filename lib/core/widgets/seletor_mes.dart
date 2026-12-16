import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/competencia.dart';
import '../formatadores/data.dart';
import '../theme/cores_lastro.dart';

/// Mês em foco (compartilhado entre Início e Lançamentos).
class MesSelecionado extends Notifier<Competencia> {
  @override
  Competencia build() => Competencia.deData(DateTime.now());

  void definir(Competencia c) => state = c;
  void anterior() => state = state.somarMeses(-1);
  void proximo() => state = state.somarMeses(1);
  void hoje() => state = Competencia.deData(DateTime.now());
}

final mesSelecionadoProvider =
    NotifierProvider<MesSelecionado, Competencia>(MesSelecionado.new);

/// `‹  Março de 2026  ›` numa barra arredondada (raio 14) no fundo de card.
/// Toque no nome para voltar ao mês atual.
class SeletorMes extends ConsumerWidget {
  const SeletorMes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesSelecionadoProvider);
    final ctl = ref.read(mesSelecionadoProvider.notifier);
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: claro ? Border.all(color: tema.colorScheme.outlineVariant) : null,
        ),
        child: Row(
          children: [
            _Seta(
              tooltip: 'Mês anterior',
              icone: Icons.chevron_left_rounded,
              onPressed: ctl.anterior,
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: ctl.hoje,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      FormatoData.mesAno(mes.primeiroDia),
                      key: ValueKey(mes),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                ),
              ),
            ),
            _Seta(
              tooltip: 'Próximo mês',
              icone: Icons.chevron_right_rounded,
              onPressed: ctl.proximo,
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão de seta de 32 px do seletor de mês.
class _Seta extends StatelessWidget {
  const _Seta({required this.tooltip, required this.icone, required this.onPressed});
  final String tooltip;
  final IconData icone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icone, size: 22),
      color: context.coresLastro.textoApoio,
      style: IconButton.styleFrom(
        minimumSize: const Size(32, 32),
        fixedSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
