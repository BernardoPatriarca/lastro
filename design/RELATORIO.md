# Relatório do redesign "ouro e grafite"

Execução das 8 etapas de `prompt-claude-code.md` de uma vez (pedido do dono em 16/12/2026), com um commit e uma seção deste relatório por etapa. Capturas do emulador em `design/capturas/`.

Ambiente de conferência: emulador Android `lastro_test` (1080×2400). Os dados do app **no emulador** foram apagados (`pm clear`) para criar uma senha de teste e carregar os dados fictícios do modo debug. Nada foi feito no seu celular.

---

## Etapa 1 — Marca, ícone, splash e fonte

**Feito**
1. `lastro-brand/`: saíram `android/`, `flutter/`, `outros/`, `svg/` e `previa.png` (identidade verde-água). Entraram `logo/`, `app-icon/` (com `branding/`) e `fonts/` de `design/`, mais `marca.png` (captura do guia). `LEIAME.md` reescrito com a nova identidade.
2. `assets/branding/` substituída por `design/app-icon/branding/` (mesmos nomes, com `2.0x/` e `3.0x/`). Os logos verticais antigos deixaram de existir; nenhum outro código usava os arquivos.
3. `Fraunces-SemiBold.ttf` + licença em `assets/fonts/`; família `Fraunces` (600) declarada no `pubspec.yaml`.
4. `flutter_launcher_icons` (dev) configurado como pedido e gerado. Ícone adaptativo usa `@color/ic_launcher_background` (`#141310`, em `values/colors.xml`) + `drawable-*/ic_launcher_foreground|monochrome.png`.
5. Splash com `#0E0D0B` e, no Android 12+, círculo `#141310`. Regerada.
6. Login e Criar senha usam `lastro-logo-horizontal-escuro.svg` (tema escuro) / `-claro.svg` (tema claro).

**Decisões que você deve conferir**
- `adaptive_icon_foreground_inset: 0`: as camadas 1024 do design já trazem a margem da área segura; com o recuo padrão do pacote (16%) o símbolo ficava pequeno demais.
- **`splash-android12.png` foi reduzida para 72%** (em `assets/branding/` e `lastro-brand/app-icon/branding/`): a arte original passava do círculo que o Android 12 recorta e o símbolo aparecia cortado no emulador. O original continua em `design/app-icon/branding/`.
- Removidos os `mipmap-*/ic_launcher_round.png`, `ic_launcher_foreground|background|monochrome.png` antigos e `mipmap-anydpi-v26/ic_launcher_round.xml` (o manifesto não usa `roundIcon`; eram do ícone verde e ficariam órfãos).
- O design não trazia ícone de notificação: gerei `ic_notificacao.png` (silhueta branca do símbolo novo, a partir de `lastro-simbolo-mono.svg`) em todas as densidades.
- A pasta `design/` foi versionada (é a fonte do redesign).
- Teste `credito_seguro_provider_test.dart` ("boleto pendente de R$ 250 → R$ −50") **já falhava antes** desta etapa: dependia da data de hoje (com o compromisso recorrente, a ocorrência do mês seguinte também caía antes do vencimento da fatura). Troquei, **só no teste**, por um boleto único (parcelado em 1x). Regra de negócio intacta.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 314 passando. Capturas: `capturas/etapa1-splash-criar-senha.png`, `capturas/etapa1-icone.png` (o resto das telas ainda está no tema antigo até a Etapa 2).

**Conferir no celular**: ícone na gaveta/tela inicial (inclusive ícone temático do Android 13+) e splash ao abrir.

---

## Etapa 2 — Tema e cores

