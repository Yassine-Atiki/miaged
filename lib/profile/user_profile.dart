class UserProfile {
  const UserProfile({
    required this.login,
    this.birthday,
    this.address = '',
    this.postalCode = '',
    this.city = '',
  });

  final String login;
  final DateTime? birthday;
  final String address;
  final String postalCode;
  final String city;

  String get displayBirthday {
    final date = birthday;
    if (date == null) return '';
    return '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year.toString().padLeft(4, '0')}';
  }

  String get storedBirthday {
    final date = birthday;
    if (date == null) return '';
    return '${date.year.toString().padLeft(4, '0')}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';
  }

  static DateTime? parseBirthday(String input) {
    final parts = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(input);
    if (parts == null) return null;
    final day = int.parse(parts[1]!);
    final month = int.parse(parts[2]!);
    final year = int.parse(parts[3]!);
    final date = DateTime(year, month, day);
    if (year < 1 ||
        date.year != year ||
        date.month != month ||
        date.day != day) {
      return null;
    }
    return date;
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
