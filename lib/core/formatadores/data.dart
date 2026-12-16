import 'package:intl/intl.dart';

/// Datas no padrão brasileiro. Requer `initializeDateFormatting('pt_BR')`.
abstract final class FormatoData {
  static final _dia = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final _mesAno = DateFormat("MMMM 'de' yyyy", 'pt_BR');
  static final _extenso = DateFormat("EEEE, d 'de' MMMM", 'pt_BR');
  static final _diaMesCurto = DateFormat('d MMM', 'pt_BR');
  static final _diaMes = DateFormat('dd/MM', 'pt_BR');
  static final _mes = DateFormat('MMMM', 'pt_BR');
  static final _mesCurto = DateFormat('MMM', 'pt_BR');

  /// `2026-03-05` → `05/03/2026`
  static String dia(DateTime data) => _dia.format(data);

  /// `2026-03-05` → `Março de 2026`
  static String mesAno(DateTime data) {
    final texto = _mesAno.format(data);
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// `2026-12-16` → `Quarta, 16 de dezembro` (sem o "-feira").
  static String porExtenso(DateTime data) {
    final texto = _extenso.format(data).replaceFirst('-feira', '');
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// `2026-12-16` → `16 DEZ` (cabeçalhos em caixa alta pequena).
  static String diaMesCurto(DateTime data) =>
      _diaMesCurto.format(data).replaceAll('.', '').toUpperCase();

  /// `2026-12-16` → `16/12`
  static String diaMes(DateTime data) => _diaMes.format(data);

  /// `2026-12-16` → `dezembro`
  static String mes(DateTime data) => _mes.format(data);

  /// `2026-12-16` → `Dez` (chips de fatura).
  static String mesCurto(DateTime data) {
    final texto = _mesCurto.format(data).replaceAll('.', '');
    return texto[0].toUpperCase() + texto.substring(1);
  }
}