**Feito**
1. `lib/core/theme/cores_lastro.dart` substituído pelo de `design/tokens/` (mantém `positivo`/`negativo`/`alerta` e ganha os tons suaves, `ouro`, `ouroSuave`, `textoApoio`, `textoFraco`, `borda`, `superficieElevada`). Acrescentei só `PaletaLastro.destaqueEscuro`/`destaqueClaro` (grafite do card de destaque, `#1B1913`/`#1A1712`).
2. `lib/core/theme/tema.dart` reescrito: todos os papéis do `ColorScheme` de `esquema-cores.md` definidos explicitamente (escuro e claro) e temas de AppBar, Card (raio 20, borda só no claro), NavigationBar (68, indicador `primaryContainer`, ícone ativo `primary`, rótulo 11/600), FAB (raio 18, ícone 28), Chip (raio 10), InputDecoration (preenchido, raio 14, foco 1,5 px `primary`), FilledButton (52, raio 16), OutlinedButton, TextButton, SegmentedButton, BottomSheet, Dialog, SnackBar, ListTile, Divider, ProgressIndicator e Switch (mais Checkbox, PopupMenu, DatePicker e seleção de texto). Escuro continua padrão.
3. AppBar com título em Fraunces 600 (26 nas telas internas). Novo widget `lib/core/widgets/titulo_tela.dart` (`TituloTela`, título 28 + subtítulo opcional em cima, e `TituloTela.appBar(...)`), já usado nas 5 abas principais.
4. Cores fixas trocadas: status da fatura (`cartao_detalhe_page`), cartão visual e card do crédito seguro (texto marfim, coral do tema), paleta da pizza (agora `PaletaLastro.categorias`), cor padrão dos relatórios e cor do cartão dos dados fictícios.
5. Formulário de categoria oferece `PaletaLastro.categorias`; o de cartão, os 7 tons sóbrios (`coresCartao` em `core/icones.dart`). Se a cor atual de um item antigo não está na paleta nova, ela aparece no fim da lista para não sumir (`opcoesDeCor`). O "check" da amostra fica escuro nas cores claras.
6. **Migração v4** (`banco.dart`): `UPDATE categorias SET cor = nova WHERE cor = antiga` para as 13 cores antigas do seed (mapa `migracaoCoresCategoriasV4` em `seed.dart`). `seed.dart` com as cores novas. Testes em `test/data/migracao_test.dart`: banco v3 com cores antigas → migra; categoria com cor personalizada e cartão continuam iguais; banco novo já nasce com a paleta nova.

**Cores fixas que ficaram (e por quê)**
- `Colors.transparent` (Material/Ink dos cartões e do card de destaque) e `Colors.black` no `Color.lerp` do degradê do cartão — o degradê sai na Etapa 6.
- `Colors.white` como `onPrimary`/`onError` do tema claro (é o papel definido no esquema).
- `tabelas.dart`: os `withDefault` de `cor` (cartões `0xFF0F766E`, categorias `0xFF14B8A6`) **não mudaram** para não mexer em tabela; os formulários sempre gravam a cor escolhida, então o padrão só valeria para inserção sem cor.

**Pontos para você decidir**
- Uma categoria que você criou e pintou com exatamente uma das cores antigas do seed (por exemplo o verde-água `#14B8A6` da paleta antiga) também é migrada: a migração só enxerga a cor, como pedido no prompt.
- Restaurar um **backup antigo** (schema ≤ 3) traz de volta as cores antigas das categorias (a restauração copia as linhas cruas, como já fazia com a configuração do crédito seguro). Não mexi para não mudar o fluxo de backup; se quiser, dá para aplicar o mesmo mapa ao restaurar.
- `cartao_fluxo_test`: com campos um pouco mais altos, o chip "3x" parava coberto pela barra do botão Salvar depois do `scrollUntilVisible`. Criei `rolarAte()` em `test/helpers/ambiente.dart` (centraliza o alvo) e usei nesse passo.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 316 passando. Capturas: `capturas/etapa2-inicio-escuro.png`, `etapa2-abas-escuro.png`, `etapa2-abas-claro.png`.
Obs.: as capturas do emulador saem uns 7% mais escuras que as cores reais (fundo claro `#F6F3EC` aparece `#E4E1DA`, card branco aparece `#ECECEC`); é o emulador, não o app.

