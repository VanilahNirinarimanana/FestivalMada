class FormatageDates {
  FormatageDates._();

  static String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  static String formaterPeriode(DateTime debut, DateTime fin) {
    return '${formaterDate(debut)} – ${formaterDate(fin)}';
  }

  static String formaterHeure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
