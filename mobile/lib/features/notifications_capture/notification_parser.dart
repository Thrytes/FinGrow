class ParsedNotification {
  const ParsedNotification({
    required this.amountMinor,
    required this.direction,
    this.merchant,
    this.accountSuffix,
    this.referenceId,
    required this.confidence,
  });

  final int amountMinor;
  final String direction;
  final String? merchant;
  final String? accountSuffix;
  final String? referenceId;
  final double confidence;
}

abstract final class NotificationParser {

  static final RegExp _amountRegex = RegExp(
    r'(?:(?:Rs\.?|INR|₹)\s*([\d,]+(?:\.\d{1,2})?)|([\d,]+(?:\.\d{1,2})?)\s*(?:Rs\.?|INR|₹))',
    caseSensitive: false,
  );

  static final RegExp _accountSuffixRegex = RegExp(
    r'(?:A/C|Acct|Account|Ac|Card|ending|A/c no\.?)\s*(?:[*xX]*\s*|\.\.\s*)(\d{4})',
    caseSensitive: false,
  );

  static final RegExp _upiRefRegex = RegExp(
    r'(?:UPI\s*(?:Ref|txn|id)?[:\s-]*|Ref(?:erence)?\s*(?:No\.?)?[:\s]*)(\d{6,14})',
    caseSensitive: false,
  );

  static final RegExp _merchantRegex = RegExp(
    r'(?:to|at|info\/|paid to|transfer to)\s+([A-Za-z0-9\s&.-]{3,30}?)(?=\s+(?:on|using|ref|UPI|via|avail|bal|avl|\.|$))',
    caseSensitive: false,
  );

  static ParsedNotification? parse({
    required String title,
    required String body,
    String? packageName,
  }) {
    final text = '$title. $body';


    final lower = text.toLowerCase();
    String direction = 'debit';
    if (lower.contains('credited') ||
        lower.contains('received') ||
        lower.contains('refund') ||
        lower.contains('cashback')) {
      direction = 'credit';
    } else if (lower.contains('debited') ||
        lower.contains('paid') ||
        lower.contains('spent') ||
        lower.contains('sent') ||
        lower.contains('withdrawn')) {
      direction = 'debit';
    } else {

      return null;
    }


    final amountMatch = _amountRegex.firstMatch(text);
    if (amountMatch == null) return null;

    final rawAmountStr = (amountMatch.group(1) ?? amountMatch.group(2))?.replaceAll(',', '');
    if (rawAmountStr == null) return null;

    final double? parsedNum = double.tryParse(rawAmountStr);
    if (parsedNum == null || parsedNum <= 0) return null;
    final int amountMinor = (parsedNum * 100).round();


    String? accountSuffix;
    final accMatch = _accountSuffixRegex.firstMatch(text);
    if (accMatch != null) {
      accountSuffix = accMatch.group(1);
    }


    String? refId;
    final refMatch = _upiRefRegex.firstMatch(text);
    if (refMatch != null) {
      refId = refMatch.group(1);
    }


    String? merchant;
    final merchantMatch = _merchantRegex.firstMatch(text);
    if (merchantMatch != null) {
      String? raw = merchantMatch.group(1)?.trim();
      if (raw != null) {
        raw = raw.replaceAll(RegExp(r'[.\s]+$'), '');
        if (raw.isNotEmpty && !raw.toLowerCase().contains('bank')) {
          merchant = raw;
        }
      }
    }


    if (merchant == null && packageName != null) {
      if (packageName.contains('google') && title.toLowerCase().startsWith('paid to ')) {
        merchant = title.substring(8).trim();
      } else if (packageName.contains('phonepe') && title.toLowerCase().contains('payment to ')) {
        final idx = title.toLowerCase().indexOf('payment to ');
        merchant = title.substring(idx + 11).trim();
      }
    }

    merchant ??= 'Unknown Merchant';

    return ParsedNotification(
      amountMinor: amountMinor,
      direction: direction,
      merchant: merchant,
      accountSuffix: accountSuffix,
      referenceId: refId,
      confidence: (accountSuffix != null && refId != null) ? 0.95 : 0.80,
    );
  }
}