**Conferir no celular**: ao atualizar, as categorias padrão trocam de cor e as que você personalizou ficam iguais; formulários de categoria e cartão com as paletas novas.

---

## Etapa 3 — Componentes compartilhados e navegação

**Feito**
- **`ValorMonetario`** (`core/widgets/valor_monetario.dart`): sinal antes do "R$" (`− R$ 1.050,00`, `+ R$ 6.420,00`), "R$" menor e em `textoApoio`, número em Inter 700 tabular. Gasto na cor normal com "−"; ganho em `positivo` com "+"; coral só com o novo parâmetro `negativoEmCoral` (usado no card do crédito seguro e nos saldos de conta/total abaixo de zero). "Ocultar valores" continua `R$ •••`.
  - Ajuste meu: o "R$" fica em ≈55% só nos valores grandes (≥ 24); nos médios 70% e nas linhas de lista 85% na cor do número — em 55% ele ficava ilegível nas listas (nos mockups ele também quase não encolhe nas linhas).
- **`SeletorMes`**: barra no fundo de card, raio 14 (borda no claro), setas em botões de 32 px, mês centralizado. Toque no nome continua voltando ao mês atual.
- **`EstadoVazio`**: ícone de traço em círculo `superficieElevada` com borda, título, texto de apoio, `FilledButton.tonal` em ouro suave.
- **`IconeCategoria`** (40 px, quadradinho `superficieElevada`, raio 13, cor da categoria só no ícone) e **ícones das categorias trocados para as versões de traço** (`_outlined`) — as chaves gravadas no banco não mudaram.
- **`LinhaConta`**: título 14/600, subtítulo 12 em `textoApoio`, ação ("Pagar", "Confirmar") como texto em ouro (`LinkOuro`), não mais botão cheio.
- Novos: `core/widgets/chip_status.dart` (`ChipStatus` com tons positivo/negativo/alerta/ouro/neutro, raio 8 — já usado no status da fatura e no "No ritmo/Atrasada" das metas) e `core/widgets/lista_em_card.dart` (`comDivisores` para o divisor de 1 px entre itens do mesmo card, `CabecalhoCard` 15/600 e `LinkOuro`). Eles são aplicados tela a tela nas etapas 4–7.
- **Shell**: `NavigationBar` no fundo de card com borda superior de 1 px, indicador `primaryContainer`, ícone ativo `primary`, rótulos 11/600 (via tema). FAB `primary`, raio 18, ícone 28. Destinos e comportamento iguais.

**Testes ajustados**: `credito_estouro_test` procura `− R$ 100,00` (sinal tipográfico); `compromisso_fluxo_test` toca em "Pagar" como `TextButton`.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 316 passando. Capturas: `capturas/etapa3-inicio-claro.png`, `etapa3-abas-claro.png`.

**Conferir no celular**: leitura dos valores (sinal, "R$" menor) nos dois temas; "Pagar" em texto ouro nos Pendentes.

---

## Etapa 4 — Início

Mesma ordem de cards de antes (seletor de mês, crédito seguro, alertas, saldo nas contas, grade de totais, taxa de poupança, projeção, contas do mês, gastos por categoria, top categorias, maiores gastos, metas); só o desenho mudou.

**Feito**
- `TituloTela` com a data por extenso em cima ("Quarta, 16 de dezembro", novo `FormatoData.porExtenso`) e o botão de ocultar valores como ação quadrada de 40 px com fundo de card (`AcaoTitulo`, em `titulo_tela.dart`).
- **`CardCreditoSeguro`** reescrito: bloco grafite (`#1B1913` escuro / `#1A1712` claro), raio 24, escudo em ouro, valor 36 com "R$" menor, barra em dois tons (faturas `#D4AE63`, contas fixas `#8C6A24`) sobre `#2C2A25`, linhas do cálculo com bolinhas de legenda (faturas, contas fixas, saldo em conta — bolinha vazada), rodapé "Próximas faturas · R$ X comprometidos" em ouro claro e dois círculos finos decorativos. Negativo: valor em coral com "−", escudo vira aviso e o texto de aviso que já existia. Tocar continua abrindo "Como é calculado".
  - Se o comprometido passa do saldo, a barra fica cheia mantendo a proporção faturas × fixos.
  - No modo `rigido` a primeira linha diz "Tudo que falta pagar no cartão".
