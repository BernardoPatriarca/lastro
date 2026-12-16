import 'package:flutter/material.dart';

import '../theme/cores_lastro.dart';

/// Estado vazio amigável, usado por toda tela sem dados: ícone de traço num
/// círculo neutro, título curto, texto de apoio e, se houver, uma ação.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.acao,
    this.onAcao,
  });

  final IconData icone;
  final String titulo;
  final String? mensagem;

  /// Botão opcional (ex.: "Cadastrar cartão").
  final String? acao;
  final VoidCallback? onAcao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: cores.superficieElevada,
                  shape: BoxShape.circle,
                  border: Border.all(color: cores.borda),
                ),
                child: Icon(icone, size: 30, color: cores.textoApoio),
              ),
              const SizedBox(height: 20),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (mensagem != null) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    mensagem!,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: cores.textoApoio,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              if (acao != null) ...[
                const SizedBox(height: 22),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    backgroundColor: tema.colorScheme.primaryContainer,
                    foregroundColor: tema.colorScheme.onPrimaryContainer,
                  ),
                  onPressed: onAcao,
                  child: Text(acao!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
