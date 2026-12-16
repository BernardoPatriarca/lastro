import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/cores_lastro.dart';
import '../../core/widgets/lista_em_card.dart';
import '../../core/widgets/titulo_tela.dart';
import '../categorias/seletor_categoria.dart';

/// Menu "Mais": atalhos para as áreas secundárias do app, em grupos.
class MaisPage extends StatelessWidget {
  const MaisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TituloTela.appBar('Mais'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          _Grupo('Dinheiro', [
            _Item(
              icone: Icons.account_balance_wallet_outlined,
              titulo: 'Contas',
              subtitulo: 'Saldos, ajuste de saldo e transferências',
              onTap: () => context.push(Rotas.contas),
            ),
            _Item(
              icone: Icons.event_repeat_outlined,
              titulo: 'Compromissos',
              subtitulo: 'Gastos fixos, parcelados e receitas recorrentes',
              onTap: () => context.push(Rotas.compromissos),
            ),
            _Item(
              icone: Icons.donut_large_outlined,
              titulo: 'Orçamento',
              subtitulo: 'Limite mensal por categoria, com alertas de estouro',
              onTap: () => context.push(Rotas.orcamento),
            ),
            _Item(
              icone: Icons.bar_chart_rounded,
              titulo: 'Relatórios',
              subtitulo: 'Evolução, comparativos, médias e fixos × variáveis',
              onTap: () => context.push(Rotas.relatorios),
            ),
          ]),
          _Grupo('Dados', [
            _Item(
              icone: Icons.upload_file_outlined,
              titulo: 'Importar extrato',
              subtitulo: 'OFX ou CSV do banco, com revisão antes de lançar',
              onTap: () => context.push(Rotas.importar),
            ),
            _Item(
              icone: Icons.category_outlined,
              titulo: 'Categorias',
              subtitulo: 'Categorias, subcategorias e regras de categorização',
              onTap: () => context.push(Rotas.categorias),
            ),
          ]),
          _Grupo('App', [
            _Item(
              icone: Icons.settings_outlined,
              titulo: 'Configurações',
              subtitulo: 'Crédito seguro, tema, segurança e privacidade',
              onTap: () => context.push(Rotas.configuracoes),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Rótulo pequeno em caixa alta e os itens num card, com divisores.
class _Grupo extends StatelessWidget {
  const _Grupo(this.titulo, this.itens);
  final String titulo;
  final List<Widget> itens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(
              titulo.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: context.coresLastro.textoApoio,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
            ),
          ),
          Card(child: Column(children: comDivisores(itens))),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.coresLastro;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            IconeCategoria(icone: icone, cor: cores.ouro),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: tema.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 1),
                  Text(subtitulo,
                      style: tema.textTheme.bodySmall?.copyWith(color: cores.textoApoio)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cores.textoFraco),
          ],
        ),
      ),
    );
  }
}
