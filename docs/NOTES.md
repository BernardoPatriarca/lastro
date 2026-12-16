# Notes (README and screenshots)

## Assumptions (section 0 was not filled in)

- Project type: mobile app (Android, Flutter).
- Pitch: "Offline personal finance app for Android that tracks income, spending, investments and credit card bills, and shows how much you can still put on the card without spending money you don't have yet."
- Main screens: home, transactions, quick entry (credit), card bill, investments, commitments, reports.
- Why I built it: not given; the README only says it was built for personal use.
- README language: English (default). The previous Portuguese README is in `docs/README.old.md`.

## Personal data and secrets scan

- Searched code, tests, fixtures, assets and docs for passwords, API keys, tokens, private keys, emails, phone numbers, CPF and the owner's name.
- Found only the package id `com.bernardopatriarca.lastro` (CLAUDE.md, docs/README.old.md, android/app/build.gradle.kts, MainActivity.kt). It is the app identity, kept as is.
- Test passwords in `test/` are fictional test values.
- `dados/` (real statements) is git-ignored and was not read.
- Git history was cleaned of personal data earlier (rewritten and force-pushed on 2026-12-16).

## Demo environment

- Android emulator `lastro_test` only; `capture.sh` refuses to run without an emulator, and wipes the app data there before loading demo data.
- Demo password: `demo1234`.

## Code changes needed

- `lib/features/inicio/cards_v2.dart`: the "Passa dos ganhos" chip shrinks instead of overflowing on 320 dp screens.
- `lib/features/investimentos/investimentos_page.dart`: portfolio values are capped at 140 dp wide and scale down instead of overflowing.
- `lib/data/dados_ficticios.dart`: 6 months of data, a one-year investment history, overdue bills marked as paid.
  The richer data exposed the two overflows above in `test/features/telas_estreitas_test.dart`.

## Fixed after the first pass

- Reports screen: the 6-month bar chart was 6 × 62 px, slightly wider than the card on a common phone, and opened scrolled to the right, hiding July's income bar. It now uses the card width when the months fit and only scrolls when they don't (12 months). Covered by a test in `test/features/relatorios_test.dart`. The reports screen is now in the README screenshots (`07-reports.png`).

## Portfolio export

- The screenshots are 1080 px wide (emulator), so the large WebP is 1080 px instead of 1600 px: upscaling would only blur them. Files: `<name>-1080.webp` and `<name>-800.webp`, quality 82, made with ImageMagick.
- `cover-1200x750.webp`: home, card bill and investments side by side on the app background color.
