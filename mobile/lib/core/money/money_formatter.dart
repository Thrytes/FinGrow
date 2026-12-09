import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'money.dart';

abstract final class MoneyFormatter {
  static String format(
    Money money, {
    bool hideAmount = false,
    bool includeSign = false,
    bool compact = false,
  }) {
    if (hideAmount) return '••••••';

    final symbol = _currencySymbol(money.currency);
    final isNegative = money.isNegative;
    final absMoney = money.abs();

    if (compact) {
      final formattedCompact = _formatCompact(absMoney);
      if (isNegative) {
        return '-$symbol$formattedCompact';
      }
      if (includeSign && money.isPositive) {
        return '+$symbol$formattedCompact';
      }
      return '$symbol$formattedCompact';
    }

    final double major = absMoney.toMajor();
    final digits = absMoney.decimalDigits;
    final decimalDigits =
        absMoney.amountMinor % math.pow(10, digits) == 0 ? 0 : digits;
    String formattedNumber;

    if (money.currency == 'INR') {
      final formatter = NumberFormat.currency(
        locale: 'en_IN',
        symbol: '',
        decimalDigits: decimalDigits,
      );
      formattedNumber = formatter.format(major).trim();
    } else {
      final formatter = NumberFormat.currency(
        symbol: '',
        decimalDigits: decimalDigits,
      );
      formattedNumber = formatter.format(major).trim();
    }

    if (isNegative) {
      return '-$symbol$formattedNumber';
    }
    if (includeSign && money.isPositive) {
      return '+$symbol$formattedNumber';
    }
    return '$symbol$formattedNumber';
  }

  static String formatMinor(
    int amountMinor, {
    String currency = 'INR',
    bool hideAmount = false,
    bool includeSign = false,
    bool compact = false,
  }) {
    return format(
      Money(amountMinor, currency: currency),
      hideAmount: hideAmount,
      includeSign: includeSign,
      compact: compact,
    );
  }


  static String formatReadableCompact(
    Money money, {
    bool hideAmount = false,
  }) {
    if (hideAmount) return '••••••';
    final symbol = _currencySymbol(money.currency);
    final sign = money.isNegative ? '-' : '';
    final major = money.abs().toMajor();

    if (major >= 1000000000) {
      return '$sign$symbol${_cleanNumber(major / 1000000000.0)}B';
    }
    if (major >= 1000000) {
      return '$sign$symbol${_cleanNumber(major / 1000000.0)}M';
    }
    if (major >= 100000) {
      final val = major / 100000.0;
      return '$sign$symbol${_cleanNumber(val)} Lakh';
    }
    if (major >= 1000) {
      return '$sign$symbol${_cleanNumber(major / 1000.0)}k';
    }
    if (money.amountMinor % math.pow(10, money.decimalDigits) == 0) {
      return '$sign$symbol${major.toStringAsFixed(0)}';
    }
    return '$sign$symbol${_cleanNumber(major)}';
  }

  static String _cleanNumber(double val) {
    var str = val.toStringAsFixed(2);
    if (str.contains('.')) {
      str = str.replaceAll(RegExp(r'0+$'), '');
      str = str.replaceAll(RegExp(r'\.$'), '');
    }
    return str;
  }

  static String _formatCompact(Money money) {
    final double major = money.toMajor();
    if (money.currency == 'INR') {
      if (major >= 10000000) {
        return '${_cleanNumber(major / 10000000.0)}Cr';
      }
      if (major >= 100000) {
        return '${_cleanNumber(major / 100000.0)}L';
      }
      if (major >= 1000) {
        final val = major / 1000.0;
        final str = val.toStringAsFixed(1);
        return '${str.endsWith('.0') ? val.toStringAsFixed(0) : str}K';
      }
      return major.toStringAsFixed(0);
    } else {
      if (major >= 1000000000) {
        return '${_cleanNumber(major / 1000000000.0)}B';
      }
      if (major >= 1000000) {
        return '${_cleanNumber(major / 1000000.0)}M';
      }
      if (major >= 1000) {
        return '${_cleanNumber(major / 1000.0)}K';
      }
      return major.toStringAsFixed(0);
    }
  }

  static String _currencySymbol(String currency) {
    switch (currency) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'AUD':
        return 'A\$';
      default:
        return '$currency ';
    }
  }
}
