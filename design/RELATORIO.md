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
