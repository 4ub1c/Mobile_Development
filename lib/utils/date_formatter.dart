String formatDateTime(String isoDate) {
  final DateTime date = DateTime.parse(isoDate).toLocal();

  String twoDigits(int value) {
    if (value < 10) {
      return '0$value';
    }
    return value.toString();
  }

  return '${twoDigits(date.day)}.${twoDigits(date.month)}.${date.year} '
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}
