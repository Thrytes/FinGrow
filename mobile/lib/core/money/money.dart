import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'currencies.dart';
import 'money_formatter.dart';


@immutable
class Money implements Comparable<Money> {
  const Money(this.amountMinor, {this.currency = 'INR'});


  final int amountMinor;


  final String currency;

  static const Money zeroINR = Money(0, currency: 'INR');

  factory Money.zero({String currency = 'INR'}) => Money(0, currency: currency);

  factory Money.fromMinor(int minor, {String currency = 'INR'}) =>
      Money(minor, currency: currency);

  factory Money.fromMajor(num major, {String currency = 'INR'}) {
    final factor = math.pow(10, currencyDecimalDigits(currency));
    final int minor = (major * factor).round();
    return Money(minor, currency: currency);
  }


  int get decimalDigits => currencyDecimalDigits(currency);


  String get formatted => MoneyFormatter.format(this);


  double toMajor() => amountMinor / math.pow(10, decimalDigits);

  bool get isZero => amountMinor == 0;
  bool get isPositive => amountMinor > 0;
  bool get isNegative => amountMinor < 0;

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(amountMinor + other.amountMinor, currency: currency);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(amountMinor - other.amountMinor, currency: currency);
  }

  Money operator -() => Money(-amountMinor, currency: currency);

  Money operator *(num factor) {
    return Money((amountMinor * factor).round(), currency: currency);
  }

  Money abs() => Money(amountMinor.abs(), currency: currency);

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return amountMinor.compareTo(other.amountMinor);
  }

  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;
  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;

  void _assertSameCurrency(Money other) {
    if (currency != other.currency) {
      throw ArgumentError(
        'Currency mismatch: cannot operate on $currency and ${other.currency}',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          runtimeType == other.runtimeType &&
          amountMinor == other.amountMinor &&
          currency == other.currency;

  @override
  int get hashCode => amountMinor.hashCode ^ currency.hashCode;

  @override
  String toString() =>
      '$currency ${toMajor().toStringAsFixed(decimalDigits)} ($amountMinor minor)';
}
