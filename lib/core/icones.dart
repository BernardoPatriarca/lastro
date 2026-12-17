import 'package:flutter/material.dart';

import '../domain/enums.dart';
import 'theme/cores_lastro.dart';

/// Ícones disponíveis para categorias (a chave é gravada no banco).
/// Ícones de traço, do mesmo peso (identidade "ouro e grafite").
const Map<String, IconData> iconesCategoria = {
  'home': Icons.home_outlined,
  'restaurant': Icons.restaurant_outlined,
  'cart': Icons.shopping_cart_outlined,
  'delivery': Icons.delivery_dining_outlined,
  'car': Icons.directions_car_outlined,
  'fuel': Icons.local_gas_station_outlined,
  'wrench': Icons.build_outlined,
  'health': Icons.favorite_border,
  'leisure': Icons.sports_esports_outlined,
  'subscriptions': Icons.subscriptions_outlined,
  'school': Icons.school_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'bills': Icons.receipt_long_outlined,
  'bolt': Icons.bolt_outlined,
  'water': Icons.water_drop_outlined,
  'wifi': Icons.wifi_outlined,
  'phone': Icons.smartphone_outlined,
  'salary': Icons.payments_outlined,
  'extra': Icons.add_card_outlined,
  'investments': Icons.trending_up_outlined,
  'pets': Icons.pets_outlined,
  'travel': Icons.flight_outlined,
  'gift': Icons.card_giftcard_outlined,
  'coffee': Icons.local_cafe_outlined,
  'fitness': Icons.fitness_center_outlined,
  'child': Icons.child_care_outlined,
  'tax': Icons.account_balance_outlined,
  'category': Icons.category_outlined,
};

IconData iconeDe(String? chave) =>
    iconesCategoria[chave] ?? Icons.category_outlined;

/// Cores oferecidas ao criar/editar categorias: a paleta de categorias da
/// marca, na ordem fixa (a mesma dos gráficos).
final List<int> coresCategoria = [
  for (final c in PaletaLastro.categorias) c.toARGB32(),
];

/// Cores oferecidas ao criar/editar cartões. Primeiro os tons sóbrios da
/// marca; depois cores vivas, parecidas com as dos cartões de banco. Todas
/// são escuras o bastante para o texto marfim/branco do cartão ficar legível.
/// Cartões antigos mantêm a cor que têm.
const List<int> coresCartao = [
  // Sóbrias
  0xFF23201A, // grafite
  0xFF5C4A22, // ouro escuro
  0xFF2F4A3C, // sálvia
  0xFF2E3D52, // névoa
  0xFF5A3326, // terracota
  0xFF3E3550, // lilás
  0xFF3A4048, // ardósia
  // Vivas
  0xFF7B2CBF, // roxo
  0xFF4338CA, // índigo
  0xFF1D5FD1, // azul
  0xFF0A8F8F, // turquesa
  0xFF13955F, // esmeralda
  0xFFB7791F, // âmbar
  0xFFD9480F, // laranja
  0xFFC92A2A, // vermelho
  0xFFC2255C, // magenta
];

/// Opções de cor de um formulário: a paleta e, se a cor atual (escolhida numa
/// versão anterior do app) não estiver nela, a cor atual no fim, para não sumir.
List<int> opcoesDeCor(List<int> paleta, int atual) =>
    paleta.contains(atual) ? paleta : [...paleta, atual];

/// Alias de [iconeDe] para uso fora de widgets.
IconData iconeDeChave(String? chave) => iconeDe(chave);

/// Ícone de cada tipo de investimento (carteira e detalhe).
IconData iconeInvestimento(TipoInvestimento tipo) => switch (tipo) {
      TipoInvestimento.reserva => Icons.savings_outlined,
      TipoInvestimento.cdb => Icons.account_balance_outlined,
      TipoInvestimento.tesouro => Icons.shield_outlined,
      TipoInvestimento.acoes => Icons.show_chart_rounded,
      TipoInvestimento.fiis => Icons.apartment_outlined,
      TipoInvestimento.cripto => Icons.currency_bitcoin_rounded,
      TipoInvestimento.outro => Icons.category_outlined,
    };

/// Cor do ícone de cada tipo, tirada da paleta das categorias.
Color corInvestimento(TipoInvestimento tipo) => PaletaLastro.categorias[switch (tipo) {
      TipoInvestimento.reserva => 0, // ouro
      TipoInvestimento.cdb => 3, // terracota
      TipoInvestimento.tesouro => 1, // sálvia
      TipoInvestimento.acoes => 2, // azul-névoa
      TipoInvestimento.fiis => 6, // petróleo claro
      TipoInvestimento.cripto => 4, // lilás
      TipoInvestimento.outro => 8, // ardósia
    }];
