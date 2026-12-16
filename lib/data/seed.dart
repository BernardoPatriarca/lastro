import 'package:drift/drift.dart';

import '../domain/enums.dart';
import 'banco.dart';

/// Configurações padrão (chave → valor).
const configuracoesPadrao = <String, String>{
  'tema': 'dark',
  // Crédito seguro vale para a fatura do mês: parcelas futuras só informam.
  'modo_parcelados': 'parcela',
  'descontar_fixos': 'true',
  'comportamento_estouro': 'confirmar',
  'ocultar_valores': 'false',
  'bloqueio_minutos': '2',
  'biometria': 'false',
  'notificacoes': 'false',
  'notificacoes_dias': '1',
};

class _Seed {
  const _Seed(this.nome, this.icone, this.cor, [this.filhas = const []]);
  final String nome;
  final String icone;
  final int cor;
  final List<_Seed> filhas;
}

/// Cores antigas do seed (identidade verde-água, schema ≤ 3) → cores novas da
/// paleta "ouro e grafite". Usado na migração v4: só as categorias que ainda
/// estão com a cor padrão antiga mudam; as que o dono personalizou ficam.
const migracaoCoresCategoriasV4 = <int, int>{
  0xFF0F766E: 0xFFD4AE63, // Moradia
  0xFFF59E0B: 0xFF7FB89A, // Alimentação e filhas
  0xFF3B82F6: 0xFF7C9CC4, // Transporte/Carro e filhas
  0xFFEF4444: 0xFFC98265, // Saúde
  0xFF8B5CF6: 0xFFA795C2, // Lazer
  0xFFEC4899: 0xFFC98BA0, // Assinaturas
  0xFF06B6D4: 0xFF6FB3B8, // Educação
  0xFF14B8A6: 0xFFA3A86B, // Compras
  0xFF64748B: 0xFF8D98A8, // Contas e filhas
  0xFF94A3B8: 0xFF8A8478, // Outros
  0xFF16A34A: 0xFF7FB89A, // Salário
  0xFF22C55E: 0xFFA3A86B, // Extra
  0xFF10B981: 0xFF6FB3B8, // Rendimentos
};

const _gastos = <_Seed>[
  _Seed('Moradia', 'home', 0xFFD4AE63),
  _Seed('Alimentação', 'restaurant', 0xFF7FB89A, [
    _Seed('Mercado', 'cart', 0xFF7FB89A),
    _Seed('Delivery', 'delivery', 0xFF7FB89A),
    _Seed('Restaurante', 'restaurant', 0xFF7FB89A),
  ]),
  _Seed('Transporte/Carro', 'car', 0xFF7C9CC4, [
    _Seed('Combustível', 'fuel', 0xFF7C9CC4),
    _Seed('Manutenção', 'wrench', 0xFF7C9CC4),
    _Seed('Peças', 'wrench', 0xFF7C9CC4),
  ]),
  _Seed('Saúde', 'health', 0xFFC98265),
  _Seed('Lazer', 'leisure', 0xFFA795C2),
  _Seed('Assinaturas', 'subscriptions', 0xFFC98BA0),
  _Seed('Educação', 'school', 0xFF6FB3B8),
  _Seed('Compras', 'shopping', 0xFFA3A86B),
  _Seed('Contas', 'bills', 0xFF8D98A8, [
    _Seed('Luz', 'bolt', 0xFF8D98A8),
    _Seed('Água', 'water', 0xFF8D98A8),
    _Seed('Internet', 'wifi', 0xFF8D98A8),
    _Seed('Celular', 'phone', 0xFF8D98A8),
  ]),
  _Seed('Outros', 'category', 0xFF8A8478),
];

const _ganhos = <_Seed>[
  _Seed('Salário', 'salary', 0xFF7FB89A),
  _Seed('Extra', 'extra', 0xFFA3A86B),
  _Seed('Rendimentos', 'investments', 0xFF6FB3B8),
  _Seed('Outros', 'category', 0xFF8A8478),
];

/// Cria categorias padrão (apenas estrutura, sem dado pessoal) e configurações.
Future<void> semearBanco(AppDatabase db) async {
  await db.batch((b) {
    b.insertAll(
      db.configuracoes,
      [
        for (final e in configuracoesPadrao.entries)
          ConfiguracoesCompanion.insert(chave: e.key, valor: e.value),
      ],
      mode: InsertMode.insertOrIgnore,
    );
  });

  Future<void> inserir(List<_Seed> lista, TipoCategoria tipo) async {
    var ordem = 0;
    for (final pai in lista) {
      final paiId = await db.into(db.categorias).insert(
            CategoriasCompanion.insert(
              nome: pai.nome,
              tipo: tipo,
              icone: Value(pai.icone),
              cor: Value(pai.cor),
              ordem: Value(ordem++),
            ),
          );
      var ordemFilha = 0;
      for (final f in pai.filhas) {
        await db.into(db.categorias).insert(
              CategoriasCompanion.insert(
                nome: f.nome,
                tipo: tipo,
                icone: Value(f.icone),
                cor: Value(f.cor),
                categoriaPaiId: Value(paiId),
                ordem: Value(ordemFilha++),
              ),
            );
      }
    }
  }

  await inserir(_gastos, TipoCategoria.gasto);
  await inserir(_ganhos, TipoCategoria.ganho);
}
