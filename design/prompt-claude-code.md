Quero refazer a identidade visual e o visual das telas do Lastro, **sem mudar nenhuma funcionalidade**. É o app que eu uso todo dia: os dados no celular, as regras (crédito seguro, faturas, parcelas, compromissos, importação, backup) e os fluxos têm que continuar exatamente iguais.

Antes de começar, leia o `CLAUDE.md` inteiro e siga as regras dele (camadas, dinheiro em centavos, português, comentários onde a regra não for óbvia, nada de pacote novo sem perguntar, não ler a pasta `dados/`, uma etapa por vez com `flutter analyze` + `flutter test` + commit + parar).

Todo o design está em `design/` na raiz do projeto. Leia `design/README.md` e `design/tokens/esquema-cores.md`, e abra `design/mockups/marca.html` e `design/mockups/telas.html` (capturas em `design/mockups/screenshots/`). O resultado tem que ficar igual aos mockups: identidade **ouro e grafite**, cores chapadas, muito respiro, sem degradês, sem efeito metálico, sem o verde-água antigo.

## Como trabalhar

- **Uma etapa por vez.** Antes de editar, me mostre um plano curto (arquivos que vai mexer, riscos). Depois siga sem esperar, a menos que encontre algo que contradiga este pedido ou o `CLAUDE.md`: aí pare e pergunte.
- Não adiante nada das etapas seguintes. Se notar algo que pertence a outra etapa, só anote no relatório.
- Não mude regra de negócio, tabela, provider ou fluxo de navegação, exceto o que está escrito aqui (a migração de cores das categorias na Etapa 2).
- Ao terminar cada etapa:
  1. `flutter analyze` sem erros nem avisos e `flutter test` passando, incluindo o `telas_estreitas_test.dart` (320 dp, fonte 1,3x, sem overflow).
  2. Rode o app no emulador ou no celular (`flutter run`), confira as telas da etapa nos temas escuro e claro e compare com os mockups. Se não der para rodar no seu ambiente, diga isso no relatório.
  3. Commit em português, descritivo.
  4. Relatório: o que foi feito item por item, arquivos alterados, resultado de analyze/test, capturas (se conseguir), o que eu preciso conferir no celular e o que fica para a próxima etapa.
  5. **Pare** e espere eu mandar a próxima.

---

## Etapa 1 — Marca, ícone, splash e fonte

1. **Originais**: substitua o conteúdo de `lastro-brand/` pelos arquivos novos de `design/` (logo, app-icon, fonts) e reescreva o `lastro-brand/LEIAME.md` com a nova identidade. Apague os arquivos antigos que não forem mais usados, inclusive `previa.png` (troque por `design/mockups/screenshots/marca.png`).
2. **Assets do Flutter**: substitua `assets/branding/` por `design/app-icon/branding/` (mesmos nomes de arquivo, incluindo `2.0x/` e `3.0x/`). Confira se todo `SvgPicture`/`Image.asset` que usa esses arquivos continua achando o caminho.
3. **Fonte**: copie `design/fonts/Fraunces-SemiBold.ttf` e a licença para `assets/fonts/` e declare a família `Fraunces` (peso 600) no `pubspec.yaml`, ao lado da Inter.
4. **Ícone do app**: `flutter_launcher_icons` já está liberado no `CLAUDE.md`. Adicione como dev dependency e configure:
   - `image_path`: `assets/branding/icone-1024.png`
   - `adaptive_icon_background`: `#141310`
   - `adaptive_icon_foreground`: `assets/branding/adaptive-foreground-1024.png`
   - `adaptive_icon_monochrome`: `assets/branding/adaptive-monochrome-1024.png`
   - só Android (`ios: false`).
   Gere com `dart run flutter_launcher_icons` e confira `android/app/src/main/res/` (mipmaps + `mipmap-anydpi-v26`). Se preferir manter os arquivos gerados manualmente, me explique antes.
5. **Splash** (`flutter_native_splash` no `pubspec.yaml`): `color: "#0E0D0B"`, `image: assets/branding/splash.png`, e no `android_12`: `color: "#0E0D0B"`, `icon_background_color: "#141310"`, `image: assets/branding/splash-android12.png`. Regere com `dart run flutter_native_splash:create`.
6. Login e criar senha: troque o logo pelas assinaturas novas (`lastro-logo-horizontal-claro.svg` no tema claro, `-escuro.svg` no escuro). O layout das telas fica para a Etapa 7.

## Etapa 2 — Tema e cores

