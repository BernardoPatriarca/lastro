import 'package:drift/drift.dart';

import '../domain/competencia.dart';
import '../domain/datas.dart';
import '../domain/enums.dart';
import 'banco.dart';
import 'servicos/servico_cartao.dart';
import 'servicos/servico_compromisso.dart';
import 'servicos/servico_investimento.dart';
import 'servicos/servico_orcamento.dart';
import 'servicos/servico_lancamentos.dart';

/// Dados de **homologação**, 100% inventados, para testar o app e tirar as
/// capturas de tela. Só aparecem em Configurações no modo debug (o APK de
/// release não tem o botão), então nunca chegam ao app de uso real.
///
/// Representam uma pessoa fictícia com a vida financeira em dia: salário fixo,
/// alguns freelas, gastos variados no Pix/débito, um cartão com compras
/// parceladas, contas fixas (aluguel, internet, plano de saúde, curso), uma
/// assinatura no crédito, investimentos e metas. Nenhum valor, nome ou
/// instituição vem de extratos reais. Apague depois com [apagarTodosOsDados].
Future<void> popularDadosFicticios(AppDatabase db, {DateTime? hoje}) async {
  final agora = soData(hoje ?? DateTime.now());
  final mesAtual = Competencia.deData(agora);
  final inicio = mesAtual.somarMeses(-5);
  final lanc = ServicoLancamentos(db);
  final cartaoServ = ServicoCartao(db);
  final compServ = ServicoCompromisso(db);

  final categorias = {
    for (final c in await db.categoriasDao.todas()) c.nome: c.id,
  };
  int? cat(String nome) => categorias[nome];

  /// Data no dia [d] do mês que fica [mesesAtras] meses antes do atual.
  DateTime noMes(int mesesAtras, int d) {
    final c = mesAtual.somarMeses(-mesesAtras);
    return DateTime(c.ano, c.mes, d);
  }

  // ---------------------------------------------------------------- contas
  final corrente = await db.contasDao.inserir(
    ContasCompanion.insert(
      nome: 'Banco Aurora (demo)',
      tipo: TipoConta.corrente,
      dataSaldoInicial: inicio.primeiroDia,
      saldoInicial: const Value(50000),
    ),
  );
  final poupanca = await db.contasDao.inserir(
    ContasCompanion.insert(
      nome: 'Poupança Aurora (demo)',
      tipo: TipoConta.poupanca,
      dataSaldoInicial: inicio.primeiroDia,
      saldoInicial: const Value(640000),
      considerarNoCreditoSeguro: const Value(false),
    ),
  );

  // ---------------------------------------------------------------- cartão
  final cartaoId = await db.cartoesDao.inserir(
    CartoesCompanion.insert(
      nome: 'Cartão Aurora',
      diaFechamento: 3,
      diaVencimento: 10,
      limite: const Value(850000),
      contaPagamentoId: Value(corrente),
      cor: const Value(0xFF5C4A22), // ouro escuro (paleta de cartões)
    ),
  );
  final cartao = (await db.cartoesDao.obter(cartaoId))!;

  // ------------------------------------------------------- ganhos e gastos
  Future<void> ganho(int mesesAtras, int dia, int valor, String categoria,
      String descricao) async {
    final data = noMes(mesesAtras, dia);
    if (data.isAfter(agora)) return;
    await lanc.registrar(
      tipo: TipoLancamento.ganho,
      valor: valor,
      data: data,
      descricao: descricao,
      categoriaId: cat(categoria),
      contaId: corrente,
    );
  }

  Future<void> gasto(
    int mesesAtras,
    int dia,
    int valor,
    String categoria,
    String descricao, {
    FormaPagamento forma = FormaPagamento.pix,
  }) async {
    final data = noMes(mesesAtras, dia);
    if (data.isAfter(agora)) return;
    await lanc.registrar(
      tipo: TipoLancamento.gasto,
      valor: valor,
      data: data,
      descricao: descricao,
      categoriaId: cat(categoria),
      forma: forma,
      contaId: corrente,
    );
  }

  const debito = FormaPagamento.debito;
  const dinheiro = FormaPagamento.dinheiro;

  for (var m = 5; m >= 0; m--) {
    // Ganhos: salário todo dia 5 e um freela de vez em quando.
    await ganho(m, 5, 520000, 'Salário', 'Salário');
    if (m == 4) await ganho(m, 12, 60000, 'Extra', 'Freela: landing page');
    if (m == 2) await ganho(m, 17, 95000, 'Extra', 'Freela: site de cardápio');
    if (m == 0) await ganho(m, 2, 42000, 'Extra', 'Freela: ajuste em planilha');
    if (m == 1) await ganho(m, 26, 3870, 'Rendimentos', 'Cashback do mês');

    // Variam um pouco de mês para mês (m entra no valor) para os gráficos
    // e o comparativo com o mês anterior terem o que mostrar.
    await gasto(m, 1, 41280 + m * 1530, 'Mercado', 'Supermercado do mês');
    await gasto(m, 4, 1850, 'Alimentação', 'Padaria', forma: dinheiro);
    await gasto(m, 6, 23440 - m * 900, 'Combustível', 'Posto de combustível');
    await gasto(m, 9, 13760 + m * 420, 'Mercado', 'Feira da semana');
    await gasto(m, 11, 6890, 'Delivery', 'Delivery de japonês');
    await gasto(m, 13, 3450, 'Transporte/Carro', 'Corrida por app');
    await gasto(m, 15, 8920 + m * 300, 'Restaurante', 'Almoço com a família');
    await gasto(m, 18, 4780, 'Saúde', 'Farmácia', forma: debito);
    await gasto(m, 20, 6000, 'Lazer', 'Cinema e pipoca', forma: debito);
    await gasto(m, 23, 2990, 'Delivery', 'Lanche de sábado');
    await gasto(m, 24, 7900, 'Lazer', 'Bar com amigos');
    await gasto(m, 27, 15900, 'Celular', 'Plano do celular', forma: debito);
    await gasto(m, 28, 11240, 'Luz', 'Conta de luz', forma: debito);
  }
  // Gastos pontuais, para os "maiores gastos" não serem sempre os mesmos.
  await gasto(2, 21, 46000, 'Manutenção', 'Revisão do carro', forma: debito);
  await gasto(1, 14, 18500, 'Saúde', 'Consulta no dentista');
  await gasto(0, 3, 12990, 'Educação', 'Livro técnico');

  // Transferência para a poupança no mês passado.
  final mesPassado = mesAtual.somarMeses(-1);
  await lanc.registrar(
    tipo: TipoLancamento.transferencia,
    valor: 80000,
    data: DateTime(mesPassado.ano, mesPassado.mes, 7),
    descricao: 'Guardar para o IPVA',
    contaId: corrente,
    contaDestinoId: poupanca,
  );

  // ------------------------------------------------- compras no crédito
  // Algumas parceladas, para gerar faturas futuras e "comprometido".
  Future<void> credito(int mesesAtras, int dia, int valor, int parcelas,
      String descricao, String categoria) async {
    final data = noMes(mesesAtras, dia);
    if (data.isAfter(agora)) return;
    await cartaoServ.registrarCompra(
      cartao: cartao,
      valorTotal: valor,
      parcelas: parcelas,
      data: data,
      descricao: descricao,
      categoriaId: cat(categoria),
    );
  }

  await credito(5, 10, 34900, 1, 'Óculos de sol', 'Compras');
  await credito(4, 18, 59700, 3, 'Curso online de fotografia', 'Educação');
  await credito(3, 8, 21990, 1, 'Jaqueta de inverno', 'Compras');
  await credito(3, 22, 329000, 10, 'Geladeira frost free', 'Moradia');
  await credito(2, 12, 44970, 3, 'Fone de ouvido sem fio', 'Compras');
  await credito(2, 25, 8950, 1, 'Presente de aniversário', 'Compras');
  await credito(1, 6, 15600, 1, 'Jantar de comemoração', 'Restaurante');
  await credito(1, 16, 64800, 4, 'Passagens para o feriado', 'Lazer');
  await credito(0, 1, 9890, 1, 'Ração e petiscos do pet', 'Compras');
  await credito(0, 2, 23700, 2, 'Tênis de corrida', 'Compras');

  // Faturas já vencidas ficam pagas; a atual e as futuras seguem abertas.
  for (final f in await db.cartoesDao.todasFaturas()) {
    if (f.dataVencimento.isBefore(agora.subtract(const Duration(days: 1)))) {
      final total = await cartaoServ.totalDaFatura(f.id);
      if (total > 0) {
        await cartaoServ.pagarFatura(
          fatura: f,
          contaId: corrente,
          data: f.dataVencimento,
        );
      }
    }
  }

  // ------------------------------------------- contas fixas e receita
  await compServ.criarCompromisso(
    descricao: 'Aluguel',
    valor: 145000,
    tipo: TipoCompromisso.recorrente,
    dataInicio: DateTime(inicio.ano, inicio.mes, 5),
    forma: FormaPagamento.boleto,
    categoriaId: cat('Moradia'),
    contaId: corrente,
  );
  await compServ.criarCompromisso(
    descricao: 'Internet fibra',
    valor: 11990,
    tipo: TipoCompromisso.recorrente,
    dataInicio: DateTime(inicio.ano, inicio.mes, 15),
    forma: FormaPagamento.boleto,
    categoriaId: cat('Internet'),
    contaId: corrente,
  );
  final mesRetrasado = mesAtual.somarMeses(-2);
  await compServ.criarCompromisso(
    descricao: 'Curso de inglês',
    valor: 38900,
    tipo: TipoCompromisso.parcelado,
    numeroParcelas: 10,
    dataInicio: DateTime(mesRetrasado.ano, mesRetrasado.mes, 20),
    forma: FormaPagamento.boleto,
    categoriaId: cat('Educação'),
    contaId: corrente,
  );
  // Assinatura no crédito: a cobrança entra sozinha na fatura todo mês.
  await compServ.criarCompromisso(
    descricao: 'Streaming de música',
    valor: 2190,
    tipo: TipoCompromisso.recorrente,
    dataInicio: DateTime(inicio.ano, inicio.mes, 12),
    forma: FormaPagamento.credito,
    categoriaId: cat('Assinaturas'),
    cartaoId: cartaoId,
  );

  // Contas que já venceram foram pagas em dia; só as que ainda vão vencer
  // ficam pendentes (nada de "atrasada" nas capturas).
  for (final o in await db.compromissosDao.todasOcorrencias()) {
    if (o.status == StatusOcorrencia.pendente &&
        o.dataVencimento.isBefore(agora)) {
      await compServ.pagarOcorrencia(o, data: o.dataVencimento);
    }
  }

  // ------------------------------------------- investimentos e metas
  final inv = ServicoInvestimento(db);
  final reserva = await inv.criar(
    nome: 'Reserva de emergência',
    tipo: TipoInvestimento.reserva,
  );
  final tesouro = await inv.criar(
    nome: 'Tesouro Selic (demo)',
    tipo: TipoInvestimento.tesouro,
  );
  final fiis = await inv.criar(
    nome: 'Carteira de FIIs (demo)',
    tipo: TipoInvestimento.fiis,
  );
  // Histórico de um ano: nos meses antes do período dos lançamentos, só
  // atualizações de saldo (sem lançamento), crescendo aos poucos.
  for (var k = 11; k >= 6; k--) {
    final passo = 11 - k;
    final data = noMes(k, 28);
    await inv.atualizarSaldo(
        investimentoId: reserva, saldo: 520000 + passo * 45000, data: data);
    await inv.atualizarSaldo(
        investimentoId: tesouro, saldo: 300000 + passo * 15000, data: data);
    await inv.atualizarSaldo(
        investimentoId: fiis, saldo: 120000 + passo * 9000, data: data);
  }

  // Aporte todo dia 8, alternando o destino (índice = meses atrás).
  final destinos = [reserva, tesouro, reserva, fiis, reserva, tesouro];
  for (var m = 5; m >= 0; m--) {
    final data = noMes(m, 8);
    if (data.isAfter(agora)) continue;
    await inv.aportar(
      contaId: corrente,
      valor: m == 0 ? 100000 : 90000,
      data: data,
      investimentoId: destinos[m],
      descricao: 'Aporte mensal',
    );
  }
  // Rendimento: a reserva foi atualizada hoje com o saldo do banco.
  await inv.atualizarSaldo(investimentoId: reserva, saldo: 1041230, data: agora);

  await inv.criarMeta(
    nome: 'Reserva de 6 meses',
    valorAlvo: 1500000,
    prazo: DateTime(agora.year + 1, agora.month, 28),
    investimentoId: reserva,
  );
  await inv.criarMeta(
    nome: 'Viagem de férias',
    valorAlvo: 1200000,
    prazo: DateTime(agora.year + 1, 7, 1),
    investimentoId: tesouro,
  );

  // ------------------------------------------- orçamento do mês
  final orc = ServicoOrcamento(db);
  await orc.definirLimite(cat('Alimentação')!, mesAtual, 80000);
  await orc.definirLimite(cat('Transporte/Carro')!, mesAtual, 40000);
  await orc.definirLimite(cat('Lazer')!, mesAtual, 25000);

  // Próximos salários entram como receita prevista a confirmar.
  await compServ.criarReceita(
    descricao: 'Salário',
    valorPrevisto: 520000,
    contaId: corrente,
    dataInicio: mesAtual.somarMeses(1).primeiroDia,
    diaPrevisto: 5,
    categoriaId: cat('Salário'),
  );
}
