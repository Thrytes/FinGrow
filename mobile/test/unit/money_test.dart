import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/core/money/money.dart';
import 'package:fingrow/core/money/money_formatter.dart';

void main() {
  group('Money arithmetic', () {
    test('strictly preserves 64-bit integer paise precision', () {
      final a = Money.fromMajor(1422.50);
      final b = Money.fromMajor(77.50);

      expect(a.amountMinor, 142250);
      expect(b.amountMinor, 7750);

      final sum = a + b;
      expect(sum.amountMinor, 150000);
      expect(sum.toMajor(), 1500.0);

      final diff = a - b;
      expect(diff.amountMinor, 134500);
      expect(diff.toMajor(), 1345.0);
    });

    test('ATM withdrawal moves funds without reducing net worth', () {
      final bankBalance = Money.fromMajor(50000);
      final cashWallet = Money.fromMajor(500);
      final atmWithdrawal = Money.fromMajor(2000);


      final initialNetWorth = bankBalance + cashWallet;
      expect(initialNetWorth.amountMinor, 5050000);


      final nextBank = bankBalance - atmWithdrawal;
      final nextCash = cashWallet + atmWithdrawal;

      expect(nextBank.amountMinor, 4800000);
      expect(nextCash.amountMinor, 250000);


      final postTransferNetWorth = nextBank + nextCash;
      expect(postTransferNetWorth.amountMinor, initialNetWorth.amountMinor);


      final teaExpense = Money.fromMajor(35);
      final finalCash = nextCash - teaExpense;
      final finalNetWorth = nextBank + finalCash;

      expect(finalCash.amountMinor, 246500);
      expect(finalNetWorth.amountMinor, 5046500);
    });
  });

  group('MoneyFormatter', () {
    test('formats Indian Rupee amounts with correct commas and currency symbol', () {
      final amount = Money.fromMajor(1842560);
      final formatted = MoneyFormatter.format(amount);
      expect(formatted, contains('18,42,560'));
      expect(formatted, contains('₹'));
    });

    test('masks amounts when privacyMode is enabled', () {
      final amount = Money.fromMajor(42680);
      final masked = MoneyFormatter.format(amount, hideAmount: true);
      expect(masked, '••••••');
    });

    test('formats compact amounts in Lakhs and Crores', () {
      final lakhs = Money.fromMajor(1843000);
      expect(MoneyFormatter.format(lakhs, compact: true), '₹18.43L');

      final crores = Money.fromMajor(46000000);
      expect(MoneyFormatter.format(crores, compact: true), '₹4.6Cr');
    });
  });
}
