import 'package:flutter/material.dart';

/// Paleta oficial do Lastro — identidade "ouro e grafite" (ver design/README.md).
///
/// O ouro é a cor da marca (o lingote do símbolo). Verde, coral e laranja só
/// aparecem com significado: entrou dinheiro, saiu/estourou, atenção.
abstract final class PaletaLastro {
  // Marca
  static const ouro = Color(0xFFD4AE63);
  static const ouroClaro = Color(0xFFE8C988);
  static const ouroEscuro = Color(0xFF8C6A24); // ouro legível sobre fundo claro
  static const grafite = Color(0xFF141310); // fundo do ícone
  static const marfim = Color(0xFFF3EEE3);

  /// Fundo grafite do bloco de destaque da marca no tema escuro (no claro ele
  /// é ouro suave; ver `CoresDestaque` em `core/widgets/bloco_destaque.dart`).
  static const destaqueEscuro = Color(0xFF1B1913);

  // Tema escuro (padrão)
  static const fundoEscuro = Color(0xFF0E0D0B);
  static const superficieEscura = Color(0xFF171613);
  static const elevadaEscura = Color(0xFF201E1A);
  static const altaEscura = Color(0xFF2A2823);
  static const bordaEscura = Color(0xFF2C2A25);
  static const textoEscuro = Color(0xFFF3EEE3);
  static const apoioEscuro = Color(0xFFA39C8E);
  static const fracoEscuro = Color(0xFF6F695E);

  // Tema claro
  static const fundoClaro = Color(0xFFF6F3EC);
  static const superficieClara = Color(0xFFFFFFFF);
  static const elevadaClara = Color(0xFFFBF9F4);
  static const altaClara = Color(0xFFF0EBE0);
  static const bordaClara = Color(0xFFE6E0D3);
  static const textoClaro = Color(0xFF1A1712);
  static const apoioClaro = Color(0xFF6B6455);
  static const fracoClaro = Color(0xFF9A9384);

  /// Cores de categoria, nesta ordem (gráficos de pizza, barras e chips).
  /// Tons de terra e névoa que convivem com o ouro sem brigar com ele.
  static const categorias = <Color>[
    Color(0xFFD4AE63), // ouro
    Color(0xFF7FB89A), // sálvia
    Color(0xFF7C9CC4), // azul-névoa
    Color(0xFFC98265), // terracota
    Color(0xFFA795C2), // lilás acinzentado
    Color(0xFFC98BA0), // rosé
    Color(0xFF6FB3B8), // petróleo claro
    Color(0xFFA3A86B), // oliva
    Color(0xFF8D98A8), // ardósia
    Color(0xFFBFB59E), // areia
    Color(0xFFB98A5E), // cobre
    Color(0xFF8A8478), // cinza quente ("Outros")
  ];
}

/// Cores semânticas do Lastro, acessíveis via `context.coresLastro`.
///
/// Valores nunca dependem só da cor: sempre vêm com sinal (+/−) ou texto.
@immutable
class CoresLastro extends ThemeExtension<CoresLastro> {
  const CoresLastro({
    required this.positivo,
    required this.negativo,
    required this.alerta,
    required this.positivoSuave,
    required this.negativoSuave,
    required this.alertaSuave,
    required this.ouro,
    required this.ouroSuave,
    required this.textoApoio,
    required this.textoFraco,
    required this.borda,
    required this.superficieElevada,
  });

  final Color positivo;
  final Color negativo;
  final Color alerta;
  final Color positivoSuave;
  final Color negativoSuave;
  final Color alertaSuave;
  final Color ouro;
  final Color ouroSuave;
  final Color textoApoio;
  final Color textoFraco;
  final Color borda;
  final Color superficieElevada;

  static const claro = CoresLastro(
    positivo: Color(0xFF1E8A55),
    negativo: Color(0xFFC8473A),
    alerta: Color(0xFFB8641A),
    positivoSuave: Color(0xFFE3F2EA),
    negativoSuave: Color(0xFFF8E6E3),
    alertaSuave: Color(0xFFF8ECDD),
    ouro: PaletaLastro.ouroEscuro,
    ouroSuave: Color(0xFFF3E8CF),
    textoApoio: PaletaLastro.apoioClaro,
    textoFraco: PaletaLastro.fracoClaro,
    borda: PaletaLastro.bordaClara,
    superficieElevada: PaletaLastro.elevadaClara,
  );

  static const escuro = CoresLastro(
    positivo: Color(0xFF6FCF97),
    negativo: Color(0xFFF08A7A),
    alerta: Color(0xFFF2994A),
    positivoSuave: Color(0xFF16261D),
    negativoSuave: Color(0xFF2C1915),
    alertaSuave: Color(0xFF2C2012),
    ouro: PaletaLastro.ouro,
    ouroSuave: Color(0xFF2B2418),
    textoApoio: PaletaLastro.apoioEscuro,
    textoFraco: PaletaLastro.fracoEscuro,
    borda: PaletaLastro.bordaEscura,
    superficieElevada: PaletaLastro.elevadaEscura,
  );

  @override
  CoresLastro copyWith({
    Color? positivo,
    Color? negativo,
    Color? alerta,
    Color? positivoSuave,
    Color? negativoSuave,
    Color? alertaSuave,
    Color? ouro,
    Color? ouroSuave,
    Color? textoApoio,
    Color? textoFraco,
    Color? borda,
    Color? superficieElevada,
  }) =>
      CoresLastro(
        positivo: positivo ?? this.positivo,
        negativo: negativo ?? this.negativo,
        alerta: alerta ?? this.alerta,
        positivoSuave: positivoSuave ?? this.positivoSuave,
        negativoSuave: negativoSuave ?? this.negativoSuave,
        alertaSuave: alertaSuave ?? this.alertaSuave,
        ouro: ouro ?? this.ouro,
        ouroSuave: ouroSuave ?? this.ouroSuave,
        textoApoio: textoApoio ?? this.textoApoio,
        textoFraco: textoFraco ?? this.textoFraco,
        borda: borda ?? this.borda,
        superficieElevada: superficieElevada ?? this.superficieElevada,
      );

  @override
  CoresLastro lerp(ThemeExtension<CoresLastro>? other, double t) {
    if (other is! CoresLastro) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CoresLastro(
      positivo: l(positivo, other.positivo),
      negativo: l(negativo, other.negativo),
      alerta: l(alerta, other.alerta),
      positivoSuave: l(positivoSuave, other.positivoSuave),
      negativoSuave: l(negativoSuave, other.negativoSuave),
      alertaSuave: l(alertaSuave, other.alertaSuave),
      ouro: l(ouro, other.ouro),
      ouroSuave: l(ouroSuave, other.ouroSuave),
      textoApoio: l(textoApoio, other.textoApoio),
      textoFraco: l(textoFraco, other.textoFraco),
      borda: l(borda, other.borda),
      superficieElevada: l(superficieElevada, other.superficieElevada),
    );
  }
}

extension CoresLastroContexto on BuildContext {
  CoresLastro get coresLastro => Theme.of(this).extension<CoresLastro>()!;
}
