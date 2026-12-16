import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/enums.dart';
import 'conversores.dart';
import 'daos/cartoes_dao.dart';
import 'daos/categorias_dao.dart';
import 'daos/compromissos_dao.dart';
import 'daos/configuracoes_dao.dart';
import 'daos/contas_dao.dart';
import 'daos/investimentos_dao.dart';
import 'daos/lancamentos_dao.dart';
import 'daos/mapeamentos_dao.dart';
import 'seed.dart';
import 'tabelas.dart';

part 'banco.g.dart';

@DriftDatabase(
  tables: [
    Contas,
    Cartoes,
    Faturas,
    Categorias,
    Lancamentos,
    ComprasParceladas,
    Compromissos,
    OcorrenciasCompromisso,
    ReceitasRecorrentes,
    Investimentos,
    MovimentosInvestimento,
    Metas,
    Orcamentos,
    RegrasCategorizacao,
    Configuracoes,
    MapeamentosCsv,
  ],
  daos: [
    ContasDao,
    CartoesDao,
    CategoriasDao,
    LancamentosDao,
    CompromissosDao,
    InvestimentosDao,
    ConfiguracoesDao,
    MapeamentosDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'lastro'));

  /// Banco em memória / arquivo temporário para testes.
  AppDatabase.forTesting(super.e);

  /// Versão do schema. Ao mudar tabelas: incremente e trate em [onUpgrade].
  static const versaoSchema = 4;

  @override
  int get schemaVersion => versaoSchema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await semearBanco(this);
        },
        onUpgrade: (m, de, para) async {
          // Migrations versionadas: um bloco por versão, em ordem.
          if (de < 2) {
            // v2: o crédito seguro passou a valer, por padrão, para a fatura do
            // mês (modo "parcela"). Quem ainda estava no padrão antigo ("rigido",
            // que contava todas as parcelas futuras de uma vez) é migrado.
            await customStatement(
              "UPDATE configuracoes SET valor = 'parcela' "
              "WHERE chave = 'modo_parcelados' AND valor = 'rigido'",
            );
          }
          if (de < 3) {
            // v3: gasto fixo no crédito (cartão do compromisso).
            final colunas = await customSelect('PRAGMA table_info(compromissos)').get();
            if (!colunas.any((c) => c.read<String>('name') == 'cartao_id')) {
              await m.addColumn(compromissos, compromissos.cartaoId);
            }
          }
          if (de < 4) {
            // v4: nova identidade "ouro e grafite". Categorias que ainda estão
            // com a cor padrão antiga do seed ganham a cor nova; as que o dono
            // mudou continuam como estão. Cartões mantêm a cor que têm.
            for (final MapEntry(key: antiga, value: nova)
                in migracaoCoresCategoriasV4.entries) {
              await customStatement(
                'UPDATE categorias SET cor = ? WHERE cor = ?',
                [nova, antiga],
              );
            }
          }
        },
        beforeOpen: (detalhes) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
