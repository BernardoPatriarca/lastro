# Lastro — identidade visual ("ouro e grafite")

"Lastro" é o que dá valor ao dinheiro, como o ouro guardado atrás da moeda. A marca é **ouro e grafite**: cores chapadas, muito respiro, sem degradê, sem brilho metálico, sem o verde-água antigo. Visão geral em `marca.png` (o guia completo e as telas estão em `design/mockups/`).

## Símbolo e nome

- **Símbolo**: um "L" cuja base é um lingote de ouro (duas faces chapadas). Haste marfim no fundo escuro, grafite no fundo claro: o dinheiro do dia a dia apoiado numa reserva real.
- **Nome**: "Lastro" em **Fraunces 600**, já convertido em curvas nos SVGs (não precisa da fonte para exibir).
- Tamanhos mínimos: ícone 20 px; assinatura 24 px de altura. Abaixo disso, só o ícone.
- Não fazer: degradê, brilho metálico, sombra, contorno, girar o lingote ou trocar o ouro por amarelo puro.

## Cores principais

| Papel | Escuro (padrão) | Claro |
|---|---|---|
| Primária (marca, ação) | `#D4AE63` ouro | `#8C6A24` ouro escuro |
| Fundo | `#0E0D0B` | `#F6F3EC` |
| Card | `#171613` | `#FFFFFF` |
| Texto | `#F3EEE3` marfim | `#1A1712` |
| Texto de apoio | `#A39C8E` | `#6B6455` |
| Positivo / negativo / alerta | `#6FCF97` / `#F08A7A` / `#F2994A` | `#1E8A55` / `#C8473A` / `#B8641A` |
| Grafite (fundo do ícone) | `#141310` | `#141310` |

A tabela completa (ColorScheme e componentes) está em `design/tokens/esquema-cores.md`; no código, em `lib/core/theme/cores_lastro.dart`.

## Tipografia

- **Fraunces 600** (`fonts/`, licença OFL): logo e título das telas. Nada além disso.
- **Inter** (já em `assets/fonts/`): todo o resto, com números tabulares nos valores.

## Pastas

- `logo/` — SVGs: ícone (escuro e claro), símbolo (haste grafite, haste marfim, monocromático e a silhueta branca usada na notificação), assinatura (ícone + nome, tema claro e escuro) e só o nome.
- `app-icon/` — ícone do Android em 1024 (sem cantos: o Android aplica a máscara), camadas do ícone adaptativo (frente, fundo `#141310`, monocromático do Android 13+), ícone 512 da Play Store e imagem de destaque 1024×500.
  - `app-icon/branding/` — é o conteúdo de `assets/branding/` do app (logos horizontais em SVG, símbolo em PNG @1x/@2x/@3x, ícone e camadas 1024, imagens da splash).
  - `app-icon/notificacao/` — `ic_notificacao.png` (silhueta branca) por densidade, já copiado para `android/app/src/main/res/drawable-*`.
- `fonts/` — Fraunces SemiBold e licença.
- `marca.png` — prévia do guia da marca.

## Como aplicar no projeto

Tudo é gerado a partir de `assets/branding/` pelos pacotes configurados no `pubspec.yaml`:

```bash
dart run flutter_launcher_icons      # ícone (mipmaps + mipmap-anydpi-v26 adaptativo e temático)
dart run flutter_native_splash:create  # splash (fundo #0E0D0B; Android 12+ com círculo #141310)
```

As camadas do ícone adaptativo já vêm com a margem da área segura, por isso o `pubspec.yaml` usa `adaptive_icon_foreground_inset: 0`.

No app, o login e a criação de senha mostram o ícone (`assets/branding/lastro-icone.svg` no tema escuro, `lastro-icone-claro.svg` no claro, via `flutter_svg`) em 84 px, com "Lastro" escrito em Fraunces logo abaixo.