- **Grade 2×2**: valor 18/700 e legenda pequena — Ganhos: nº de lançamentos de ganho do mês; Gastos: % dos ganhos; Investido (ouro): "Poupança de X%"; Saldo do mês: "No ritmo: ± R$ X" (= ganhos − projeção de gasto do mês; fora do mês atual mostra "ganhos − gastos"). Gastos sem sinal e na cor normal, como no mockup.
- Alertas, Projeção, Contas do mês, Top categorias, Metas e Maiores gastos com `CabecalhoCard` (título 15/600 + chip/link), linhas no padrão da Etapa 3 e divisores de 1 px. "Contas do mês" ganhou o chip "N de M pagas" e ícones de fatura/conta fixa; "Pagar" em texto ouro. Metas com barra em ouro e chip "No ritmo"/"Atrasada".
- **Gastos por categoria**: anel (não pizza cheia) com o total compacto no centro ("R$ 1,5 mil / no mês", novo `Moeda.compacto`, com teste) e legenda à direita com bolinha e percentual. Tocar numa fatia mostra o nome e o valor dela no centro, como antes.
  - Mudança perceptível: a legenda não mostra mais o valor em R$ de cada categoria (só o %), como no mockup. O valor por categoria continua no "Top categorias" logo abaixo e no centro do anel ao tocar.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 317 passando (inclui `telas_estreitas_test`, que pegou o rodapé "Próximas faturas" estourando em 320 dp com fonte 1,3x — corrigido dividindo a linha 2:3). Capturas: `capturas/etapa4-inicio-escuro.png`, `etapa4-inicio-claro.png`.

**Conferir no celular**: card do crédito seguro com valor negativo (coral) e no tema claro; legibilidade da legenda do anel com muitas categorias.

---

## Etapa 5 — Lançamentos e lançamento rápido

**Feito — Lançamentos**
- `TituloTela` com o botão de filtros como ação quadrada (com bolinha quando há filtro ativo). Busca sempre visível, em campo preenchido raio 14.
- Filtros em **chips roláveis**: o primeiro mostra o mês (abre uma folha com o `SeletorMes`); "Gastos", "Ganhos" e "Crédito" ligam/desligam o filtro com um toque; filtros de forma, categoria, conta e cartão ativos aparecem como chips com "×"; "Mais filtros" abre a mesma folha completa de antes.
- Resumo do período (Ganhos / Gastos) em dois cards.
- **Pendentes** num card com `CabecalhoCard`, chip ouro com a contagem, linhas com `IconeCategoria` e ação em texto ouro ("Pagar", "Confirmar").
- Grupos por dia com cabeçalho em caixa alta pequena ("HOJE, 16 DEZ", "SÁB, 19 DEZ") e total do dia à direita; os itens do dia ficam dentro de um card, com divisores de 1 px. Arrastar para excluir (com confirmação) e tocar para editar continuam iguais.

