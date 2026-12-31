enum ScamWarningKind { link, smsCode, cardData, prepayment }

class ScamShield {
  static final _linkRegex = RegExp(
    r'(https?:\/\/|www\.|t\.me\/|wa\.me\/|\b[a-z0-9-]+\.(tj|ru|com|net|org|xyz)\b)',
    caseSensitive: false,
  );
  static final _smsRegex = RegExp(
    r'(sms|смс|код|рамз|otp|парол|password|code)',
    caseSensitive: false,
  );
  static final _cardRegex = RegExp(
    r'(cvv|cvc|карт|корт|card|dushanbe city|alif|корточка|\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?\d{4}\b)',
    caseSensitive: false,
  );
  static final _prepayRegex = RegExp(
    r'(предоплат|пешак|задаток|аванс|advance|prepay|oldindan|пул фирист|перевод)',
    caseSensitive: false,
  );

  /// Returns the first detected scam risk in a chat message, or null if safe.
  static ScamWarningKind? inspect(String text) {
    if (_linkRegex.hasMatch(text)) return ScamWarningKind.link;
    if (_smsRegex.hasMatch(text)) return ScamWarningKind.smsCode;
    if (_cardRegex.hasMatch(text)) return ScamWarningKind.cardData;
    if (_prepayRegex.hasMatch(text)) return ScamWarningKind.prepayment;
    return null;
  }
}
