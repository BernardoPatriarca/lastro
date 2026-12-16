import 'package:flutter/material.dart';

import 'theme/cores_lastro.dart';

/// Ícones disponíveis para categorias (a chave é gravada no banco).
const Map<String, IconData> iconesCategoria = {
  'home': Icons.home_rounded,
  'restaurant': Icons.restaurant_rounded,
  'cart': Icons.shopping_cart_rounded,
  'delivery': Icons.delivery_dining_rounded,
  'car': Icons.directions_car_rounded,
  'fuel': Icons.local_gas_station_rounded,
  'wrench': Icons.build_rounded,
  'health': Icons.favorite_rounded,
  'leisure': Icons.sports_esports_rounded,
  'subscriptions': Icons.subscriptions_rounded,
  'school': Icons.school_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'bills': Icons.receipt_long_rounded,
  'bolt': Icons.bolt_rounded,
  'water': Icons.water_drop_rounded,
  'wifi': Icons.wifi_rounded,
  'phone': Icons.smartphone_rounded,
  'salary': Icons.payments_rounded,
  'extra': Icons.add_card_rounded,
  'investments': Icons.trending_up_rounded,
  'pets': Icons.pets_rounded,
  'travel': Icons.flight_rounded,
  'gift': Icons.card_giftcard_rounded,
  'coffee': Icons.local_cafe_rounded,
  'fitness': Icons.fitness_center_rounded,
  'child': Icons.child_care_rounded,
  'tax': Icons.account_balance_rounded,
  'category': Icons.category_rounded,
};

IconData iconeDe(String? chave) =>
    iconesCategoria[chave] ?? Icons.category_rounded;

/// Cores oferecidas ao criar/editar categorias: a paleta de categorias da
/// marca, na ordem fixa (a mesma dos gráficos).
final List<int> coresCategoria = [
  for (final c in PaletaLastro.categorias) c.toARGB32(),
];

/// Cores oferecidas ao criar/editar cartões: tons sóbrios e escuros, para o
/// texto marfim do cartão ficar legível. Cartões antigos mantêm a cor que têm.
const List<int> coresCartao = [
  0xFF23201A, // grafite
  0xFF5C4A22, // ouro escuro
  0xFF2F4A3C, // sálvia
  0xFF2E3D52, // névoa
  0xFF5A3326, // terracota
  0xFF3E3550, // lilás
  0xFF3A4048, // ardósia
];

/// Opções de cor de um formulário: a paleta e, se a cor atual (escolhida numa
/// versão anterior do app) não estiver nela, a cor atual no fim, para não sumir.
List<int> opcoesDeCor(List<int> paleta, int atual) =>
    paleta.contains(atual) ? paleta : [...paleta, atual];

/// Alias de [iconeDe] para uso fora de widgets.
IconData iconeDeChave(String? chave) => iconeDe(chave);
