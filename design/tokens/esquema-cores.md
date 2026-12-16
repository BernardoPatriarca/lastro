# ColorScheme do Lastro (Material 3)

Valores para montar `TemaLastro` em `lib/core/theme/tema.dart`. Não use `ColorScheme.fromSeed` para as cores abaixo: defina-as explicitamente com `copyWith` (o `fromSeed` só preenche os papéis que não estão aqui).

## Escuro (padrão)

| Papel | Cor |
|---|---|
| primary | `#D4AE63` |
| onPrimary | `#1A1712` |
| primaryContainer | `#2B2418` |
| onPrimaryContainer | `#E8C988` |
| secondary | `#A39C8E` |
| onSecondary | `#0E0D0B` |
| secondaryContainer | `#2A2823` |
| onSecondaryContainer | `#F3EEE3` |
| error | `#F08A7A` |
| onError | `#0E0D0B` |
| surface | `#0E0D0B` |
| onSurface | `#F3EEE3` |
| onSurfaceVariant | `#A39C8E` |
| surfaceContainerLowest | `#0A0908` |
| surfaceContainerLow | `#171613` |
| surfaceContainer | `#1B1A16` |
| surfaceContainerHigh | `#201E1A` |
| surfaceContainerHighest | `#2A2823` |
| outline | `#3A372F` |
| outlineVariant | `#2C2A25` |
| inverseSurface | `#F3EEE3` |
| onInverseSurface | `#1A1712` |

## Claro

| Papel | Cor |
|---|---|
| primary | `#8C6A24` |
| onPrimary | `#FFFFFF` |
| primaryContainer | `#F3E8CF` |
| onPrimaryContainer | `#4A3810` |
| secondary | `#6B6455` |
| onSecondary | `#FFFFFF` |
| secondaryContainer | `#F0EBE0` |
| onSecondaryContainer | `#1A1712` |
| error | `#C8473A` |
| onError | `#FFFFFF` |
| surface | `#F6F3EC` |
| onSurface | `#1A1712` |
| onSurfaceVariant | `#6B6455` |
| surfaceContainerLowest | `#FFFFFF` |
| surfaceContainerLow | `#FFFFFF` |
| surfaceContainer | `#FBF9F4` |
| surfaceContainerHigh | `#F0EBE0` |
| surfaceContainerHighest | `#E9E3D6` |
| outline | `#CFC7B6` |
| outlineVariant | `#E6E0D3` |
| inverseSurface | `#1A1712` |
| onInverseSurface | `#F3EEE3` |

## Componentes

- **Cards**: `surfaceContainerLow`, sem elevação, raio 20, borda 1 px `outlineVariant` só no tema claro.
- **Card de destaque (Pode gastar no crédito)**: fundo `#1B1913` no escuro / `#1A1712` no claro (sempre escuro, nos dois temas), valor em marfim, rótulo em `#A39C8E`, barra de comprometimento em ouro sobre `#2C2A25`. Quando negativo: valor em coral `#F08A7A` com sinal “−” e texto “acima do saldo”.
- **NavigationBar**: fundo `surfaceContainerLow`, indicador em `primaryContainer`, ícone ativo em `primary`, altura 68.
- **FAB**: `primary` com ícone `onPrimary`, forma arredondada 18.
- **Chips**: raio 10; selecionado em `primaryContainer`/`onPrimaryContainer`.
- **Campos**: preenchidos (`surfaceContainerHigh`), raio 14, sem borda até o foco; foco com borda 1,5 px `primary`.
- **Botão principal**: `FilledButton` em `primary`, altura 52, raio 16.
- **Divisores**: `outlineVariant`, 1 px.
