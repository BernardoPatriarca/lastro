# Design — Lastro (identidade “ouro e grafite”)

Nova identidade visual do Lastro. **Nenhuma funcionalidade muda**: só marca, cores, tipografia e o desenho das telas. O app continua offline, com os mesmos dados, regras e fluxos.

Abra `mockups/marca.html` (guia da marca) e `mockups/telas.html` (telas no celular, escuro e claro) no navegador. Capturas em `mockups/screenshots/`. O pedido para o Claude Code está em `prompt-claude-code.md`.

## Conceito

“Lastro” é o que dá valor ao dinheiro, como o ouro guardado atrás da moeda. Por isso a marca sai do verde-água genérico e vai para **ouro e grafite**: calmo, caro, pessoal. Nada de cara de banco nem de app gerado por IA.

## Estrutura

```
design/
├── README.md
├── prompt-claude-code.md       pedido completo, por etapas
├── logo/
│   ├── lastro-icone.svg              ícone (grafite + L com lingote)
│   ├── lastro-icone-claro.svg        ícone em fundo marfim
│   ├── lastro-simbolo.svg            símbolo sem fundo, haste grafite (para fundo claro)
│   ├── lastro-simbolo-branco.svg     símbolo sem fundo, haste marfim (para fundo escuro)
│   ├── lastro-simbolo-mono.svg       monocromático
│   ├── lastro-assinatura.svg         ícone + nome (tema claro)
│   ├── lastro-assinatura-clara.svg   ícone + nome (tema escuro)
│   └── lastro-wordmark*.svg          só o nome
├── app-icon/
│   ├── icone-1024.png                 ícone sem cantos (Android aplica a máscara)
│   ├── adaptive-foreground-1024.png   ícone adaptativo: frente (área segura)
│   ├── adaptive-background-1024.png   ícone adaptativo: fundo #141310
│   ├── adaptive-monochrome-1024.png   ícone temático (Android 13+)
│   ├── play-store-512.png, feature-graphic-1024x500.png
│   └── branding/                      substitui assets/branding/ (mesmos nomes de arquivo)
├── fonts/
│   ├── Fraunces-SemiBold.ttf          títulos e logo (OFL)
│   └── Fraunces-LICENSE.txt
├── tokens/
│   ├── cores_lastro.dart              substitui lib/core/theme/cores_lastro.dart
│   └── esquema-cores.md               ColorScheme claro/escuro e regras dos componentes
└── mockups/
    ├── marca.html, telas.html, mockup.css
    └── screenshots/
```

## Logo

- **Símbolo**: um “L” cuja base é um lingote de ouro (duas faces chapadas, sem degradê). Haste marfim no escuro, grafite no claro.
- **Nome**: “Lastro” em Fraunces 600, letras em contorno no SVG (funciona sem a fonte).
- Mínimos: ícone 20 px, assinatura 24 px de altura.

## Paleta

| Papel | Escuro (padrão) | Claro |
|---|---|---|
| Primária (marca, ação) | `#D4AE63` ouro | `#8C6A24` ouro escuro |
| Texto sobre primária | `#1A1712` | `#FFFFFF` |
| Primária suave (aba ativa, chip) | `#2B2418` | `#F3E8CF` |
| Fundo | `#0E0D0B` | `#F6F3EC` |
| Card | `#171613` | `#FFFFFF` |
| Elevada (campos, ícones) | `#201E1A` | `#F0EBE0` |
| Borda | `#2C2A25` | `#E6E0D3` |
| Texto | `#F3EEE3` | `#1A1712` |
| Texto de apoio | `#A39C8E` | `#6B6455` |
| Positivo (entrada) | `#6FCF97` | `#1E8A55` |
| Negativo (estouro, erro) | `#F08A7A` | `#C8473A` |
| Alerta | `#F2994A` | `#B8641A` |
| Card de destaque | `#1B1913` | `#1A1712` (grafite nos dois temas) |

- **Gasto não é vermelho**: valor em texto normal com “−”. Coral só para o que estourou.
- Ganho em verde com “+”; investido e metas em ouro.
- Categorias usam `PaletaLastro.categorias` (12 tons de terra e névoa, em ordem fixa).

## Tipografia

- **Fraunces 600**: logo e título das telas (AppBar). Nada além disso.
- **Inter** (já embutida): todo o resto. Valores com números tabulares; o “R$” menor e em cor de apoio.

## Layout (o que muda nas telas)

- **AppBar**: título grande em Fraunces (28) alinhado à esquerda; no Início, a data por extenso em cima. Ações em botões quadrados de 40 px com fundo de card.
- **Início**: mesma ordem de hoje. O card “Pode gastar no crédito” vira um bloco grafite com o valor grande, barra de comprometimento em dois tons de ouro, as três parcelas do cálculo com bolinhas de legenda e “Próximas faturas” no rodapé. Totais em grade 2×2 com valor colorido só quando tem significado.
- **Navegação**: mesma barra inferior; indicador em ouro suave, ícone ativo em ouro; FAB ouro com cantos de 18.
- **Lançamento rápido**: valor enorme no centro, abas em controle segmentado, chips de categoria com ícone, impacto do crédito seguro num card verde (ou coral se estourar), teclado numérico próprio.
- **Listas**: itens em cards agrupados por dia, ícone num quadradinho neutro, total do dia à direita do cabeçalho.
- **Cartões**: cartão na cor escolhida, chapado, com um círculo sutil; faturas como chips roláveis.
- **Gráficos**: pizza em anel com o total no centro; linhas em ouro; barras de orçamento em sálvia/laranja/coral.