1. Substitua `lib/core/theme/cores_lastro.dart` por `design/tokens/cores_lastro.dart`. A extensão continua tendo `positivo`, `negativo` e `alerta` (os usos atuais seguem funcionando) e ganha `positivoSuave`, `negativoSuave`, `alertaSuave`, `ouro`, `ouroSuave`, `textoApoio`, `textoFraco`, `borda` e `superficieElevada`.
2. Reescreva `lib/core/theme/tema.dart` com o `ColorScheme` de `design/tokens/esquema-cores.md` (papéis definidos explicitamente) e os temas de componentes descritos lá: AppBar, Card, NavigationBar, FAB, Chip, InputDecoration, FilledButton, OutlinedButton, TextButton, SegmentedButton, BottomSheet, Dialog, SnackBar, ListTile, Divider, ProgressIndicator e Switch. Escuro continua sendo o padrão.
3. **AppBar**: título em Fraunces 600, 26–28, à esquerda. Crie um widget `TituloTela` (título + subtítulo opcional em cima, como a data no Início) para usar nas abas principais.
4. **Cores fixas**: procure em `lib/` todo `Color(0x…)`, `Colors.*` (exceto `transparent`, `white` e `black` onde fizer sentido) e cores do tema antigo (`#0F766E`, `#14B8A6`, `#5EEAD4`, `#F59E0B`, `#16A34A`, `#DC2626`, `#FCA5A5`…), e troque por `Theme.of(context).colorScheme`, `context.coresLastro` ou `PaletaLastro`. Liste no relatório onde ficou alguma cor fixa e por quê.
5. **Cores das categorias**: a seleção de cor do formulário de categoria passa a oferecer `PaletaLastro.categorias`. As categorias que ainda estão com a cor padrão antiga do seed devem migrar para a nova; **as que o dono mudou, não**:
   - Suba o `schemaVersion` e, no `onUpgrade`, faça `UPDATE categorias SET cor = <nova> WHERE cor = <antiga>` só para as cores antigas do seed:
     - `0xFF0F766E` → `0xFFD4AE63` (Moradia)
     - `0xFFF59E0B` → `0xFF7FB89A` (Alimentação e filhas)
     - `0xFF3B82F6` → `0xFF7C9CC4` (Transporte/Carro e filhas)
     - `0xFFEF4444` → `0xFFC98265` (Saúde)
     - `0xFF8B5CF6` → `0xFFA795C2` (Lazer)
     - `0xFFEC4899` → `0xFFC98BA0` (Assinaturas)
     - `0xFF06B6D4` → `0xFF6FB3B8` (Educação)
     - `0xFF14B8A6` → `0xFFA3A86B` (Compras)
     - `0xFF64748B` → `0xFF8D98A8` (Contas e filhas)
     - `0xFF94A3B8` → `0xFF8A8478` (Outros)
     - `0xFF16A34A` → `0xFF7FB89A` (Salário)
     - `0xFF22C55E` → `0xFFA3A86B` (Extra)
     - `0xFF10B981` → `0xFF6FB3B8` (Rendimentos)
   - Atualize o `seed.dart` com as cores novas (para instalação limpa) e escreva um teste da migração (banco em memória no schema anterior → atualiza → cores certas, e uma categoria com cor personalizada continua igual).
   - Cartões: a paleta de cores do formulário de cartão passa a usar tons sóbrios (grafite `#23201A`, ouro escuro `#5C4A22`, sálvia `#2F4A3C`, névoa `#2E3D52`, terracota `#5A3326`, lilás `#3E3550`, ardósia `#3A4048`). Cartões já cadastrados mantêm a cor que têm.

## Etapa 3 — Componentes compartilhados e navegação

- **`ValorMonetario`**: “R$” menor (≈ 55% do tamanho) e em `textoApoio`; número em Inter 700 com números tabulares; sinal “+”/“−” antes do “R$”. Gasto em cor normal com “−”; ganho em `positivo` com “+”; quando o contexto pedir (estouro), `negativo`. Mantenha o comportamento de “ocultar valores” (`R$ •••`).
- **`SeletorMes`**: barra arredondada (raio 14) no fundo de card, setas em botões de 32 px, mês por extenso no meio.
- **`EstadoVazio`**: ícone de traço num círculo `superficieElevada`, título curto e texto de apoio; botão em `FilledButton.tonal` quando houver ação.
- **`LinhaConta`** e tiles de lista: ícone de 40 px em quadradinho `superficieElevada` (raio 13) com a cor da categoria no ícone, título 14/600, subtítulo 12 em `textoApoio`, valor à direita. Divisor de 1 px entre itens dentro do mesmo card.
- **Chips de status** (pago, pendente, atrasado, no ritmo, atrasada): fundo suave + texto na cor (`positivoSuave`/`positivo` etc.), raio 8.
- **Shell**: `NavigationBar` com fundo de card, borda superior de 1 px, indicador `primaryContainer` e ícone ativo `primary`, rótulos 11/600. FAB `primary` com raio 18 e ícone 28. Destinos e comportamento iguais aos de hoje.

## Etapa 4 — Início

Igual à primeira e segunda telas de `telas.html` (e às versões claras). **Mesma ordem de cards de hoje**; muda só o desenho.

