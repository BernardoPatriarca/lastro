# Demo data

The demo data is generated in code, not loaded from a file: `lib/data/dados_ficticios.dart`.

Everything there is made up: a fictional bank ("Banco Aurora"), salary, freelance income, about 15 kinds of expenses over 6 months, a credit card with installment purchases, fixed bills, investments, goals and a monthly budget. Dates are relative to the day it runs.

It only runs from Settings > "Carregar dados fictícios" in a debug build. Release builds don't have the button, so the data never reaches a real install. `docs/screenshots/capture.sh` wipes the app on the emulator (`pm clear`), creates the demo password `demo1234` and loads it.
