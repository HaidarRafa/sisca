import 'package:intl/intl.dart';

/// Formatter tanggal berbahasa Indonesia (locale `id_ID`, PRD §4).
///
/// `initializeDateFormatting('id_ID')` dipanggil sekali di `main.dart`.
class Formatters {
  const Formatters._();

  static final DateFormat _date = DateFormat('d MMMM y', 'id_ID');
  static final DateFormat _dateTime = DateFormat('d MMMM y, HH:mm', 'id_ID');
  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');

  static String date(DateTime value) => _date.format(value.toLocal());

  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  static String time(DateTime value) => _time.format(value.toLocal());
}