**Feito — Lançamento rápido**
- Título "Novo lançamento" centralizado em Fraunces 22; abas Gasto/Ganho/Transf. no controle segmentado.
- **Valor enorme** (46/700) com "R$" menor colado ao número e o conjunto centralizado (o campo mede a largura do texto a cada tecla). A mensagem "Informe um valor maior que zero" aparece centralizada embaixo.
- Quando é crédito, aparece embaixo do valor a linha "3x de R$ 150,00 no crédito" (ou "à vista no crédito" / "por mês, no crédito" no gasto fixo).
- Chips de categoria com ícone (já eram, mais usadas primeiro); chips de forma de pagamento ganharam ícone.
- **Impacto no crédito seguro** virou card com ícone em círculo: fundo verde suave com "Depois dessa compra sobra R$ X / no crédito seguro.", ou coral suave com "Fica R$ X acima do seu saldo" e o aviso do comportamento configurado.
- Transferência: **De** e **Para** lado a lado.
- Avisos internos ("Lançamento gerado pelo app…", "Você ainda não tem um cartão") em ouro suave.
- Botão Salvar 52/raio 16 (tema). "Gasto fixo" e "Repetir todo mês" no mesmo lugar e com o mesmo comportamento.

**Diferenças em relação ao mockup (de propósito)**
- **Forma de pagamento continua em chips**, não num campo "Forma" ao lado do cartão: é um toque só para trocar, e os testes de fluxo dependem dos chips. Cartão e parcelas ficam embaixo.
- **Teclado numérico**: o app usa o teclado numérico do sistema (comportamento de hoje), então as teclas não podem ganhar a cor `superficieElevada` sem trocar por um teclado próprio — isso mudaria o comportamento, então não fiz.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 317 passando (inclui `telas_estreitas_test`). Capturas: `capturas/etapa5-escuro.png`, `etapa5-claro.png`.

**Conferir no celular**: digitar valores grandes (ex.: 1.234.567,89) e ver o "R$" acompanhar; transferência com nomes de conta compridos lado a lado.

> Obs.: no emulador, para testar, salvei uma compra fictícia de R$ 450 no "Cartão Demo" (só nos dados fictícios do emulador, nada no seu celular).

---

## Etapa 6 — Cartões e investimentos

**Feito — Cartões**
- **`CartaoVisual`** reescrito: chapado na cor do cartão (sem degradê nem sombra colorida), raio 22, círculo grande em ouro 10% no canto inferior direito, chip retangular dourado (com a faixa inferior mais escura), "Fatura de dezembro · aberta", valor 28/700 com "R$" menor, rodapé "Fecha 13/12 · vence 20/12" e "Disponível R$ X" (quebra em duas linhas se não couber).
  - Mantive uma linha pequena "Usado R$ X de R$ limite" embaixo do valor: a especificação (4.5) pede limite, usado e disponível na lista, e a barra de progresso saiu (o mockup não tem barra).
  - "Usado" e "Disponível" respeitam "ocultar valores".
- Lista de cartões: "+" como ação quadrada do título.
- **Detalhe do cartão**:
  - título em Fraunces;
  - o navegador ‹ fatura › e a faixa "Comprometido nas próximas faturas" viraram **uma faixa só de chips roláveis**, da fatura mais antiga até a última futura: "Nov · paga / R$ 1.640,12", "Dez · aberta", "Jan/27"… A selecionada fica em ouro suave e a faixa rola sozinha até ela. As futuras mostram só o mês (e o ano, quando não é o ano corrente).
  - Card da fatura selecionada com chip de status, total 26/700 e as datas de fechamento, vencimento e pagamento.
  - Lançamentos da fatura num card com divisores; botão **"Pagar fatura" cheio embaixo da lista**. As regras para habilitar continuam as mesmas: desabilitado sem fatura ou sem valor, e escondido se já foi paga.
  - O toque no título para "voltar à fatura atual" saiu junto com o navegador; agora basta tocar no chip da fatura atual.