- `TituloTela` com a data por extenso (“Quarta, 16 de dezembro”) em cima de “Início”; botão de ocultar valores à direita.
- **Card “Pode gastar no crédito”** (`CardCreditoSeguro`): bloco grafite (`#1B1913` no escuro, `#1A1712` no claro) com raio 24, ícone de escudo em ouro + rótulo, valor grande (36, “R$” menor), barra de comprometimento com dois tons de ouro (faturas em `#D4AE63`, contas fixas em `#8C6A24`) sobre `#2C2A25`, as linhas do cálculo com bolinhas de legenda e o rodapé “Próximas faturas · R$ X comprometidos” em ouro claro. Dois círculos finos decorativos no canto superior direito (opacidade baixa). Negativo: valor em coral com “−” e o texto do aviso que já existe.
- **Grade de totais**: 2×2, valor 18/700, legenda pequena embaixo (quantidade de lançamentos, % dos ganhos, taxa de poupança, ritmo). Ganhos e saldo positivo em `positivo` com “+”; investido em `ouro`; gastos em cor normal.
- **Contas do mês, Alertas, Projeção, Top categorias, Metas, Maiores gastos**: cards com cabeçalho (título 15/600 + chip ou link em `primary`) e linhas no padrão da Etapa 3. Ação “Pagar”/“Confirmar” como texto em ouro, não botão cheio.
- **Pizza de gastos**: anel (não pizza cheia) com o total do mês no centro, cores das categorias, legenda à direita com percentual.

## Etapa 5 — Lançamentos e lançamento rápido

- **Lançamentos**: `TituloTela`, busca em campo preenchido (raio 14), filtros como chips roláveis (o primeiro mostra o mês), seção “Pendentes” num card com chip de contagem e ação em texto ouro, grupos por dia com cabeçalho em caixa alta pequena (“HOJE, 16 DEZ”) e total do dia à direita, itens dentro de cards.
- **Lançamento rápido**: igual à quarta tela de `telas.html`.
  - Abas Gasto/Ganho/Transferência num controle segmentado.
  - Valor enorme no centro (46/700, “R$” menor), com a linha de parcelas embaixo quando for crédito.
  - Chips de categoria com ícone (mais usadas primeiro, como hoje).
  - Forma de pagamento e cartão/conta em campos lado a lado.
  - O aviso de impacto no crédito seguro vira um card com ícone: verde quando sobra, coral quando estoura.
  - Botão principal grande (52, raio 16) e o teclado numérico como está hoje no comportamento, com teclas em `superficieElevada`.
  - “Gasto fixo” e “Repetir todo mês” continuam no mesmo lugar e com o mesmo comportamento.

## Etapa 6 — Cartões e investimentos

- **Cartões**: `CartaoVisual` chapado na cor do cartão (sem degradê), com um círculo grande e sutil no canto, chip retangular dourado, fatura atual em destaque, “Fecha dd/MM · vence dd/MM” e “Disponível” no rodapé. Faturas (anteriores, atual e futuras) como chips roláveis com valor; a atual em ouro suave. Botão “Pagar fatura” cheio, embaixo da lista.
- **Investimentos**: patrimônio no mesmo bloco grafite do Início, com o aporte do mês em verde e o gráfico de evolução em linha ouro (fl_chart, sem área preenchida forte). Carteira em card com ícone por tipo na cor de categoria. Metas com barra de progresso em ouro e chip “No ritmo”/“Atrasada”.

## Etapa 7 — Demais telas

Aplique os mesmos padrões, sem mudar fluxos: Mais, Compromissos (projeção de 12 meses em barras ouro), Relatórios (cores da paleta de categorias; ganhos em sálvia, gastos em névoa, investimentos em ouro), Orçamento (barras sálvia < 80%, laranja 80–100%, coral > 100%), Categorias e regras, Contas, Importação (seleção, mapeamento CSV e revisão), Configurações e backup, e **Login/Criar senha** (ícone de 84 px, “Lastro” em Fraunces, frase “Seu dinheiro, com lastro.”, campo de senha preenchido, botão “Entrar” e botão redondo de biometria embaixo, como na primeira tela de `telas.html`).

## Etapa 8 — Fechamento

- Atualize a seção **0. Identidade, tema e branding** do `CLAUDE.md` com a nova paleta, as fontes, os arquivos e os comandos de ícone/splash, e registre em “Decisões de implementação” a migração de cores das categorias.
- Atualize o `README.md` (descrição visual e capturas).
- Suba a versão no `pubspec.yaml` (ex.: `1.1.0+4`) para o APK novo instalar por cima do atual **sem perder dados** (mesmo pacote e mesma assinatura).
- Gere `flutter build apk --release` e me diga onde ficou o arquivo.

## Regras finais

- Funcionalidade e dados intactos: se alguma mudança visual exigir mexer em lógica, pare e me pergunte.
- Contraste legível nos dois temas; valores nunca dependem só da cor (sempre com sinal ou texto).
- No fim de cada etapa, pare e espere eu mandar a próxima.
