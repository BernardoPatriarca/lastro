import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lastro/core/theme/cores_lastro.dart';
import 'package:lastro/core/theme/tema.dart';

void main() {
  test('tema claro usa o ouro escuro e o papel da marca', () {
    final tema = TemaLastro.claro;
    expect(tema.useMaterial3, isTrue);
    expect(tema.colorScheme.primary, PaletaLastro.ouroEscuro);
    expect(tema.colorScheme.surface, PaletaLastro.fundoClaro);
    expect(tema.scaffoldBackgroundColor, PaletaLastro.fundoClaro);
    expect(tema.colorScheme.brightness, Brightness.light);
    expect(tema.extension<CoresLastro>(), CoresLastro.claro);
  });

  test('tema escuro (padrão) usa o ouro sobre grafite', () {
    final tema = TemaLastro.escuro;
    expect(tema.colorScheme.primary, PaletaLastro.ouro);
    expect(tema.colorScheme.onPrimary, const Color(0xFF1A1712));
    expect(tema.colorScheme.primaryContainer, const Color(0xFF2B2418));
    expect(tema.colorScheme.surfaceContainerLow, PaletaLastro.superficieEscura);
    expect(tema.scaffoldBackgroundColor, PaletaLastro.fundoEscuro);
    expect(tema.colorScheme.brightness, Brightness.dark);
    expect(tema.extension<CoresLastro>(), CoresLastro.escuro);
  });

  test('Inter no texto e Fraunces no título das telas', () {
    expect(TemaLastro.claro.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(TemaLastro.escuro.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(TemaLastro.escuro.appBarTheme.titleTextStyle?.fontFamily, 'Fraunces');
    expect(TemaLastro.escuro.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w600);
  });
}