**Feito — Investimentos**
- Novo `core/widgets/bloco_destaque.dart` (`BlocoDestaque` + `CirculosDecorativos`): o mesmo bloco grafite do crédito seguro, agora reaproveitado. O card do Início passou a usar os círculos dele, e o visual ficou igual.
- **Patrimônio** no bloco grafite: "Patrimônio investido", valor 36 com "R$" menor e "**+ R$ 1.500,00** aportados em dezembro" em verde. É o aporte líquido do mês, aportes − resgates, calculado só para exibição a partir dos movimentos que já existem. Se o líquido for negativo, aparece "− R$ X resgatados em…" em coral; se não houver nada, "Nenhum aporte em dezembro". O gráfico de evolução virou uma linha ouro de 2,5 px com área a 12% de opacidade, rótulos em apoio e tooltip marfim.
- **Carteira** num card só: os investimentos ficam ordenados por tipo, cada um com o ícone do tipo na cor da paleta das categorias (novos `iconeInvestimento` / `corInvestimento` em `core/icones.dart`), nome, "Tipo · N% do patrimônio" e o saldo à direita.
  - Diferença: saíram os subtotais por tipo (o mockup tem uma lista única). Se quiser os subtotais de volta, dá para colocar um cabeçalho por tipo dentro do card.
- **Metas** num card com "Nova meta" em texto ouro. Cada meta mostra o chip "No ritmo"/"Atrasada"/"Atingida", "R$ X de R$ Y · N%", a barra ouro de 8 px e "Faltam R$ X por mês até dd/MM/aaaa (N meses)".
  - Correção de passagem: os valores das metas não respeitavam "ocultar valores"; agora respeitam.
- **Detalhe do investimento**: título em Fraunces, ícone do tipo, saldo 32/700, histórico num card com ícones coloridos (aporte verde, resgate coral, atualização ouro). Aporte, Resgate e Atualizar saldo continuam iguais.

**Testes ajustados**: em `cartao_fluxo_test`, "Fatura de" agora aparece duas vezes (no cartão e no resumo), então o teste passou de `findsOneWidget` para `findsWidgets`.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 317 passando. O `telas_estreitas_test` pegou um estouro no detalhe do investimento, já corrigido. Capturas: `capturas/etapa6-escuro.png`, `etapa6-claro.png`.

**Conferir no celular**: cartões com cores claras escolhidas no cadastro (o texto é sempre marfim; as cores da paleta são todas escuras); a faixa de faturas com muitas faturas futuras.

---

## Etapa 7 — Demais telas

**Feito**
- **Login**:
  - `MarcaLastro`: ícone do app de 84 px (SVG escuro/claro conforme o tema, copiados para `assets/branding/lastro-icone*.svg`), "Lastro" em Fraunces 34 e "Seu dinheiro, com lastro.".
  - Campo de senha preenchido, "Entrar" de 52 e a linha "Bloqueia sozinho após N min em segundo plano", que lê a configuração de verdade.
  - Com biometria ligada, aparece o **botão redondo de 64 px** "Entrar com biometria" embaixo, no lugar do antigo "Usar biometria". Ele faz a mesma coisa.
- **Criar senha**: mesma marca (sem a frase) e título "Crie sua senha" mais discreto. Os campos e o fluxo continuam iguais.
- **Mais**: itens agrupados em três cards com rótulo em caixa alta pequena (DINHEIRO: Contas, Compromissos, Orçamento, Relatórios; DADOS: Importar extrato, Categorias; APP: Configurações). Ícones de traço em ouro no quadradinho padrão e divisores de 1 px. Os destinos são os mesmos.
- **Compromissos**: projeção de 12 meses em **barras ouro**; títulos de seção em caixa alta pequena; barra de progresso ouro; valores 15/700. Correção de passagem: "Restante: R$ X" agora respeita "ocultar valores".
- **Relatórios**: ganhos em **sálvia**, gastos em **azul-névoa** e investimentos em **ouro**, tanto nas barras quanto nas legendas. Em fixos × variáveis, fixos em ouro e variáveis em névoa.
- **Orçamento**: já usava positivo/alerta/negativo, que no tema novo são sálvia, laranja e coral; não precisou mudar.
- **Contas**: ícone no quadradinho padrão em ouro, nome 16/600 e saldo 15/700 (coral com "−" se negativo).
- **Importação**: o card de dica ficou em ouro suave. Mapeamento CSV e revisão já herdam o tema (campos, chips, checkboxes).
- **Configurações**: títulos de seção em caixa alta pequena. O aviso de backup e o resto vêm do tema.
- Categorias e regras: já estavam no padrão novo pelas Etapas 2 e 3 (ícones de traço com a cor da categoria); não mexi.

