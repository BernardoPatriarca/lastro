# Lastro

Offline personal finance app for Android that tracks income, spending, investments and credit card bills, and shows how much you can still put on the card without spending money you don't have yet.

<img src="docs/screenshots/01-home.png" alt="Home screen with the safe-to-spend-on-credit card, monthly totals and alerts" width="300">

## Download

Latest APK for Android 7.0+, one file per CPU architecture:

- [lastro-arm64-v8a.apk](https://github.com/BernardoPatriarca/lastro/releases/latest/download/lastro-arm64-v8a.apk): most phones from the last years. Pick this one if unsure.
- [lastro-armeabi-v7a.apk](https://github.com/BernardoPatriarca/lastro/releases/latest/download/lastro-armeabi-v7a.apk): older 32-bit phones.
- [lastro-x86_64.apk](https://github.com/BernardoPatriarca/lastro/releases/latest/download/lastro-x86_64.apk): emulators.

All versions: [Releases](https://github.com/BernardoPatriarca/lastro/releases).

## Features

- Accounts, transactions, transfers and balance adjustments, with a quick entry form.
- Credit cards with billing cycles, installment purchases, future bills and bill payment.
- "Safe credit": the amount you can still charge, recalculated live from account balances, open bills and pending fixed bills.
- Fixed bills, installment plans and recurring income, with a 12-month projection.
- Investments, savings goals, monthly budgets per category and reports.
- OFX and CSV import with a review screen and duplicate detection; JSON backup and restore.

## Tech stack

- **App:** Flutter 3.47, Dart 3.13, Material 3
- **State and navigation:** Riverpod 3.4, go_router 18
- **Data:** SQLite through drift 2.35 (versioned migrations), all on the device
- **Other:** fl_chart, local_auth (biometrics), flutter_secure_storage, flutter_local_notifications

## Screenshots

| | |
|---|---|
| <img src="docs/screenshots/02-transactions.png" width="250"> | <img src="docs/screenshots/03-quick-entry-credit.png" width="250"> |
| Transactions grouped by day, with pending bills on top | Credit purchase in 3 installments and what is left after it |
| <img src="docs/screenshots/04-card-bill.png" width="250"> | <img src="docs/screenshots/05-investments.png" width="250"> |
| Card detail with the current bill and the next ones | Net worth over the year, portfolio and goals |
| <img src="docs/screenshots/06-commitments.png" width="250"> | <img src="docs/screenshots/07-reports.png" width="250"> |
| Amount already committed for the next 12 months | Income, spending and investments over the last 6 months |

## Running locally

```bash
flutter pub get
flutter test
flutter run                     # debug build on a device or emulator
flutter build apk --release --split-per-abi   # one APK per architecture
```

Demo data: in a debug build, Settings has "Carregar dados fictícios" (`lib/data/dados_ficticios.dart`, see `docs/demo-seed/`). Release builds don't have it. To retake the screenshots on an emulator: `docs/screenshots/capture.sh` (demo password `demo1234`).

## Notes

Built for my own use, so the UI is in Brazilian Portuguese and there is no server or sync: everything stays in a local database. Money is stored as integer cents. PDF statement import is not implemented.
