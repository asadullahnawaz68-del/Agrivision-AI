/// Turns what a farmer types (0300 1234567, 300-1234567, +92 300 1234567) into
/// +923001234567. Returns null when it is not a Pakistani mobile number.
String? toPakistaniMobile(String input) {
  var digits = _latinDigits(input).replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('0092')) digits = digits.substring(2);
  if (digits.startsWith('92') && digits.length == 12) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return RegExp(r'^3\d{9}$').hasMatch(digits) ? '+92$digits' : null;
}

/// Urdu and Arabic keyboards can type their own digits.
String _latinDigits(String input) => String.fromCharCodes(
  input.runes.map(
    (c) => c >= 0x06F0 && c <= 0x06F9
        ? c - 0x06F0 + 0x30
        : c >= 0x0660 && c <= 0x0669
        ? c - 0x0660 + 0x30
        : c,
  ),
);

/// Returns the 6 digits of an SMS code, or null.
String? toSmsCode(String input) {
  final digits = _latinDigits(input).replaceAll(RegExp(r'\s'), '');
  return RegExp(r'^\d{6}$').hasMatch(digits) ? digits : null;
}

bool isEmail(String input) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input.trim());

bool isGoodPassword(String input) =>
    input.length >= 8 &&
    RegExp(r'\p{L}', unicode: true).hasMatch(input) &&
    RegExp(r'\d').hasMatch(input);