**Observação**: na abertura a frio, o ícone SVG do login pode surgir uma fração de segundo depois do resto da tela (ele carrega de forma assíncrona). Não achei que valesse pré-carregar; se incomodar, dá para trocar por PNG pré-carregado.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 317 passando (inclui `telas_estreitas_test`). Capturas: `capturas/etapa7-escuro.png` (login, Mais, Compromissos, Relatórios, Contas e Configurações), `etapa7-claro-a.png` (login, Mais, Compromissos, Relatórios e Orçamento) e `etapa7-claro-b.png` (Contas, Categorias, Importar e Configurações).

**Conferir no celular**: o botão de biometria no login (no emulador a biometria está desligada, então não aparece nas capturas).

---

## Etapa 8 — Fechamento

**Feito**
- **`CLAUDE.md`**: a seção 0 foi reescrita com a paleta ouro e grafite (marca, escuro, claro, semânticas, categorias e cartões), as fontes (Fraunces só em logo e títulos; Inter com números tabulares), os componentes compartilhados, os arquivos da marca e os comandos de ícone (`dart run flutter_launcher_icons`) e splash (`dart run flutter_native_splash:create`). Em "Decisões de implementação" entrou a **migração de cores das categorias (schema v4)**.
- **`lastro-brand/LEIAME.md`**: o login agora usa o ícone SVG de 84 px (não mais o logo horizontal).
- **`README.md`**: descrição visual, seção "Telas" com as capturas do redesign e o comando do ícone.
- **Versão**: `1.1.0+4` no `pubspec.yaml`.
- **APK**: `flutter build apk --release` gerou `build/app/outputs/flutter-apk/app-release.apk` (72,8 MB).
  - Testei no emulador **instalando por cima** do app anterior (`adb install -r`): instalou, aceitou a mesma senha e manteve todos os dados (captura `capturas/etapa8-release.png`).
  - O release continua assinado com a chave de debug desta máquina (como nos APKs anteriores), por isso instala por cima. Se um dia gerar o APK em outro computador, a assinatura muda e o Android recusa a atualização sem desinstalar. Antes disso, vale criar uma chave de release própria.

**Resultado**: `flutter analyze` sem problemas; `flutter test` 317 passando.

---

## Resumo do redesign

| Etapa | Commit | O quê |
|---|---|---|
| 1 | `71273a0` | Marca, ícone adaptativo/temático, splash, ícone de notificação, Fraunces |
| 2 | `31b4b36` | Tema ouro e grafite, `TituloTela`, cores de categoria (migração v4) e de cartão |
| 3 | `465228d` | `ValorMonetario`, `SeletorMes`, `EstadoVazio`, `ChipStatus`, listas em card, navegação |
| 4 | `351f0d9` | Início (bloco grafite do crédito seguro, grade, anel de categorias) |
| 5 | `c631e4e` | Lançamentos e lançamento rápido |
| 6 | `f43a401` | Cartões e Investimentos |
| 7 | `d12c921` | Login, Mais, Compromissos, Relatórios, Contas, Importação, Configurações |
| 8 | (este) | Documentação, versão 1.1.0+4 e APK |

**Fora do redesign, e por quê**
- Teclado numérico próprio (com teclas em `superficieElevada`): o app usa o teclado do sistema, e trocar mudaria o comportamento.
- Forma de pagamento como campo ao lado do cartão: continua em chips (um toque só; os testes de fluxo dependem deles).

**Correções que apareceram no caminho** (todas visuais, nenhuma regra mudou)
- O teste do crédito seguro dependia da data de hoje e já falhava antes do redesign.
- Valores das metas, "Restante" dos compromissos e "Usado"/"Disponível" do cartão passaram a respeitar "ocultar valores".
